# Lens: reading-order

The order in which a reviewer opens the changed files so that each file is understood by the time it is reached.

## Gather

- Every file in the numstat and every untracked file.
- For each, what it depends on among the other changed files (imports, calls, the spec section it implements).
- The size of each file's change, to tell a skim from a read.

## Sections, in this order

1. **Entry point**: one paragraph naming the one file or spec section to open first and why, with a call tree from it.
2. **The order**: numbered steps, one per file, each with the reason it comes here and what the reader knows after it. A file that is only understood after another comes after it.
3. **Files safe to skim**: a table of file, lines, and the one-line reason a skim is enough (a rename, a generated file, a helper the order already explained).
4. **Reading plan**: a bar chart of the steps by lines to read, so the reader can plan the session.

**Done when** every changed file appears exactly once, in the order or in the skim table.
