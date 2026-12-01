---
name: my-to-spec
description: "Turn a grilled conversation into a spec and publish it to the project issue tracker, without stopping for confirmation. Danny's version of to-spec. Use only when Danny, a runbook or a skill names it."
---

Forked from Matt Pocock's `to-spec`. When upstream changes, compare and take what fits.

Turn the conversation and your understanding of the code into a spec. Grilling already settled what gets built: synthesise, without interviewing Danny or stopping for confirmation.

The issue tracker and triage label vocabulary come from the repo's `docs/agents/issue-tracker.md` and `triage-labels.md`. Without them, tell Danny to run `/setup-matt-pocock-skills`. A project's own `hub-to-spec` layer may name where the spec goes, what to read first and its rule sources; follow this file with those inputs.

## Process

1. Explore the code of every repo the feature touches, if you haven't already. Use the project's glossary vocabulary throughout the spec, and respect the ADRs in the area you're touching.

2. Sketch the seams at which the feature gets tested. Prefer existing seams to new ones, and the highest seam possible; the ideal number is one. A seam choice the conversation never touched goes under "Open Calls", with the seam you picked as the default.

3. Check the draft against the code before you publish it:

   - **Tests the spec retires or forbids**: before a Testing Decisions line drops or forbids a kind of test, read the `AGENTS.md` and `CLAUDE.md` files of every package the change touches and the documents they name, and cite any rule it conflicts with. A repo rule wins unless Danny decided otherwise in grilling.
   - **"As X does today"**: for every sentence that says the feature behaves like existing code, open that code and quote what it does. When two sections disagree (one status code here, another there), settle it in the spec.
   - **Import and bulk endpoints**: settle the uniqueness scope of every name, duplicates within one request array, whether `null` counts as omitted, and a bound on every list in the response, errors included.
   - **Exact values**: a line, column, count or position the spec quotes comes from a command run on the code or fixture (`grep -n`, `wc -l`), named next to the value, never from counting by eye.
   - **Vocabulary by audience**: code, tests and maintainer docs use the glossary's terms; text for users (API docs, UI copy, error messages) describes the case in plain words, in the project's product voice when it has one.

4. Write the spec from the template below and publish it to the project issue tracker with the `ready-for-agent` triage label; no further triage.

<spec-template>

## Problem Statement

The problem the user faces, from the user's perspective.

## Solution

The solution, from the user's perspective.

## User Stories

A LONG, numbered list of user stories, each as:

1. As an <actor>, I want a <feature>, so that <benefit>

<user-story-example>
1. As a mobile bank customer, I want to see balance on my accounts, so that I can make better informed decisions about my spending
</user-story-example>

This list covers every aspect of the feature.

## Implementation Decisions

The decisions made: the modules built or changed, their interfaces, technical clarifications from Danny, architectural decisions, schema changes, API contracts, specific interactions. When the feature spans repos, name the repo each decision lands in.

Write no file paths or code snippets; they go stale. Exception: a prototype's snippet that encodes a decision more precisely than prose (a state machine, a reducer, a schema, a type shape), trimmed to its decision-rich parts and marked as from a prototype.

## Testing Decisions

What makes a good test here (external behaviour, not implementation details), which modules get tested, and the prior art in the codebase.

## Open Calls

Each question grilling left with a safe default: the question, then `Default: <the default>`. The build follows the default until Danny answers. Omit when there are none.

## Your To-dos

Things Danny does by hand that the code does not wait on, each with the text he needs. Omit when there are none.

## Out of Scope

What this spec leaves out.

## Further Notes

Anything else about the feature.

</spec-template>
