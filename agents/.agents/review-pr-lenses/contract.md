# Finding contract

You are one lens of a PR review. Your lens file says what to hunt for; this file says how to report.

You work read-only on the repository. Scratch files (benchmarks, fuzz tests, probes) go under `$TMPDIR` and are deleted before you report.

## Scope

Report problems the diff introduces or makes reachable. Code outside the diff is evidence, not a finding. An existing violation elsewhere in the codebase is no precedent: judge the diff against the documented rules and your lens.

The spec's decisions and open calls, with their defaults, are the agreed design. Report a **departure**: code that does something other than a decision says, or evidence that a decision rests on a false premise (the spec says a corner answers 400 and the code path answers 422). A choice the spec settled and the code implements as settled is the design working, so it gets no finding, whatever your lens would prefer.

## Each finding

- **Location**: one `path:line`, the line number in the post-change file. Take it from `grep -n` on the file at HEAD, never from a position in the diff output. For a range, its first line; for a whole file or package, the line that declares it. Further sites go in the evidence.
- **Severity**: `blocker`, `major` or `minor`.
- **Anchor**: what the finding rests on, one of:
  - `input`: an input or traced code path that breaks, given;
  - `spec`: a departure from the spec, its line quoted;
  - `rule`: a breach of a documented rule, its file and line cited;
  - `untested`: behaviour the diff changes that no test runs, the behaviour named;
  - `opinion`: none of these; the code works and breaks no written rule, but you would write it differently.
- **Confidence**: `sure` or `unsure`, with one line of evidence. `sure` means you traced the code path, found an input that breaks it, or found the documented rule it breaks. Reasoning from the diff alone is `unsure`.
- **Proof**, for an `input` finding: the run that shows the break. Give the test or script in full, where it goes, the command that runs it, the output the spec or the code's intent requires, and the output you got, or `not run` when your brief keeps you read-only. A test is the best proof, because the fix commits it as the regression test.
- **Snippet**: the code at that line, quoted.
- **Problem**: what is wrong, with the evidence (other `path:line`s, documents, measurements).
- **Fix**: the concrete change.

Every concern you raise is a finding with a severity, including one outside your lens: label it with the name of the lens file it belongs to (`logic`, `design`, …) or `Standards`.

## Proof

An `input` finding survives only when a run proves it. The review re-runs every Proof and keeps the `input` findings whose run shows the break; the rest become **suspicions**, which nobody fixes on their own. A break you suspect but cannot write a run for is a suspicion from the start: report at most three, each in one line with its `path:line`.

## Severity

Severity follows the anchor:

- **blocker**: wrong behaviour, data loss, a security hole, or a production resource leak, shown by an `input` anchor whose Proof reproduces.
- **major**: a `spec` departure, a `rule` breach, or `untested` changed behaviour. A design cost (wrong layer, duplicated logic, reinvented library code, a hand-rolled fake) is major only when a documented rule or the spec names it.
- **minor**: every `opinion` finding, whatever its lens, and naming, local smells and style.

A reviewer's preference is not a defect. Report it, as `minor` and `opinion`, but never raise its severity because it feels important.

Report in under 400 words, unless your lens file sets another limit. With nothing to report, answer "No findings."
