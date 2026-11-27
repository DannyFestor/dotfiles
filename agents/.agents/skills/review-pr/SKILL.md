---
name: review-pr
description: Review someone else's PR and report every finding as a paste-ready GitHub comment in simplified technical English.
argument-hint: "[erd-path] [base-ref]"
disable-model-invocation: true
---

Review the current branch and report every finding as a GitHub-ready comment.

1. Follow `~/.agents/review-pr-lenses/review.md` with `$ARGUMENTS`. It ends with a merged, severity-ordered finding list.
2. Write the output below.

## Output

One comment per finding, grouped by severity, in this shape (location · severity · lens labels):

```
**src/watcher.ts:42** · major · memory
The `watch()` call adds a listener each time the function runs. Nothing removes it. Remove the listener in the cleanup step.
```

Write each comment in ASD-STE100 Simplified Technical English:

- Short sentences. One fact or one instruction per sentence.
- Active voice, present tense, simple words, the same word for the same thing.
- Name the exact location, the fault, and the fix, so a person can paste it into GitHub and an agent can act on it unchanged. A finding with several sites sits on its first site and names the others. When lenses disagree, give each view its own sentences, introduced by its lens label.

Close with one line per lens: its finding count after the merge and its most severe finding. A lens that did not run gets "not run" and the reason.
