---
name: review-own-pr
description: Review your own PR and write a fix plan that a fresh session executes after /handoff.
argument-hint: "[erd-path] [base-ref]"
disable-model-invocation: true
---

Review the current branch and write a report that a fresh session fixes from.

1. `<out>` is `$TMPDIR/review-own-pr/<repo>-<branch>/` (`/tmp` when `$TMPDIR` is unset), where `<repo>` is `basename -s .git "$(git remote get-url origin)"` and `<branch>` is `git branch --show-current`, else the short HEAD SHA.
2. Follow `~/.agents/review-pr-lenses/review.md` with `$ARGUMENTS` and `<out>`, naming `comments.md` as an extra lens. Keep `unsure` findings: the fixing session confirms them before it fixes.
3. Write the report below to `<out>/review.md`.
4. Print the report path, the finding count per severity, per anchor and per source, how many `input` findings are proven, how many findings are under `Not fixed` and `Suspicions`, and: "Run /handoff; it references this report by path."

## Report

```
# Review: <repo> <branch> against <base>

Head: <full HEAD SHA>
Spec: <the spec source code-review found, or "none">
Raw findings: <out>/<your provider>-review.md, <out>/<second provider>-review.md
Second reviewer: <provider and model>, or none (<reason>)
Findings per source: Claude <n>, Codex <n>, both <n>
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

### Phase 2: F12, F30, F31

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

- **Phase 1** holds every finding that carries a lens label other than `docs` and `comments`, grouped into batches whose file sets are disjoint: findings whose fixes touch a common file share a batch. A finding with disagreeing views counts the files of every view.
- **Phase 2** holds the findings labelled only `docs` or `comments`: docs first, then the comment deletions. They run after phase 1, because phase 1 fixes move the lines they point at and change the text the docs describe.

**Instructions for the fixing session**, verbatim with `<branch>` filled in:

> Fix only the findings in the fix plan, and change nothing a finding does not ask for. Leave the `Not fixed` and `Suspicions` lists alone. For each proven `input` finding, first add its Proof test to the repo and see it fail, then fix until it passes; it is committed with the fix as the regression test. Before you fix an `unsure` finding, confirm it: trace the path, run the input, or re-read the rule. When it does not hold, do not fix it: move it under `## Not fixed` in review.md with `dropped: <evidence>`. Before phase 1, show me each finding whose lenses disagree, with every view, and apply the view I choose. Phase 1: fix each batch in its own worktree, in parallel, one sub-agent per batch, on the builder row of `~/.agents/procedures/model-routing.md`. Set up each worktree with the `using-git-worktrees` skill. Each sub-agent starts with `git reset --hard <branch>` and confirms `git rev-parse HEAD` equals the tip of `<branch>` before any edit. Batches share no files, so merge them back onto `<branch>` in any order. Phase 2: on `<branch>`, apply the docs findings, then delete the listed comments at their current lines. Then run the repo's tests and linters on `<branch>`.
