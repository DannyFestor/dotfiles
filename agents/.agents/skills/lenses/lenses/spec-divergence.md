# Lens: spec-divergence

Where the implementation differs from what the spec asked for.

## Gather

- The spec from `context.md`: every requirement, user story, acceptance line and decision, numbered as the spec numbers them or by order.
- The ticket text when `context.md` carries one in addition to the spec.
- The hunk and the test that cover each requirement, by `path:line`.

Without a spec, the page has one section, **Spec source**, that says `none` and what was looked for; the verdict is `skipped` and the digest status is `ok`.

## Sections, in this order

1. **Spec source used**: the paths or URLs, and the count of requirements found.
2. **Coverage**: one table, a row per requirement: its text shortened to one line, its state (`covered`, `partial`, `missing`, `different`), and the evidence `path:line` or test name.
3. **Missing**: a ranked list of `missing` and `partial` rows, each quoting the spec line.
4. **Not asked for**: a ranked list of behaviour in the diff that no requirement names, each with its hunk.
5. **Implemented differently**: a ranked list of `different` rows, each with the spec line, the code, and what the difference changes for a user.
6. **Spec and ticket disagree**: a table of contradictions between the spec and the ticket text; `none` when there is none.
7. **Verdict**: a verdict banner, `pass` when every row is `covered`, `mixed` when some are `partial` or `different` and none `missing`, `fail` otherwise, with the counts in the banner.

**Done when** every requirement has a row with a state and evidence.
