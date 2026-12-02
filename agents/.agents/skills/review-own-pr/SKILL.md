---
name: review-own-pr
description: Review your own PR and write a fix plan that one session executes in the PR's worktree. Use only when Danny, a runbook or a skill names it.
argument-hint: "[erd-path] [base-ref]"
---

Review the current branch and write a report that a session fixes from, in this same worktree. A finding gets fixed only when it rests on evidence: reviewers always find something more, and fixing their preferences pulls the code away from the spec without making it better.

A project's own `hub-review-own-pr` layer may name `<out>`, a retro file for the second reviewer, its lint command and where open calls go; follow this file with those inputs.

1. `<out>` is `$TMPDIR/review-own-pr/<repo>-<branch>/<N>/` (`/tmp` when `$TMPDIR` is unset), where `<repo>` is `basename -s .git "$(git remote get-url origin)"`, `<branch>` is `git branch --show-current` (else the short HEAD SHA) with `/` replaced by `-`, and `<N>` the next free review round number, from 1.
2. Round 1: follow `~/.agents/review-pr-lenses/review.md` with `$ARGUMENTS`, this worktree as the folder the review runs in, and `<out>`, naming `comments.md` as an extra lens. Keep `unsure` findings: the fixing session confirms them before it fixes. Round 2 and later: run the re-check below instead.
3. Write the report below, the merged findings, to `<out>/review.md`.
4. Print the report path, the finding count per severity, per anchor and per source, how many `input` findings are proven, and how many findings are under `Not fixed` and `Suspicions`.

## Re-check (round 2 and later)

From round 2 on, the review checks the previous round's fixes, not the whole branch again.

- `<prev>` is round `<N-1>`'s folder. `<from>` is the `Head:` SHA of `<prev>/review.md`. Without it, stop and report it.
- Dispatch one `general-purpose` sub-agent on the deep tier of the review-tier table of `~/.agents/procedures/model-routing.md`, in your provider's column. No lenses and no second reviewer. Its prompt carries the worktree path, `git diff <from>..HEAD`, `git log <from>..HEAD --oneline`, the path of `<prev>/review.md`, the spec paths, `~/.agents/review-pr-lenses/contract.md`, and: "For each finding in the fix plan of `<prev>/review.md`, say whether its fix landed where the finding pointed and does what its Fix says: `held`, or `not held` with evidence. Then report findings that the fix diff itself introduces, in contract.md's shape, only with an `input` (with its Proof), `spec`, `rule` or `untested` anchor. Leave out opinions and anything outside the fix diff. Under 400 words."
- Write its report as it returned to `<out>/<your provider>-review.md`. Verify each `path:line` and run each Proof as `review.md` steps 3.1 and 3.2 say. A `not held` fix becomes a finding again, with its earlier anchor and severity. The report's `Second reviewer:` line reads `none (re-check)`, and a `## Fix check` section before `## Findings` lists each earlier finding with `held` or `not held`.

## Report

```
# Review: <repo> <branch> against <base>

Head: <full HEAD SHA the review read>
Spec: <the spec source code-review found, or "none">
Raw findings: <out>/<your provider>-review.md, <out>/<second provider>-review.md
Second reviewer: <provider and model>, or none (<reason>)
Findings per source: <provider> <n> per provider, both <n>
Findings per anchor: input <n> (all proven), spec <n>, rule <n>, untested <n>, opinion <n>
Suspicions: <n>

## Findings

### F1 · blocker · input · proven · Claude, Codex · logic, performance · internal/order/handler.go:42
> quoted snippet
Problem: …
Proof: <test or script in full, where it goes, the command, the output required, the output it printed>
Fix: …

## Fix plan

### Phase 1, batch 1: F1, F4, F9
Files: internal/order/handler.go, internal/order/stock.go

### Phase 2, sweeps: F7

### Phase 3, docs and comments: F12, F30, F31

## Not fixed

- F15 · minor · opinion · design · internal/order/stock.go:88 · <the suggestion in a few words>

## Suspicions

- S1 · Codex · internal/order/stock.go:120 · <the suspected break in a few words> · <why the run did not show it, or "no run">

## Instructions for the fixing session
…
```

**Findings** carry IDs `F1`, `F2`, … in the merged order. Each keeps its anchor, its source, every lens label, its confidence (`proven` for an `input` finding), and every view when lenses or providers disagree. A comments finding's fix stays "delete", whatever other lenses say about that comment.

**The fix gate** decides what gets fixed. A finding enters the fix plan when its anchor is `input`, `spec`, `rule` or `untested`. Every `opinion` finding goes under **Not fixed**, one line each. Danny reads that list and may name findings from it to fix; no session moves one into the fix plan on its own. **Suspicions** are not findings: an `input` claim no run proved. They stay out of the fix plan, with the same rule: only Danny moves one in.

**Fix plan** puts every finding that passed the gate in exactly one place:

- **Phase 1** holds every code finding, grouped into batches whose file sets are disjoint: findings whose fixes touch a common file share a batch. A finding with disagreeing views counts the files of every view. A batch that would touch only docs files moves to phase 3. A batch of more than 8 findings is split into numbered sub-batches that run one after another, structural moves (package moves, mock generation) first. A batch of at most two findings is done by the fixing session inline, or joins one builder that runs the other small batches in sequence.
- **Phase 2** holds the **sweeps**: findings whose fix is one mechanical edit repeated across many files (a rename, a factory at every call site). They run after phase 1 on the merged result, so they never pull unrelated findings into one batch.
- **Phase 3** holds the findings labelled only `docs` or `comments`: docs first, then the comment deletions. They run last, because earlier fixes move the lines they point at and change the text the docs describe.

**Instructions for the fixing session**, verbatim with `<branch>` filled in:

> Fix only the findings in the fix plan, and change nothing a finding does not ask for. For each proven `input` finding, first add its Proof test to the repo and see it fail, then fix until it passes; it is committed with the fix as the regression test. Leave the `Not fixed` and `Suspicions` lists alone. Before you fix an `unsure` finding, confirm it: trace the path, run the input, or re-read the rule. When it does not hold, do not fix it: move it under `## Not fixed` in review.md with `dropped: <evidence>`. For each finding whose lenses disagree, follow the project's Autonomy: In the loop, show Danny every view and apply the one he chooses; in a Pipeline, pick the view you judge right, record it as an Open call with that view as the default, and apply it. Phase 1: one sub-agent per batch, all dispatched in one message in the foreground, all working in this worktree on `<branch>`. Batches share no files. The sub-batches of a split batch do share files, so they run in turn: one sub-agent each, the next dispatched when the one before has returned. A batch of at most two findings that the plan did not join to another small batch you fix yourself. Each batch sub-agent only edits its files and runs the tests of the packages it touched; it never runs the repo's lint or full test suite, and it does not commit. Its model comes from the builder row of `~/.agents/procedures/model-routing.md`, in your provider's column. When every batch has returned, read the merged diff of phase 1 and check each fix applies where its finding pointed: green checks do not show a guard added where it cannot apply. Then run the repo's lint and full unit tests once, fix what they report, and commit. Phase 2: apply the sweeps on the result, run the tests, commit. Phase 3: apply the docs findings, then delete the listed comments at their current lines, commit. Then run the repo's tests and linters once more on `<branch>`.
