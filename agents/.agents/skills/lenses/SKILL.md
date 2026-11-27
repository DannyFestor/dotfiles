---
name: lenses
description: Read the current branch through several lenses, one self-contained HTML page per lens, each written by its own subagent.
argument-hint: "[fixed-point] [--lens a,b] [--ask \"question\"] [--ticket KEY]"
disable-model-invocation: true
---

Turn the current branch into one HTML page per lens under `.scratch/<ticket>/lenses/`, plus an index. You orchestrate; subagents write the pages. Paths below are relative to this skill's folder; `<folder>` is the output folder.

## 1. Pin the diff

- **Fixed point**: the first argument that `git rev-parse --verify` resolves. Default: the repo's default branch (`gh repo view --json defaultBranchRef -q .defaultBranchRef.name`, else `main`).
- **Merge-base**: `git merge-base <fixed-point> HEAD`. Every diff in this run is `git diff <merge-base>`, so committed and working-tree changes count alike.
- Run `git diff <merge-base> --numstat`, `git log <merge-base>..HEAD --no-merges --format='%h|%ad|%s' --date=short`, and `git ls-files --others --exclude-standard`.
- Empty numstat and no untracked file: report that and stop.

## 2. Name the folder

`<ticket>` is `--ticket`, else the first `[A-Z]+-[0-9]+` in the branch name, else the branch name with `/` replaced by `-`. Create `<folder>` = `.scratch/<ticket>/lenses/`.

## 3. Write `<folder>/context.md`

Every subagent reads this file instead of re-deriving it. Fill every heading:

- **Ticket, branch, fixed point, merge-base, head**: the values from steps 1 and 2.
- **Diff command**: `git diff <merge-base>`.
- **Commits**: the log output.
- **Files**: the numstat output, then the untracked files.
- **Spec**: the ticket fetched as the repo's issue-tracker doc says ("fetch the relevant ticket"), plus any spec path or URL given as an argument. Write the paths or the fetched text. Without a tracker doc, write `none` and tell the user to run `/setup-matt-pocock-skills`.
- **Transcripts**: the harness's transcript location for this repo (see `lenses/troubles.md`), or `none`.

## 4. Choose lenses and tiers

| Lens | Tier |
|---|---|
| `shape` | light |
| `explain`, `blast-radius`, `test-map`, `reading-order`, `deleted-code` | standard |
| `spec-divergence`, `review-questions`, `troubles`, `horizons` | deep |
| `ask` (one per `--ask`) | standard |

`--lens a,b` narrows the set. Move a lens one tier up when the numstat exceeds 2,000 changed lines or the spec exceeds 300 lines, and record the move in the index.

A tier names a subagent: `lens-light`, `lens-standard`, `lens-deep` (see `INSTALL.md`). When the harness has no such subagent, use its default subagent and record `default agent` in the index.

`troubles` runs as a **fork** when this session implemented the branch and the harness can fork; the fork reads the same files as any lens. Otherwise it runs on `lens-deep`.

## 5. Dispatch

One message, every lens, in the background. Each prompt is exactly:

```
Lens: <name>. Tier: <tier>. Agent: <agent name>.
Read, in this order: <skill>/contract.md, <skill>/lenses/<name>.md, <folder>/context.md.
Write <folder>/<name>.html. Reply with the digest block that contract.md defines.
```

The `ask` lens prompt adds `Question: <the --ask text>`.

## 6. Collect

A reply without a digest block, or a digest whose file does not exist, gets one retry with the same prompt. A second failure is recorded as `failed` with the reply's last line as the reason. Never write a lens page yourself.

## 7. Write the index

Copy `template.html` to `<folder>/index.html` with lens `index`, title "Lenses on <ticket>", and one section holding a table: lens, status pill, tier pill, agent, digest, top finding, link to the page. Add a row for `context.md`. Then open the index (`open` on macOS, `xdg-open` elsewhere).

## 8. Report

One line per lens: name, status, top finding. Then the index path.
