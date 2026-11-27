# Lens: troubles

What went wrong on the way to this branch: attempts that were reverted, files reworked again and again, time spent on dead ends, and what is still shaky.

## Gather

Git evidence, always:

- `git log <merge-base>..HEAD --format='%h|%ad|%s' --date=short --name-only` for the commits and the files each touched.
- Files in two or more commits: `git log <merge-base>..HEAD -p --follow -- <file>` to see what each commit undid of the previous one.
- Commit subjects that say fix, revert, again, rename, back or retry.

Transcript evidence, when `context.md` names a transcript location:

- Claude Code: `~/.claude/projects/<cwd with every / replaced by ->/*.jsonl`, newest first; pick the files whose content names the branch or its files. Read with `grep` for `"error"`, `FAIL`, `panic`, `revert`, `instead`, `actually`, and the tool results around each hit.
- OpenCode: `opencode session list`, then `opencode session export <id>` for the sessions of this repo on the branch's dates.

When you are a fork of the implementing session, your own memory of the session counts as evidence and is cited as "session memory"; the git evidence stays in the page beside it, and a disagreement between the two is itself a trouble.

## Sections, in this order

1. **Timeline**: a timeline of the commits; an item that reworked an earlier commit gets `class="churn"` and names the commit it reworked.
2. **Reverts and churn**: a churn heat strip of every file by commit count, then a table of the files with two or more commits: file, commits, what the later commits changed about the earlier ones.
3. **Where the time went**: a bar chart of attempts or themes by the number of commits, transcript turns, or tool calls each consumed, with the unit named.
4. **What is still shaky**: a ranked list of places the history shows uncertainty: a rule rewritten twice, a test changed to pass, a note left in a commit message, an open question in the spec's comments.
5. **Evidence**: collapsible blocks with the commit hashes, diff excerpts and transcript quotes that each item above cites.

**Done when** every file with two or more commits has a row that explains the rework.
