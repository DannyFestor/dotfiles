# Lens: test-map

Which behaviour the branch claims is proven by which test, and which behaviour is not.

## Gather

- Behaviours: the spec's requirements and acceptance lines from `context.md`; without a spec, the behaviours the production hunks implement, one per branch of logic.
- Tests: every test function the diff adds, changes or deletes, with what it asserts; read the assertions, not the names.
- Seams: the kinds of test the repo has (unit against mocks, database, HTTP integration, end to end).
- Results: the runs listed under **Test results** in `context.md`. Never run a test yourself. A test that no listed run covers is `not run`.

## Sections, in this order

1. **Behaviour to test**: a matrix table, a row per behaviour, a column per seam; a `tick` cell names its test in a `title` attribute or a footnote list below the matrix.
2. **Gaps**: a ranked list of behaviours with no tick, or a tick only at a seam that cannot observe the behaviour, each with the test that is missing.
3. **Tests changed or deleted**: a table of test, change, and why; a deleted test whose behaviour still exists is a `high` item in the gaps list too.
4. **Confidence per behaviour**: a table of behaviour and a pill: `ok` when a test asserts the behaviour at the seam that can observe it, `skipped` when no recorded run covers the test, `failed` when no test exists; and the recorded results, with their paths or links, in a collapsible block.

**Done when** every behaviour has a row in the matrix and in the confidence table.
