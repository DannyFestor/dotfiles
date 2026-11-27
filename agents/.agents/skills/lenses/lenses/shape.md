# Lens: shape

Why the diff touches as many files as it does, and how the lines split by kind.

## Gather

- The numstat and the untracked files from `context.md`. Count untracked files with `wc -l` and list them apart from the numstat.
- The repo's agent instructions, for any list of generated folders.
- One reason per file: the hunk, the commit subject, or the spec.

## Kinds

Assign each file one kind by the first rule that matches:

1. **generated**: a "Code generated" or "DO NOT EDIT" header, a lockfile, a checksum file, a `mocks/` folder, or a folder the agent instructions name as generated and the diff does not edit by hand.
2. **test**: the language's test naming (`_test.go`, `.test.ts`, `test_*.py`, `__tests__/`, a test or fixtures folder).
3. **schema**: migrations and schema definition files.
4. **docs**: `docs/`, Markdown, OpenAPI and other documentation formats.
5. **config**: CI, build, container, linter and environment files.
6. **scripts**: `scripts/`, `bin/`, `Makefile`.
7. **production**: everything else.

## Sections, in this order

1. **Totals by kind**: stat cards, then a table of kind, files, added, removed, and a bar of the share of added lines.
2. **Every file**: one table, grouped by kind with `tr.group` rows, sorted by added lines; columns are file, `+ / −`, a stacked bar, and the reason the branch touched it.
3. **Files grouped by reason**: one `<h3>` per reason with its file list and a paragraph; a file in two groups is named in both with its line split.
4. **Classifications a human may dispute**: a ranked list; each item states the rule applied and the fact that argues against it. An untracked file that the diff does not count is always an item here.

**Done when** every numstat row and every untracked file has one kind and one reason, and the kind totals add up to the numstat totals.
