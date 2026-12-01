---
name: my-to-tickets
description: Break a spec or grilled conversation into tracer-bullet tickets an agent can build, each declaring its blocking edges and a check per acceptance box, published to the configured tracker without stopping for approval. Danny's version of to-tickets. Use only when Danny, a runbook or a skill names it.
---

# To Tickets

Forked from Matt Pocock's `to-tickets`. When upstream changes, compare and take what fits.

Break a plan, spec, or conversation into a set of **tickets**: tracer-bullet vertical slices, each declaring the tickets that **block** it. Grilling already settled what gets built: break it down and publish, without stopping for approval.

The issue tracker and triage label vocabulary come from the repo's `docs/agents/issue-tracker.md` and `triage-labels.md`. Without them, tell Danny to run `/setup-matt-pocock-skills`. A project's own `hub-to-tickets` layer may name where the tickets go, their template, how acceptance checks are written and where to-dos and open calls go; follow this file with those inputs.

## Process

### 1. Gather context

Work from whatever is already in the conversation context. If Danny passes a reference (a spec path, an issue number or URL) as an argument, fetch it and read its full body and comments.

### 2. Explore the codebase

If you have not already explored the codebase, do so to understand the current state of the code. Ticket titles and descriptions use the project's glossary vocabulary, and respect the ADRs in the area you're touching.

Look for opportunities to prefactor the code to make the implementation easier. "Make the change easy, then make the easy change."

### 3. Draft vertical slices

Break the work into **tracer bullet** tickets.

<vertical-slice-rules>

- Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests): vertical, NOT a horizontal slice of one layer
- A completed slice is demoable or verifiable on its own
- Each slice is sized to fit in a single fresh context window
- Any prefactoring should be done first

</vertical-slice-rules>

Give each ticket its **blocking edges**: the other tickets that must complete before it can start. A ticket with no blockers can start immediately.

**Every ticket is work an agent can build.** Work that needs a person never becomes a ticket, and no ticket is blocked by it:

- A to-do for Danny that the code does not wait on (asking someone, posting a comment): the spec's "Your To-dos", with the text he needs.
- A question with a safe default: the spec's "Open Calls", with the default.
- A question whose answer decides which tickets exist or what they build: stop and take it back to grilling.

**Wide refactors are the exception to vertical slicing.** A **wide refactor** is one mechanical change (rename a column, retype a shared symbol) whose **blast radius** fans across the whole codebase, so a single edit breaks thousands of call sites at once and no vertical slice can land green. Don't force it into a tracer bullet; sequence it as **expand–contract**. First expand: add the new form beside the old so nothing breaks. Then migrate the call sites over in batches sized by blast radius (per package, per directory), each batch its own ticket blocked by the expand, keeping CI green batch to batch because the old form still exists. Finally contract: delete the old form once no caller remains, in a ticket blocked by every migrate batch. When even the batches can't stay green alone, keep the sequence but let them share an integration branch that all block a final integrate-and-verify ticket; green is promised only there.

### 4. Check the breakdown yourself

Before publishing, check the draft and fix what fails:

- Each ticket fits one fresh context window, and none is so thin that it only makes sense merged with its neighbour.
- Each blocking edge is real: the ticket cannot start or cannot pass its checks without that blocker.
- Each ticket delivers behaviour that can be checked on its own.
- Every acceptance box names its check: a command whose output shows it, or `re-read <file> and confirm <fact>` for what no command prints. A box that says existing behaviour stays the same names the tests that cover that behaviour. A builder can then tick every box from its own run.

### 5. Publish the tickets to the configured tracker

Publish the tickets. **How** depends on the tracker the repo's issue-tracker doc names; the tickets are the same either way, only the shape of the blocking edges changes:

- **Local files** → write one file per ticket under `.scratch/<feature-slug>/issues/<NN>-<slug>.md`, numbered from `01` in dependency order (blockers first). Each file's "Blocked by" lists the numbers it depends on. Use the per-ticket file template below: one ticket per file, never a single combined file.
- **A real issue tracker (GitHub, Linear, …)** → publish one issue per ticket in dependency order (blockers first) so each ticket's blocking edges can reference real identifiers. Use the platform's native blocking relationship where it has one; otherwise set each ticket's "Blocked by" to the blocking issues. If the source was an existing issue, make each ticket its sub-issue (tracker doc's operation). Apply the `ready-for-agent` triage label unless instructed otherwise; the tickets are agent-grabbable by construction.

Write one line per paragraph and one line per checkbox, with no hard wraps, so later agents can tick boxes and edit text by matching whole lines.

Work the **frontier**: any ticket whose blockers are all done. For a purely linear chain that means top to bottom.

Do NOT close or modify any parent issue.

<local-ticket-template>

# <NN>: <Ticket title>

Status: ready-for-agent

Blocked by: the numbers of the tickets that gate this one, or "None (can start immediately)".

**What to build:** the end-to-end behaviour this ticket makes work, from the user's perspective, not a layer-by-layer implementation list.

## Acceptance criteria

- [ ] Acceptance criterion 1, with its check
- [ ] Acceptance criterion 2, with its check

</local-ticket-template>

<issue-template>

## Parent (optional)

The parent issue's title followed by its reference on the tracker.

## What to build

The end-to-end behaviour this ticket makes work, from the user's perspective, not layer-by-layer implementation.

## Acceptance criteria

- [ ] Criterion 1, with its check
- [ ] Criterion 2, with its check

## Blocked by

- A reference to each blocking ticket, or "None (can start immediately)". Omit this section when blockers were set as native edges.

</issue-template>

In either form, avoid specific file paths or code snippets: they go stale fast. Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.
