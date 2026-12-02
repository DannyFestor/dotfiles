# PR review procedure

`review-own-pr` follows this whole file; `review-pr` runs its own lean review over the same contract and lens files, and uses step 2's second reviewer and step 3.2's Proof runs. This file produces the merged finding list; the calling skill names any extra lenses, the output folder `<out>`, and writes the output. A project's layer may add its own inputs (the Standards point, a retro file, how to start its test services). Paths below are relative to this file's folder.

## 1. Pin the diff

Parse the calling skill's arguments:

- A token that names an existing file, relative to the current directory, is the **ERD**.
- A token that `git rev-parse --verify` resolves is the **base ref**; when only `origin/<token>` resolves after `git fetch origin <token>`, the base ref is `origin/<token>`. Default: the open PR's base (`gh pr view --json baseRefName -q .baseRefName`), resolved the same way, else `origin/main`.

Run `git diff <base>...HEAD` and `git log <base>..HEAD --oneline`. An empty diff ends the review: report it and stop.

## 2. Start the second reviewer, then dispatch the lenses

Every review carries the opinions of two providers: the lenses run on your session's provider, and one **second reviewer** runs on the other. Take its provider, model and effort from the second-reviewer line of `~/.agents/procedures/model-routing.md`.

Files in `<out>` carry the provider that wrote them: `<provider>-review.md` and `<provider>-checks.txt`, with `<provider>` one of `claude`, `codex`, `opencode`, `antigravity`.

The second reviewer works in a worktree of its own, so it can write and run proofs without touching the review folder: `git worktree add -b <branch>-second-review "${TMPDIR:-/tmp}/review-worktrees/<repo>-<branch>-second-review" HEAD`, with `<branch>` the current branch (the short HEAD SHA when detached) and `<repo>` the folder name. When that path or branch exists from an earlier run, remove it first, as step 3 does.

Start the second reviewer first, because it is the slowest reviewer: call `orchestrator_capabilities` once, then `delegate_task` with that `target`, `mode: "async"`, `role: "review"`, `title: "<repo> second review"`, and this brief, filled in. When the calling skill names a retro file for it, add the bracketed retro step; otherwise leave it out.

```
You are the second reviewer of a PR review, blind to the other reviewers. Break this change, and prove each break with a run. You commit nothing, push nothing and post nothing.

Worktree: <the second reviewer's worktree>, a throwaway checkout of the PR's head. Start every shell command with `cd <worktree> &&`.
Diff: `git diff <base>...HEAD`. Commits: `git log <base>..HEAD --oneline`.

Read first: the repo's AGENTS.md and CLAUDE.md (nested ones in every package the diff touches) and the documents they name; the spec: <spec paths, or the PR body>; <this folder>/contract.md; every checklist in <this folder>/lenses/.

Review the diff against those checklists, the repo's documented rules and the spec. Open nothing in <out> except your own files.
Install the dependencies and start the services the repo's AGENTS.md names for tests, then run the build, lint and tests of the packages the diff touches, and save their output to <out>/<your provider>-checks.txt. Write the tests and scripts that prove your findings in this worktree, where they would live in the repo, and run them; the worktree is removed after the review. Stop any service you started before your reply.

Every `input` finding carries the Proof you ran (contract.md, Proof). Report every finding in contract.md's shape, numbered X1, X2, …, ordered by severity, then path. <The calling skill's report bar, when it sets one.> Write them to <out>/<your provider>-review.md, headed `# <Provider> review: <repo> at <short head SHA>`, with a last section `## Checked` listing what you covered and the commands you ran.

[Then write a retro of your own review run to <retro file>, as the retro skill the calling skill names says. On a provider without Claude transcripts, take the token counts from your own session log (Codex: the last `token_count` event of `~/.codex/sessions/<date>/rollout-*.jsonl`): input, cached input, output.]

