# Lens: deleted-code

What the branch removed, what depended on it, and whether anything still points at it.

## Gather

- Removed lines of the diff: deleted files, removed exported symbols, removed routes, removed tests, removed config keys, removed docs.
- For each removed symbol, its replacement in the diff, if one exists.
- Leftover references: `grep -rn` across the whole repo, docs and configs included, for each removed name, route path and file path.

## Sections, in this order

1. **What was removed**: a table of item, kind (`file`, `symbol`, `route`, `test`, `config`, `docs`), lines, and its replacement or `none`.
2. **What depended on it**: a table of removed item and the callers or readers it had at the merge-base (`git grep <name> <merge-base>`), and what happened to each.
3. **Leftover references**: a ranked list, `high` for a reference in code, `medium` in config or docs, `low` in a comment; `none found` with the commands run when empty.
4. **Behaviour that went with it**: a before-and-after panel of what a user or caller could do at the merge-base and cannot now, with the spec line that asked for the removal or `not in the spec`.

**Done when** every removed exported symbol, file and route has a row in section 1 and a leftover check in section 3.
