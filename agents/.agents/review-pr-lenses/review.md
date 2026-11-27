# PR review procedure

Shared by the `review-pr` and `review-own-pr` skills. This file produces the merged finding list; the calling skill names any extra lenses and writes the output. Paths below are relative to this file's folder.

## 1. Pin the diff

Parse the calling skill's arguments:

- A token that names an existing file, relative to the current directory, is the **ERD**.
- A token that `git rev-parse --verify` resolves is the **base ref**. Default: the open PR's base (`gh pr view --json baseRefName -q .baseRefName`), else `main`.

Run `git diff <base>...HEAD` and `git log <base>..HEAD --oneline`. An empty diff ends the review: report it and stop.

## 2. Dispatch the lenses

Load the `code-review` skill with `<base>` and run its steps 1–4: they find the spec and the standards sources and build the Standards and Spec prompts. Append to both prompts: "Read `<this folder>/contract.md` and report in its shape. A breach of a documented standard is at least `major`; rate a baseline smell by the contract's severity list." Its findings go to step 3 below, in place of its step 5.

In the same message as the Standards and Spec sub-agents, dispatch one sub-agent per lens in the table whose **Runs** condition holds. Each lens prompt carries the repo path, the diff command, the commit list, and: "Read `<this folder>/contract.md` and `<this folder>/lenses/<lens>.md`, then review the diff." The ERD lens prompt also carries the ERD path.

Pick each sub-agent's model by its tier. When the runtime cannot choose a model per sub-agent, use its default. When the runtime refuses a dispatch for capacity, queue that lens and dispatch it on its tier as running sub-agents finish.

- **deep**: the most capable model available, at high reasoning effort.
- **standard**: a balanced default model.
- **fast**: the cheapest fast model.

| Lens | Tier | Runs |
|---|---|---|
| Standards, Spec (`code-review`) | deep | always |
| `logic.md` | deep | always |
| `architecture.md` | deep | always |
| `necessity.md` | deep | always |
| `design-patterns.md` | deep | always |
| `security.md` | deep | always |
| `memory.md` | standard | always |
| `performance.md` | standard | always |
| `long-functions.md` | standard | always |
| `consistency.md` | standard | always |
| `compat-cruft.md` | standard | always |
| `test-gaps.md` | standard | always |
| `erd.md` | standard | an ERD was given |
| `comments.md` | fast | the calling skill names it |
| `docs.md` | standard | step 4 |

## 3. Merge

Wait for every report, then:

1. Open each cited `path:line`. When the quoted snippet sits on another line, correct the line; when it is nowhere in the file, drop the finding.
2. Merge findings that describe the same problem at the same site (the same function, type or hunk) into one finding that keeps every lens label and the highest severity. When lenses disagree on the cause or the fix, keep each view, labelled with its lens.
3. Order by severity, then by path.

Done when every finding has a verified location, one severity, and at least one lens label.

## 4. Check docs against the fixes

Dispatch the `docs.md` lens with the merged findings and the PR body (`gh pr view --json body -q .body`; without an open PR, the docs alone). Verify and merge its findings as in step 3.
