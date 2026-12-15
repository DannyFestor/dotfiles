#!/usr/bin/env python3
"""The lenses skill's mechanical steps: pin the diff and write context.md, then build the index.

Usage, from inside the repository whose branch is read:
  lenses.py context --folder <folder> --ticket <label> [--fixed-point <ref>] [--lens a,b] [--ask "question"]...
                    [--spec-command "<command>"]... [--spec-path <path>]... [--test-log <path>]...
                    [--transcripts <path>] [--agent <name>]
  lenses.py index --folder <folder>

`context` writes <folder>/context.md and <folder>/lenses.json, and prints the lens set as JSON: each lens's
name, tier and the exact prompt its subagent or thread gets. It exits 3 when the branch has nothing to read.
The caller starts every lens and saves each reply as <folder>/replies/<lens>.txt.
`index` reads those replies, writes <folder>/index.html, and prints each lens's status and top finding as JSON.
The steps around these commands are in ../SKILL.md.
Tests: python3 -m unittest discover -s ~/.agents/skills/lenses/scripts
"""

import argparse
import html
import json
import re
import subprocess
import sys
from dataclasses import asdict, dataclass
from datetime import datetime
from pathlib import Path

SKILL = Path(__file__).resolve().parent.parent
TEMPLATE = SKILL / "template.html"
NOTHING_TO_READ = 3

TIERS = {
    "shape": "light",
    "explain": "standard",
    "blast-radius": "standard",
    "test-map": "standard",
    "reading-order": "standard",
    "deleted-code": "standard",
    "ask": "standard",
    "spec-divergence": "deep",
    "review-questions": "deep",
    "troubles": "deep",
    "horizons": "deep",
}
DEFAULT_LENSES = ["shape", "explain", "spec-divergence"]
DIGEST_FIELDS = ("lens", "file", "status", "digest", "top")
DIGEST_LINE = re.compile(r"^(lens|file|status|digest|top):\s*(.*)$", re.MULTILINE)


@dataclass(frozen=True)
class Lens:
    name: str
    tier: str
    prompt: str


@dataclass(frozen=True)
class Pinned:
    ticket: str
    branch: str
    fixed_point: str
    merge_base: str
    head: str
    head_time: float


def git(*arguments: str) -> str:
    return subprocess.run(["git", *arguments], check=True, capture_output=True, text=True).stdout.strip()


def shell(command: str) -> tuple[int, str]:
    done = subprocess.run(["bash", "-c", command], capture_output=True, text=True)
    return done.returncode, (done.stdout + done.stderr).strip()


def default_branch() -> str:
    code, name = shell("gh repo view --json defaultBranchRef -q .defaultBranchRef.name")
    return name if code == 0 and name else "main"


def pin(ticket: str, fixed_point: str) -> Pinned:
    merge_base = git("merge-base", fixed_point, "HEAD")
    return Pinned(
        ticket=ticket,
        branch=git("rev-parse", "--abbrev-ref", "HEAD"),
        fixed_point=fixed_point,
        merge_base=merge_base,
        head=git("rev-parse", "HEAD"),
        head_time=float(git("log", "-1", "--format=%ct", "HEAD")),
    )


def lens_set(extra: list[str], asks: list[str], folder: Path, agent: str | None) -> list[Lens]:
    names = DEFAULT_LENSES + [name for name in extra if name not in DEFAULT_LENSES]
    unknown = [name for name in names if name not in TIERS or name == "ask"]
    if unknown:
        raise SystemExit(f"No such lens: {', '.join(unknown)}. Lenses: {', '.join(sorted(TIERS))}")
    lenses = [Lens(name, TIERS[name], prompt_of(name, TIERS[name], folder, agent)) for name in names]
    for number, question in enumerate(asks, start=1):
        output = f"ask-{number}"
        prompt = prompt_of("ask", TIERS["ask"], folder, agent, output) + f"\nQuestion: {question}"
        lenses.append(Lens(output, TIERS["ask"], prompt))
    return lenses


