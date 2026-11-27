# Lens: ask

One question the user asked about the branch, answered from the code.

The question is the `Question:` line of your prompt. The page's title is the question.

## Gather

- The hunks, files, tests and spec lines that bear on the question.
- The surrounding code when the diff alone cannot answer it.

## Sections, in this order

1. **The answer**: one paragraph, the answer first, then the condition it depends on.
2. **Evidence**: a table of claim and `path:line`, test name, or spec line; one visual form that shows the mechanism.
3. **What the answer depends on**: a ranked list of assumptions, each with how to check it.

**Done when** every sentence of the answer has a row in the evidence table.
