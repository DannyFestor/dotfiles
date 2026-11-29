---
name: pr-feedback
description: "Use when Danny hands you comments on a pull request, from colleagues or bots, to weigh and answer before changing code."
---

# PR feedback

Weigh each comment before any code changes. A comment can be right and still not be worth acting on. Every fix adds code the next reviewer reads, and a nit answered with a new error code, config field or signature change draws the next round of comments.

## Weigh each comment

1. **Holds?** Reproduce it with a failing test, a traced code path, or the spec or rule line it cites. A claim you cannot make fail does not hold.
2. **Worth it in this PR?** It is when it fixes a real bug, a broken requirement or a documented rule, or makes an improvement you can name in one line, and the fix is about the size of the comment.
3. Give it one verdict:
   - **fix**: it holds and is worth it.
   - **reply**: it holds, but this PR can do without it. This is the default when the reviewer calls it a nit, optional or "not needed for this PR", unless the fix is a few lines in one place. The reply says why; a follow-up ticket candidate goes into the report.
   - **decline**: it does not hold, or it goes against the spec or a decision already made. The reply cites the evidence.
   - **ask Danny**: the fix grows past the comment (a new error code, config field or public signature, files the comment does not name), or it is a judgement call. Default: reply.
4. A comment on code that an earlier feedback fix added: first check whether simplifying or undoing that fix answers it better than another patch.

Bot comments get the same weighing; draft replies only to people. After a PR has an approval, or once Danny says to merge, only a comment shown by a failing test to break behaviour or lose data is a fix; everything else is a reply or a follow-up.

## Report to Danny

Before any code changes, one row per comment:

| # | Reviewer | Comment | Holds | Verdict | Cost | Reason |
|---|---|---|---|---|---|---|

Then the reply drafts, in Danny's voice. Fix and post on Danny's yes.

## The fix brief

Each fix goes to the implementer with its reason and the check that proves it, and this line: "When you cannot make the problem fail, change no code; report why and draft a reply. Change only what the fix needs."