def prompt_of(name: str, tier: str, folder: Path, agent: str | None, output: str | None = None) -> str:
    return (
        f"Lens: {name}. Tier: {tier}. Agent: {agent or f'lens-{tier}'}.\n"
        f"Read, in this order: {SKILL / 'contract.md'}, {SKILL / 'lenses' / f'{name}.md'}, {folder / 'context.md'}.\n"
        f"Write {folder / f'{output or name}.html'}. Reply with the digest block that contract.md defines."
    )


def recorded_test_results(pinned: Pinned, logs: list[Path]) -> list[str]:
    results = []
    code, checks = shell(f"gh pr checks {pinned.branch} --json name,state,link")
    if code == 0 and checks.startswith("["):
        results += [f"- {check['name']}: {check['state']}" + (f" ({check['link']})" if check["link"] else "") for check in json.loads(checks)]
    for log in logs:
        if log.exists() and (log.stat().st_mtime >= pinned.head_time or pinned.head in log.read_text(errors="replace")):
            results.append(f"- {log}")
    return results or ["none"]


def fenced(text: str) -> str:
    return f"```text\n{text}\n```"


def context_text(pinned: Pinned, arguments: argparse.Namespace) -> str:
    diff = f"git diff {pinned.merge_base}"
    spec = [f"- {path}" for path in arguments.spec_path]
    for command in arguments.spec_command:
        code, output = shell(command)
        spec.append(f"### `{command}`\n\n{fenced(output if code == 0 else f'failed (exit {code}): {output}')}")
    sections = [
        f"# Context for Lenses on {pinned.ticket}",
        "## Ticket, branch, fixed point, merge-base, head\n\n"
        f"- Ticket: {pinned.ticket}\n- Branch: `{pinned.branch}`\n- Fixed point: `{pinned.fixed_point}`\n"
        f"- Merge-base: `{pinned.merge_base}`\n- Head: `{pinned.head}`",
        f"## Diff command\n\n`{diff}`",
        f"## Commits\n\n{fenced(git('log', f'{pinned.merge_base}..HEAD', '--no-merges', '--format=%h|%ad|%s', '--date=short') or 'none')}",
        f"## Files\n\n{fenced(git('diff', pinned.merge_base, '--numstat'))}\n\nUntracked:\n\n"
        f"{fenced(git('ls-files', '--others', '--exclude-standard') or 'none')}",
        "## Spec\n\n" + ("\n\n".join(spec) or "none"),
        "## Test results\n\n" + "\n".join(recorded_test_results(pinned, arguments.test_log)),
        f"## Transcripts\n\n{arguments.transcripts}",
    ]
    return "\n\n".join(sections) + "\n"


def context(arguments: argparse.Namespace) -> None:
    folder = arguments.folder.resolve()
    pinned = pin(arguments.ticket, arguments.fixed_point or default_branch())
    if not git("diff", pinned.merge_base, "--numstat") and not git("ls-files", "--others", "--exclude-standard"):
        print(f"Nothing to read: no change between {pinned.fixed_point} and HEAD.", file=sys.stderr)
        raise SystemExit(NOTHING_TO_READ)
    extra = [name for names in arguments.lens for name in names.split(",") if name]
    lenses = lens_set(extra, arguments.ask, folder, arguments.agent)
    (folder / "replies").mkdir(parents=True, exist_ok=True)
    (folder / "context.md").write_text(context_text(pinned, arguments))
    record = {"pinned": asdict(pinned), "lenses": [asdict(lens) for lens in lenses]}
    (folder / "lenses.json").write_text(json.dumps(record, indent=2) + "\n")
    print(json.dumps({"folder": str(folder), "lenses": record["lenses"]}, indent=2))


def digest_of(reply: str) -> dict[str, str] | None:
    found = dict(DIGEST_LINE.findall(reply))
    return found if all(name in found for name in DIGEST_FIELDS) else None


def lens_result(folder: Path, lens: Lens) -> dict[str, str]:
    reply_file = folder / "replies" / f"{lens.name}.txt"
    reply = reply_file.read_text() if reply_file.exists() else ""
    digest = digest_of(reply)
    page = folder / f"{lens.name}.html"
    if digest is None:
        last_line = reply.strip().splitlines()[-1] if reply.strip() else "no reply"
        return {"lens": lens.name, "tier": lens.tier, "status": f"failed: no digest block ({last_line})", "digest": "", "top": "", "file": ""}
    if not page.exists():
        return {"lens": lens.name, "tier": lens.tier, "status": f"failed: {page.name} was not written", "digest": "", "top": "", "file": ""}
    return {"lens": lens.name, "tier": lens.tier, "status": digest["status"], "digest": digest["digest"], "top": digest["top"], "file": page.name}


