# Lens: explain

A reviewer who did not write the branch understands what changed and why after one read.

## Gather

- Every hunk of the diff, tests included.
- The spec from `context.md`, read in full.
- For every changed function: its callers and the code around it, enough to say what it did before.

## Sections, in this order

1. **What changed**: stat cards for files, added and removed lines, and commits. One paragraph that names the feature in the spec's words.
2. **Before and after**: a before-and-after panel, then one diff-shaped sketch of the structure that moved.
3. **Walkthrough by concern**: one `<h3>` per concern, in the order a reader needs them, each ending where the next begins. Each concern gets one text shape or diff view and names its files. Every production hunk belongs to exactly one concern.
4. **One worked example**: one request, job or call with real data, as a sequence diagram or a flowchart, with the values at each step.
5. **Open questions**: a ranked list of what the diff leaves unclear, each with where to look.

**Done when** every production hunk is placed in one concern and the worked example uses values that appear in the tests.
