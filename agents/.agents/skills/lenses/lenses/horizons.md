# Lens: horizons

What this branch makes possible or necessary next: modules to deepen, improvements the spec put off, features next to this one, and other follow-ups. Each item is a proposal with its evidence, for Danny to accept or drop.

## Gather

- The spec's out-of-scope list, deferred decisions, follow-ups and further notes from `context.md`.
- The modules the diff touches: their interfaces, their callers, and the tests that reach them. Use the vocabulary of the `codebase-design` skill (deep module, seam, interface) when it is installed.
- Neighbouring code that does the same job for another resource or route, and the linked tickets in the spec.
- Notes left in commits, `TODO` and `FIXME` lines the diff adds or touches, and gaps in docs, logs or metrics near the change.

## Sections, in this order

1. **Deepening opportunities**: a ranked list of at most five places where the diff left a module shallow or a seam missing. Each item: the module and `path:line`, what a deeper interface would hide, and what it would make easier.
2. **Future improvements**: a ranked list of at most five improvements to what the branch built. Each item quotes the spec line or names the `path:line` that shows the gap.
3. **Adjacent features**: a ranked list of at most five features next to this one: the same behaviour for another resource, the consumer of this change in another repo, the step a user takes next. Each item names the neighbour by `path:line`, route or ticket key.
4. **Other follow-ups**: a ranked list of at most five items that fit none of the sections above: docs drift, missing monitoring, test gaps, data cleanup.
5. **Ticket drafts**: a table with one row per item above: the item, size (`S`, `M` or `L`), value (`high`, `medium` or `low`), and a Jira summary of at most 12 words in the form `[BE] Imperative description` or `[UI] Imperative description`.

The badges on every ranked list are the value: `high`, `medium` or `low`. A section without a supported item says `none` and what was looked at.

**Done when** every item cites evidence, every section has its items or its `none`, and every item has a row in the ticket drafts table.