Reply with the findings list and one `Wrote: <path>` line per file you wrote.
```

The brief holds no finding of any other reviewer. Its own subagents, if it starts any, stay on its provider.

Then load the `code-review` skill with the **Standards point** and run its steps 1–4: they find the spec and the standards sources and build the Standards and Spec prompts. Append to both prompts: "Read `<this folder>/contract.md` and report in its shape. A breach of a documented standard is at least `major`; rate a baseline smell by the contract's severity list." Its findings go to step 3 below, in place of its step 5. The Standards point is `<base>`, unless the calling skill names the head a grade loop last judged: then Standards and Spec run only on what changed since. When that head is HEAD, skip them and record `Standards, Spec: graded at <sha>` in `<out>/<your provider>-review.md`.

In the same message as the Standards and Spec sub-agents, dispatch one sub-agent per lens in the table whose **Runs** condition holds, all in the foreground: the merge needs every report, so the message returning is the wait. Each lens prompt carries the repo path, the diff command, the commit list, the spec paths `code-review` found, and: "Read `<this folder>/contract.md`, `<this folder>/lenses/<lens>.md` and the spec, then review the diff." The ERD lens prompt also carries the ERD path.

Each lens's tier picks its model and effort from the review-tier table of `~/.agents/procedures/model-routing.md`, in your provider's column; dispatch it as `general-purpose` (on Claude), never as `Explore` or `Plan`, which load no `CLAUDE.md`. The second reviewer holds one of the fan-out slots there. When the runtime refuses a dispatch for capacity, queue that lens and dispatch it on its tier as running sub-agents finish.

| Lens | Tier | Runs |
|---|---|---|
| Standards, Spec (`code-review`) | deep | always |
| `logic.md` | deep | always |
| `design.md` | deep | always |
| `security.md` | deep | always |
| `performance.md` | standard | always |
| `long-functions.md` | standard | always |
| `consistency.md` | standard | always |
| `test-gaps.md` | standard | always |
| `erd.md` | standard | an ERD was given |
| `comments.md` | fast | the calling skill names it |
| `docs.md` | standard | step 4 |

## 3. Merge

Wait for every lens report and for the second reviewer's completion wake. When the lenses return first, end your turn: the wake brings its report. A second reviewer that failed or was stopped by a limit is recorded as `second reviewer: none (<reason>)` in the output, and the merge goes on without it.

Write your lenses' reports, as they returned and before any check, to `<out>/<your provider>-review.md`: one heading per lens, the Standards and Spec reports included. With the second reviewer's file beside it, each provider's raw findings stay on record, and the merged output shows which of them held.

Then remove the second reviewer's worktree: `git worktree remove --force <its path>` and `git branch -D <branch>-second-review`.

Treat the second reviewer's findings as one more lens report, then:

1. Open each cited `path:line`. When the quoted snippet sits on another line, correct the line; when it is nowhere in the file, drop the finding.
2. **Run every Proof** in the review folder, one at a time: put the test or script where the Proof says, run its command, delete the file, and check that `git status` shows the folder as it was. A proof that needs services runs after starting them as the repo's AGENTS.md says. An `input` finding whose run shows the break is **proven**; its Proof stays in the finding, for the fixer to commit as the regression test. An `input` finding without a Proof, or whose run does not show the break, moves to the **suspicions** with the output your run printed. The suspicions also take each reviewer's own list, at most three per reviewer.
3. Merge findings that describe the same problem at the same site (the same function, type or hunk) into one finding that keeps every lens label, the strongest anchor your re-read confirms (`input`, `spec`, `rule`, `untested`, then `opinion`), the highest severity that anchor allows (contract.md, Severity), and `sure` when any lens was sure and your re-read in 1 confirms it. When lenses disagree on the cause or the fix, keep each view, labelled with its lens.
4. Give each finding its **source**: the provider whose reviewers raised it, `Claude`, `Codex`, `OpenCode` or `Antigravity`, or both joined by a comma when both did. A second-reviewer finding keeps its own lens labels.
5. Order by severity, then by path.

Done when every finding has a verified location, one anchor, one severity, at least one lens label and a source, and every `input` finding is proven or among the suspicions.

## 4. Check docs against the fixes

Dispatch the `docs.md` lens with the merged findings and the PR body (`gh pr view --json body -q .body`; without an open PR, the docs alone). Append its report to `<out>/<your provider>-review.md`, then verify and merge its findings as in step 3; its source is your provider.
