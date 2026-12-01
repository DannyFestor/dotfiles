---
name: review-pr
description: Review someone else's PR by number and leave the findings as one pending GitHub review that Danny submits himself. Use only when Danny, a runbook or a skill names it.
argument-hint: "<PR number or URL> [--erd <path>]"
---

Review another person's PR and leave the findings that matter as one **pending** review on GitHub. Only Danny sees a pending review; he edits and submits it himself. This skill changes no code and never submits a review on its own: invoking it is consent to create the pending review, nothing more.

A project's own `hub-review-pr` layer may name where the review runs, the checkout, `<out>`, the spec source and its test services; follow this file with those inputs.

## 1. Pin the PR

- The argument is a PR number or URL; `--erd <path>` names the ERD. A number alone belongs to the repo of the current directory; a URL names its repo.
- Read it: `gh pr view <PR> --repo <owner>/<repo> --json number,url,title,author,headRefName,headRefOid,baseRefName`.
- The local checkout is the current directory when its `origin` is that repo. Otherwise stop and say so. Read the checkout's `AGENTS.md` or `CLAUDE.md` for the repo's rules.
- `<out>` is `$TMPDIR/review-pr/<repo>-<number>/` (`/tmp` when `$TMPDIR` is unset).

## 2. Check it out

In the local checkout: `git fetch origin <baseRefName> pull/<number>/head`, then `git worktree add -b review-<number> "${TMPDIR:-/tmp}/review-worktrees/<repo>-review-<number>" <headRefOid>`. When that path or branch exists from an earlier run, remove them first, as step 6 does. The whole review works in this worktree.

## 3. Review

Only the findings worth posting are wanted: `blocker` or `major`, and `sure`. A review looks for these alone and never writes the rest down. Findings take the shape of `~/.agents/review-pr-lenses/contract.md`; the checklists are the lens files in `~/.agents/review-pr-lenses/lenses/`.

1. **Spec**: the ERD when given, else the ticket named in the PR title or body, fetched as the repo's issue-tracker doc says, else the PR body.
2. **Size**: in the worktree, sum the added and deleted lines of `git diff --numstat origin/<baseRefName>...HEAD`, leaving out generated files (as `comments.md` defines them) and lockfiles.
3. **300 lines or fewer**: review the diff yourself in one pass, with the checklists of all three reviewers below. Start no subagents.
4. **More than 300 lines**: the review carries the opinions of two providers. First start the second reviewer as `~/.agents/review-pr-lenses/review.md` step 2 says, with this worktree, `<out>`, the spec of 3.1 and the report bar "Report only `blocker` or `major` findings you are `sure` of." Then dispatch the three reviewers below as `general-purpose` subagents, in one message, in the foreground. Each prompt carries the worktree path, the diff command, the commit list, the spec, the PR body, its checklist paths, and: "Read `~/.agents/review-pr-lenses/contract.md`, then review the diff against your checklists. Report only `blocker` or `major` findings you are `sure` of, each `input` finding with its Proof (contract.md), in under 300 words. With none, answer 'No findings.'" When they return before the second reviewer, end your turn: its completion wake brings its report.

Each reviewer's model and effort come from the review-tier table of `~/.agents/procedures/model-routing.md`, in your provider's column.

| Reviewer | Checklists | Tier |
|---|---|---|
| Correctness | `logic.md`, `security.md`, `performance.md` | deep; correctness and spec reviewers |
| Spec | the spec; `erd.md` when an ERD is given; `docs.md` point 1, for the repo's docs and the PR body; `test-gaps.md` | deep; correctness and spec reviewers |
| Design | the repo's documented standards (its `AGENTS.md` or `CLAUDE.md` and the documents they name), `design.md`, `consistency.md` | design reviewer |

5. **Verify**: first write your own findings as they stand, the single pass's or the three reviewers' reports as they returned, to `<out>/<your provider>-review.md`. The second reviewer has written `<out>/<its provider>-review.md` and `-checks.txt`. Treat its findings as one more reviewer's. Open each finding's `path:line`. Correct a line that moved; drop a finding whose snippet is gone, or whose evidence does not hold on a re-read, or that is not `sure` and `blocker` or `major` after it. Run every Proof as `review.md` step 3.2 says; an `input` finding no run proves is not posted and goes under `## Suspicions` in `review.md`. Merge findings at the same site into one, with every reviewer's label and the higher severity. When reviewers disagree on the cause or the fix, keep each view with its label. Give each finding its source as `review.md` step 3 says: `Claude`, `Codex`, or both.

## 4. Write `<out>/review.md`

```
# Review: <repo> #<number> <title> (<author>) at <short head SHA> against <base>

Size: <changed lines> lines, <one pass | three reviewers and the second reviewer on <provider>>. Spec: <the spec source>.

## Posted
<one block per posted finding: path:line · severity · source · reviewer labels, then the comment text>

## Suspicions
<one line per input finding no run proved: path:line · source · the suspected break · what the run showed>

## Checked
<one line per reviewer, the second reviewer included, or one line for the single pass: the checklists it covered and its finding count after step 3.5>
```

## 5. Create the pending review

Write the request to `<out>/pending-review.json` and send it with `gh api repos/<owner>/<repo>/pulls/<number>/reviews --method POST --input <out>/pending-review.json`. Leave out `event`: that keeps the review pending.

```json
{
  "commit_id": "<headRefOid>",
  "body": "[<your provider>]: <the summary>",
  "comments": [
    {"path": "<path>", "line": <line>, "side": "RIGHT", "body": "[<source>]: **<severity>**: <comment text>"}
  ]
}
```

- **The top-level comment** (`body`) starts with your provider's name in brackets, `[Claude]: ` in a session on Claude, and says in two or three sentences what the PR does well and the posted findings' overall direction.
- **Every finding** is an inline comment inside this review, starting with its source in brackets: `[Claude]: `, `[Codex]: ` or `[Claude, Codex]: `. A finding whose line is outside the diff's hunks goes into the top-level comment as a bullet with its `path:line`, since GitHub accepts inline comments only on diff lines.
- When GitHub refuses because Danny already has a pending review on this PR, stop: report that and the path of `review.md`, and post nothing.
- **No finding to post**: create no review. A small diff often has none; `review.md` still records what was checked.

Write every comment in ASD-STE100 Simplified Technical English:

- Short sentences. One fact or one instruction per sentence.
- Active voice, present tense, simple words, the same word for the same thing.
- Name the fault and the fix, so the author can act on it unchanged. A finding with several sites sits on its first site and names the others. When reviewers disagree, give each view its own sentences.

## 6. Clean up and report

Stop any service the review started in the worktree, then `git worktree remove --force <path>` and `git branch -D review-<number>`. Remove the second reviewer's worktree, when there was one, as `review.md` step 3 says. Report the PR URL, the number of posted comments, and the path of `review.md`.

## 7. Submit, only on Danny's word

When Danny says to post the review, submit it as a comment, neither approving nor requesting changes: `gh api repos/<owner>/<repo>/pulls/<number>/reviews/<review id>/events --method POST -f event=COMMENT`. Report the review's URL. Any other event (`APPROVE`, `REQUEST_CHANGES`) only when he names it.
