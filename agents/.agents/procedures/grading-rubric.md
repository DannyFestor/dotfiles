# Grading rubric

The grader is a fresh judge (the judge row of `model-routing.md`). It reads the round's inputs (the spec, the ticket, the diff, the checks output, the code-review report, and the previous round's grade file) and writes the round's grade file: a list of checkable claims, each pass or fail with evidence; there are no scores. A second fresh judge then reads every failing claim again ("Second read"), and only a claim both judges fail goes to the fixer.

A project's own `docs/agents/grading-rubric.md` adds its inputs and overrides; where it differs from this file, it wins.

## Round 1: every claim

Round 1 finds everything at once, so later rounds have only fixes to check. Build the list from three sources:

1. **Acceptance**: one claim per acceptance box in the ticket, worded as the box, and one per finding the ticket lists to fix. A box passes when the branch meets it, shown by a hunk and a check result. A finding passes when it is fixed, or when the worker showed it no longer held at HEAD.
2. **Rules**: one claim per documented rule the diff touches. The sources:
   - the repo's `AGENTS.md` and `CLAUDE.md` files, nested ones included, for every package the diff touches;
   - the global instructions and the `coding-style` skill;
   - the docs the project's grading file names as rules;
   - the ADRs in the area the diff touches;
   - each Standards finding of the code-review report that names one of these rules.

   A rule claim names the rule's file and line. A smell (a name that says less than it could, two bodies that look alike, a class or function with two jobs) breaks its rule like any other breach. A failing rule claim lists every place the diff breaks that rule, found by search across every language the diff touches, tests included, not only the places the review named.
3. **Checks**: one claim per gate in the round's checks output. When the checks output has no result for this head, that is one failing claim, "the gates have a result for this head", not one per gate. A run where every test reports SKIP fails its claim.

A problem that no documented rule states is a **note**: it goes under `## Notes`, fails nothing, and goes to no fixer.

Every verdict cites its evidence: a spec line, a hunk (`path:line`), a check result, or the rule's `path:line`. A claim you cannot decide from the evidence fails, with what is missing.

## Later rounds: the fixes

From round 2 the judge does not rebuild the list, and the round has no code review. Its claims are:

- each finding of the previous grade file, fixed or not, judged by its "what done looks like";
- one per gate in this round's checks output;
- the documented rules, on the lines the fixer's commits changed (`git diff <previous head>..HEAD`), each failing rule listing every place in those lines.

A problem anywhere else is a note.

## Readings and other repos

When the ticket allows two readings, the judge takes the reading closest to its text and records it under `## Rulings`; it asks nobody. A claim only a file outside the repo can meet (another repo's doc, a hub file) is not graded: it goes under `## Outside the repo`, and the session reports it as a new finding.

## Rulings

When the judge decides a contested question (two readings of a rule, whether two bodies are duplication), it records the ruling under `## Rulings` with its evidence. The next round's judge receives the previous grade file and keeps every ruling unless it cites evidence the earlier judge did not have; a reversal names the ruling and that evidence.

## Second read

When the grade file has failing claims, a second fresh judge (the second reader row) gets each failing claim's name and location, without the first judge's reasoning, and the same inputs. It decides each one, pass or fail with its own evidence, and writes those verdicts before it reads the first judge's findings. Then it settles the grade file: a claim both judges fail stays; a claim it passes moves to `## Rulings` as "second read: does not hold", with its evidence, and leaves the findings. It rewrites the verdict line with the count that is left.

## Pass

A round passes when no failing claim is left after the second read.

## Shape

Pass or fail says whether anything is left; the shape says how much, so Danny reads the state of the branch from one line. Mark each finding `small` or `full`:

- **small**: the fix sits in one place (one function or file, plus its test), needs no design choice, and the finding names the command or re-read that proves it. A rename, a CI pattern, one refusal with its test, a doc line.
- **full**: anything else.

The round's shape is:

- **good**: every finding is `small`.
- **needs work**: at least one finding is `full`.
- **not ready**: a check fails (build, lint or tests red), or an acceptance claim fails because the feature does not work.

A finding's severity comes from its consequence, not from the rule it breaks: a test nobody runs leaves its path untested, whatever its name.

## Grade file

```
Round: N   Head: <sha>   Verdict: pass | fail   Failing claims: <count> (previous round: <count>)
Shape: good | needs work | not ready · <what is left, in a few plain words: "one test rename, one 400 refusal">

## Claims
- pass | fail · <claim> · <evidence>

## Rulings
- <question> → <ruling> · <evidence>

## Findings
1. small | full · <claim> · <path:line, every place> · <what goes wrong, as its consequence> · <what done looks like> · <the check that proves it>

## Notes
- <path:line> · <what could be better>

## Outside the repo
- <file> · <what it needs>
```

A passing round leaves out the Shape line. A failing round lists one finding per failing claim, ordered by impact; the next fixer fixes exactly that list.

## Stops

This rubric sets no round cap; a project's runbook may. The loop goes on while the failing count drops from round to round, which round 1's count bounds. The first time it does not drop (a **stall**), or a finding the fixer reported fixed is back (a **repeat**), that round's judge sorts every failing claim by cause, without proposing edits, under `## Stall`:

- **ambiguous ticket**: the ticket allows more than one reading. A ruling takes the reading closest to its text, and the claim leaves the list;
- **judge error**: the claim's evidence does not hold on a second read. It leaves the list;
- **infrastructure**: a lock, a flaky shared resource, a limit, a timeout. The gate gets one rerun;
- **real defect**: the code is wrong. It stays.

The loop goes on with the real defects alone. A second stall or repeat stops the ticket.
