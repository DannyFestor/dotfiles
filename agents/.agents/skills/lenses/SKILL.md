---
name: lenses
description: Read the current branch through several lenses, one self-contained HTML page per lens, each written by its own subagent. Use only when Danny, a runbook or a skill names it.
argument-hint: "[fixed-point] [--lens a,b] [--ask \"question\"] [--ticket KEY]"
---

Turn the current branch into one HTML page per lens under `.scratch/<ticket>/lenses/`, plus an index. A project's own `hub-lenses` layer may name another folder, other spec sources and its ticket format; follow this file with those inputs. You orchestrate; subagents write the pages. Paths below are relative to this skill's folder; `<folder>` is the output folder.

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
- **Test results**: test runs already recorded for HEAD, each with its path or link and its result: the PR's checks (`gh pr checks --json name,state,link` when the branch has a PR), and any checks, test or sign-off log among the spec inputs. A log counts when it names HEAD's commit or was written after HEAD's commit time. Write `none` when nothing is recorded; never run a test to fill this heading.
- **Transcripts**: the harness's transcript location for this repo (see `lenses/troubles.md`), or `none`.

## 4. Choose lenses and tiers

| Lens | Tier |
|---|---|
| `shape` | light |
| `explain`, `blast-radius`, `test-map`, `reading-order`, `deleted-code` | standard |
| `spec-divergence`, `review-questions`, `troubles`, `horizons` | deep |
| `ask` (one per `--ask`) | standard |

**Which lenses run:** `shape`, `explain`, `spec-divergence` and `review-questions`, at every diff size. Every other lens runs only when `--lens a,b` adds it to the set, and each `--ask` adds an `ask` lens. Record the set in the index.

A tier names a subagent: `lens-light`, `lens-standard`, `lens-deep` (see `INSTALL.md`). Every dispatch passes `model` and `effort` for its tier from the lens rows of `~/.agents/procedures/model-routing.md`, in your provider's column, so a lens never inherits the session's model. When the harness has no such subagent, use its default subagent with the same model and effort, and record `default agent` in the index.

`troubles` runs as a **fork** when this session implemented the branch and the harness can fork; the fork reads the same files as any lens. Otherwise it runs on `lens-deep`.

## 5. Dispatch

One message, every lens of the chosen set, in the foreground, each with its tier's `model` and `effort`: the message returns when every lens has replied. Each prompt is exactly:

```
Lens: <name>. Tier: <tier>. Agent: <agent name>.
Read, in this order: <skill>/contract.md, <skill>/lenses/<name>.md, <folder>/context.md.
Write <folder>/<name>.html. Reply with the digest block that contract.md defines.
```

The `ask` lens prompt adds `Question: <the --ask text>`.

## 6. Collect

A reply without a digest block, or a digest whose file does not exist, gets one retry with the same prompt. A second failure is recorded as `failed` with the reply's last line as the reason. Never write a lens page yourself.

## 7. Write the index

Copy `template.html` to `<folder>/index.html` with lens `index`, title "Lenses on <ticket>", and one section holding a table: lens, status pill, tier pill, agent, digest, top finding, link to the page. Add a row for `context.md`. Leave it unopened; Danny opens it from the path in the report.

## 8. Report

One line per lens: name, status, top finding. Then the index path.
