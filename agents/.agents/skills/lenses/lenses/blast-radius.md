# Lens: blast-radius

What else the change can break: every caller of a changed symbol, every endpoint whose behaviour moved, every table and config the branch touches.

## Gather

- Changed exported symbols: lines matching `^[-+](func|type|const|var|export|def|class) ` in the diff, plus signatures whose body changed.
- Callers of each: `grep -rn` or the language server across the whole repo, outside the diff included.
- Routes: changed route registrations and handlers; which request shapes or status codes moved.
- Storage: migrations, schema files, queries whose `WHERE` or indexes changed.
- Config and environment variables read by changed code.

## Sections, in this order

1. **Changed symbols and their callers**: a table of symbol, kind of change (`new`, `signature`, `behaviour`, `removed`), caller count, and the callers by `path:line`. One call graph SVG for the symbol with the most callers.
2. **Endpoints whose behaviour changed**: a table of route, what a client sees now that it did not before, and the status codes that moved.
3. **Tables and queries touched**: a table of relation, change, and what existing rows it affects; a `risk` callout for any locking or data-rewriting migration.
4. **Callers not updated**: a ranked list of call sites that still use an old shape, name or assumption; `none found` with the commands run when the list is empty.
5. **Risk ranking**: a ranked list of the places most likely to break, each with the reason and the test that would catch it or `no test`.

**Done when** every changed exported symbol has a caller count, and every caller outside the diff is listed.
