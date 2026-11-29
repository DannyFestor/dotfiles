---
name: review-pr
description: Review someone else's PR and report every finding as a paste-ready GitHub comment in simplified technical English.
argument-hint: "[erd-path] [base-ref]"
disable-model-invocation: true
---

Review the current branch and report every finding as a GitHub-ready comment.

1. `<out>` is `$TMPDIR/review-pr/<repo>-<branch>/` (`/tmp` when `$TMPDIR` is unset), where `<repo>` is `basename -s .git "$(git remote get-url origin)"` and `<branch>` is `git branch --show-current`, else the short HEAD SHA.
2. Follow `~/.agents/review-pr-lenses/review.md` with `$ARGUMENTS` and `<out>`. It ends with a merged, severity-ordered finding list and the suspicions.
3. Write the output below in chat, and print the path of `<out>`.

## Output

One comment per finding, grouped by severity, in this shape (location · severity · anchor · source · lens labels):

```
**src/watcher.ts:42** · major · input · Claude, Codex · logic
The `watch()` call adds a listener each time the function runs. Nothing removes it. Remove the listener in the cleanup step.
```

An `input` finding becomes a comment only when its Proof reproduced; a suspicion never becomes a comment. List the suspicions after the comments, one line each: `path:line` · source · the suspected break · what the run showed.

Write each comment in ASD-STE100 Simplified Technical English:

- Short sentences. One fact or one instruction per sentence.
- Active voice, present tense, simple words, the same word for the same thing.
- Name the exact location, the fault, and the fix, so a person can paste it into GitHub and an agent can act on it unchanged. A finding with several sites sits on its first site and names the others. When lenses disagree, give each view its own sentences, introduced by its lens label.

Close with one line per lens, the second reviewer included: its finding count after the merge and its most severe finding. A lens that did not run gets "not run" and the reason.