def pill(kind: str) -> str:
    return f'<span class="pill {html.escape(kind)}">{html.escape(kind)}</span>'


def index_row(result: dict[str, str], agent: str) -> str:
    status = "ok" if result["status"] == "ok" else "failed"
    link = f'<a href="{html.escape(result["file"])}">{html.escape(result["file"])}</a>' if result["file"] else html.escape(result["status"])
    cells = [html.escape(result["lens"]), pill(status), pill(result["tier"]), html.escape(agent), html.escape(result["digest"]), html.escape(result["top"]), link]
    return "<tr>" + "".join(f"<td>{cell}</td>" for cell in cells) + "</tr>"


def index_page(pinned: Pinned, lenses: list[Lens], results: list[dict[str, str]]) -> str:
    agents = [re.search(r"Agent: (.+?)\.\n", lens.prompt).group(1) for lens in lenses]
    header = "<tr><th>Lens</th><th>Status</th><th>Tier</th><th>Agent</th><th>Digest</th><th>Top finding</th><th>Page</th></tr>"
    rows = [index_row(result, agent) for result, agent in zip(results, agents)]
    rows.append('<tr><td>context</td><td></td><td></td><td>lenses.py</td><td>What every lens read.</td><td></td><td><a href="context.md">context.md</a></td></tr>')
    failed = sum(result["status"] != "ok" for result in results)
    summary = f"{len(results) - failed} of {len(results)} lenses wrote their page." + (f" {failed} failed." if failed else "")
    section = (
        '<h2 id="lenses">Lenses</h2>\n<p class="secsum">One row per lens: its status, its digest and its most important finding.</p>\n'
        f"<table>{header}{''.join(rows)}</table>"
    )
    slots = {
        "LENS": "index",
        "TICKET": pinned.ticket,
        "TITLE": f"Lenses on {pinned.ticket}",
        "BRANCH": pinned.branch,
        "FIXED_POINT": pinned.fixed_point,
        "MERGE_BASE": pinned.merge_base,
        "HEAD": pinned.head,
        "SUMMARY": summary,
        "TOC": "",
        "SECTIONS": section,
        "TIER": "light",
        "AGENT": "lenses.py",
        "STATUS": "ok" if not failed else "failed",
        "GENERATED": datetime.now().strftime("%Y-%m-%d %H:%M"),
        "DIFF_COMMAND": f"git diff {pinned.merge_base}",
    }
    page = TEMPLATE.read_text()
    for name, value in slots.items():
        page = page.replace("{{" + name + "}}", value if name in ("SECTIONS", "TOC") else html.escape(value))
    return page


def index(arguments: argparse.Namespace) -> None:
    folder = arguments.folder.resolve()
    record = json.loads((folder / "lenses.json").read_text())
    pinned = Pinned(**record["pinned"])
    lenses = [Lens(**lens) for lens in record["lenses"]]
    results = [lens_result(folder, lens) for lens in lenses]
    (folder / "index.html").write_text(index_page(pinned, lenses, results))
    print(json.dumps(results, indent=2))


def main(arguments: list[str]) -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)
    pinning = commands.add_parser("context")
    pinning.add_argument("--folder", type=Path, required=True)
    pinning.add_argument("--ticket", required=True)
    pinning.add_argument("--fixed-point")
    pinning.add_argument("--lens", action="append", default=[])
    pinning.add_argument("--ask", action="append", default=[])
    pinning.add_argument("--spec-command", action="append", default=[])
    pinning.add_argument("--spec-path", action="append", default=[])
    pinning.add_argument("--test-log", action="append", default=[], type=Path)
    pinning.add_argument("--transcripts", default="none")
    pinning.add_argument("--agent")
    indexing = commands.add_parser("index")
    indexing.add_argument("--folder", type=Path, required=True)
    parsed = parser.parse_args(arguments)
    {"context": context, "index": index}[parsed.command](parsed)


if __name__ == "__main__":
    main(sys.argv[1:])
