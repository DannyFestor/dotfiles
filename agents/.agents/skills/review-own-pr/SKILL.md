---
name: review-own-pr
description: Review your own PR and write a fix plan that a fresh session executes after /handoff.
argument-hint: "[erd-path] [base-ref]"
disable-model-invocation: true
---

Review the current branch and write a report that a fresh session fixes from.

1. Follow `~/.agents/review-pr-lenses/review.md` with `$ARGUMENTS`, naming `comments.md` as an extra lens.
2. Write the report below to `$TMPDIR/review-own-pr/<repo>-<branch>.md` (`/tmp` when `$TMPDIR` is unset), where `<repo>` is `basename -s .git "$(git remote get-url origin)"` and `<branch>` is `git branch --show-current`, else the short HEAD SHA.
3. Print the report path, the finding count per severity, and: "Run /handoff; it references this report by path."

## Report

```
# Review: <repo> <branch> against <base>

Spec: <the spec source code-review found, or "none">

## Findings

### F1 · blocker · logic, performance · internal/order/handler.go:42
> quoted snippet
Problem: …
Fix: …

## Fix plan

### Phase 1, batch 1: F1, F4, F9
Files: internal/order/handler.go, internal/order/stock.go

### Phase 2: F12, F30, F31

## Instructions for the fixing session
…
```

**Findings** carry IDs `F1`, `F2`, … in the merged order. Each keeps every lens label, and every view when lenses disagree. A comments finding's fix stays "delete", whatever other lenses say about that comment.

**Fix plan** puts every finding in exactly one place:

- **Phase 1** holds every finding that carries a lens label other than `docs` and `comments`, grouped into batches whose file sets are disjoint: findings whose fixes touch a common file share a batch. A finding with disagreeing views counts the files of every view.
- **Phase 2** holds the findings labelled only `docs` or `comments`: docs first, then the comment deletions. They run after phase 1, because phase 1 fixes move the lines they point at and change the text the docs describe.

**Instructions for the fixing session**, verbatim with `<branch>` filled in:

> Before phase 1, show me each finding whose lenses disagree, with every view, and apply the view I choose. Phase 1: fix each batch in its own worktree, in parallel, one sub-agent per batch. Set up each worktree with the `using-git-worktrees` skill. Each sub-agent starts with `git reset --hard <branch>` and confirms `git rev-parse HEAD` equals the tip of `<branch>` before any edit. Batches share no files, so merge them back onto `<branch>` in any order. Phase 2: on `<branch>`, apply the docs findings, then delete the listed comments at their current lines. Then run the repo's tests and linters on `<branch>`.
