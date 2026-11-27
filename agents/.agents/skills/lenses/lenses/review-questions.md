# Lens: review-questions

The questions a senior reviewer asks before approving this branch, ranked, each with where to look and what a good answer looks like.

## Gather

- Every production hunk and the spec's decisions from `context.md`.
- The repo's documented standards (agent instructions, coding standards, ADRs) where the diff touches what they govern.
- Tests that answer a question already, by `path:line`.

## Sections, in this order

1. **Questions to ask**: a ranked list, `high` for a question about correctness or data, `medium` for design, `low` for naming and style. Each item: the question in one sentence, where to look (`path:line`), and what a good answer looks like in one sentence.
2. **Questions the branch already answers**: a table of question, the answer, and the evidence (`path:line`, test, spec line, ADR).
3. **Questions for the author**: a ranked list of what only the author can answer: a choice the diff makes without a recorded reason, a decision the spec leaves open.

**Done when** every production file has at least one question in section 1 or 2, or a row in a short table of files that need none, with the reason.
