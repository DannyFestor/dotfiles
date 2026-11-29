# Lens: horizons

What this branch makes possible next for the people who use the product: new features it opens up, and improvements to it that users would notice. Each item is a proposal with its evidence, for Danny to accept or drop. Only list ideas you would argue for; an empty section beats a weak item.

## Gather

- The ticket, the spec and every linked doc in `context.md`; the parent ticket and its sibling tickets when the spec names them; the spec's out-of-scope list, deferred decisions and further notes.
- What the diff now lets a user or an API client do, and what they still cannot do around it: the next step in their task, the same action on another resource, the bulk or undo version of a single action.
- Neighbouring features that do the same job differently, and the consumer of this change in another repo.

## Sections, in this order

1. **New features**: a ranked list of features this branch opens up. Each item says what the user can do, who benefits and why, and the evidence that points to it: a spec or ticket line, a sibling ticket, a route or `path:line` the feature would build on.
2. **Improvements users would feel**: a ranked list of improvements to what the branch built that change the experience: UX, API ergonomics, limits, speed. Each item names the current behaviour by `path:line` or route, and what the user gains.
3. **Ticket drafts**: a table with one row per item above: the item, size (`S`, `M` or `L`), value (`high`, `medium` or `low`), and a ticket title of at most 12 words with an imperative description, in the format the project's layer names.

Out of scope for this lens: tests, refactors, docs, cleanups, monitoring and other maintenance. Other lenses and the reviews cover them.

The badges on every ranked list are the value: `high`, `medium` or `low`. A section without an item worth proposing says `none` and what was looked at.

**Done when** every item names who benefits and cites evidence, every section has its items or its `none`, and every item has a row in the ticket drafts table.
