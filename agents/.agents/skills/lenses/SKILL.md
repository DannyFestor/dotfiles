---
name: lenses
description: Read the current branch through several lenses, one self-contained HTML page per lens, each written by its own subagent. Use only when Danny, a runbook or a skill names it.
argument-hint: "[fixed-point] [--lens a,b] [--ask \"question\"] [--ticket KEY]"
---

Turn the current branch into one HTML page per lens under `.scratch/<ticket>/lenses/`, plus an index. A project's own `hub-lenses` layer may name another folder, other spec sources and its ticket format; follow this file with those inputs. You orchestrate; subagents write the pages. Paths below are relative to this skill's folder; `<folder>` is the output folder.

`scripts/lenses.py` does the mechanical steps: it pins the diff, writes `context.md`, picks each lens's tier and prompt, and builds the index. Its `--help` lists every option.

## 1. Gather the inputs

- **Fixed point**: the first argument that `git rev-parse --verify` resolves. Without one, the script takes the repo's default branch.
- **Folder**: `<ticket>` is `--ticket`, else the first `[A-Z]+-[0-9]+` in the branch name, else the branch name with `/` replaced by `-`. `<folder>` is `.scratch/<ticket>/lenses/`.
- **Spec**: the command that fetches the ticket, as the repo's issue-tracker doc says ("fetch the relevant ticket"), plus any spec path or URL given as an argument. Without a tracker doc, pass none and tell the user to run `/setup-matt-pocock-skills`.
- **Test logs**: any checks, test or sign-off log among the spec inputs. The script keeps one that names HEAD's commit or was written after it, and adds the PR's checks itself. Never run a test to make one.
- **Transcripts**: the harness's transcript location for this repo (see `lenses/troubles.md`), or none.

## 2. Write the context

From inside the repo:

```
<skill>/scripts/lenses.py context --folder <folder> --ticket <ticket> [--fixed-point <ref>] [--lens a,b] [--ask "question"]... [--spec-command "<command>"]... [--spec-path <path>]... [--test-log <path>]... [--transcripts <path>]
```

It writes `<folder>/context.md`, which every lens reads instead of re-deriving it, and prints the lens set as JSON: each lens's name, tier and exact prompt. `shape`, `explain` and `spec-divergence` run at every diff size; `--lens` adds others and each `--ask` adds an `ask` lens. Exit 3 means the branch changes nothing: report that and stop.

## 3. Dispatch

A tier names a subagent: `lens-light`, `lens-standard`, `lens-deep` (see `INSTALL.md`). Every dispatch passes `model` and `effort` for its tier as `route lens-<tier>` prints them, so a lens never inherits the session's model. When the harness has no such subagent, use its default subagent with the same model and effort, and pass `--agent "default agent"` in step 2 so the prompts and the index say so.

`troubles` runs as a **fork** when this session implemented the branch and the harness can fork; the fork reads the same files as any lens. Otherwise it runs on `lens-deep`.

One message, every lens of the set, in the foreground, each with its tier's `model` and `effort` and its printed prompt, word for word: the message returns when every lens has replied. Save each reply as `<folder>/replies/<lens name>.txt`.

## 4. Collect and index

```
<skill>/scripts/lenses.py index --folder <folder>
```

It writes `<folder>/index.html` and prints each lens's status and top finding. A lens whose status starts `failed` gets one retry with the same prompt; save its new reply and run `index` again. A second failure stays `failed`. Never write a lens page yourself. Leave the index unopened; Danny opens it from the path in the report.

## 5. Report

One line per lens: name, status, top finding. Then the index path.
