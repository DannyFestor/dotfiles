---
name: pr-body
description: "Use when writing a PR body."
---

When the project's notes name a PR body shape, that shape wins over this one. Otherwise use this template for writing the PR body. When the repo has its own PR template (`.github/pull_request_template.md`), keep this shape and add that template's checklists after Checks, each under its own heading, ticked or explained as the template asks:

```markdown
## Summary

<one sentence describing the overall change>

- <additional note if needed>

## Flow

<diagram, diff-sketch, or tree>

## Solution

<the approach taken>

## Evidence

- **Before:** <failing test run/output>
  **After:** <passing test run/output>

## Checks

- [x] <check that ran and passed> (`<command>`)
- [ ] <check that was skipped or failed> (`<command>`): <why>

## Merge Danger

**Door:** <one-way or two-way>

<optional: description>

**Blast Radius:** <one-word description>

<optional: potential ramifications of merge>
```

## Sections

Skip all preambles and keep prose brief. Use the user's domain language from `GLOSSARY.md`. Describe intent and approach; the diff already carries the file-by-file detail.

### Summary

One sentence a reviewer can read without opening the diff. Add bullets only for notes the sentence can't carry.

### Flow

Pick the smallest view that makes the key point clear.

- Show logic or an algorithm as pseudocode:

```text
on(save)
  if content is unchanged
    return cached result
  write new content
  return fresh result
```

- Show runtime control flow as a call tree:

```text
handleCreateOrder
  validateOrder
  reserveStock
    lockInventoryRow
  publishOrderCreated
```

- Show UI structure as a component tree, including state and module boundaries that matter:

```text
<SessionPage> (apps/example/src/routes/session.tsx)
  useSessionEvents()
  <SessionToolbar>
    <RunSkillButton> (packages/ui)
```

- Show file responsibility or a broad refactor as a shallow file tree:

```text
src/
├── commands/       # parses user actions
├── sessions/       # owns session state
└── transport/      # sends API requests
```

- Show component interaction, control flow, or data flow with Mermaid:

```mermaid
sequenceDiagram
    participant API
    participant Worker
    participant DB
    API->>DB: insert order (pending)
    API->>Worker: enqueue fulfilment
    Worker->>DB: mark order fulfilled
```

- Use `diff` when the point is what changes and the surrounding shape already exists. Match the diff shape to the topic.

For a component change:

```diff
 <SessionPage>
   useSessionEvents()
   <SessionToolbar>
+    <RunSkillButton />
   <SessionTimeline>
+    <SkillResultCard />
```

For a file-layout change:

```diff
 src/
 ├── commands/
 ├── sessions/
-└── transport.ts
+└── transport/
+    ├── client.ts
+    └── stream.ts
```

For a call-tree or call-stack change:

```diff
 handleCreateOrder
   validateOrder
+  checkIdempotencyKey
   reserveStock
     lockInventoryRow
-  publishOrderCreated
+  enqueueOutboxEvent
```

For a state or control-flow change:

```diff
 on(save)
-  write content
+  if content is unchanged
+    return cached result
+  write new content
+  invalidate cache
```

- Show the whole block when most of it is new, when omitted context would hide ownership or order, or when the user needs a copyable target shape:

```ts
function expandSkill(command: string): string {
  const skillName = command.slice(1);
  return `use the ${skillName} skill`;
}
```

Place each visual next to the short text it supports. Keep only the calls, files, props, states, and boundaries needed to show the change.

You may use one of these, you may use several, it is unlikely you will use all of them. Use your judgement and don't overwhelm the reader.

### Solution

Explain the approach taken and the choices it rests on. Include code snippets only when they clarify the core approach.

### Evidence

Concrete evidence that the change works. Show a before and after.

Screenshots are S-tier - when the environment is set up for it and the change is visual.

Execution-based evidence is A-tier. Test results, console output. Show the exact test that now fails and passes, using pseudocode.

### Checks

The code quality tools run on the final commit before opening the PR: formatter, linter, typechecker, test suite, and any other check the repo defines. Find them in the repo's own check scripts, pre-commit hooks, and CI workflow. List every one of them: tick what ran and passed, leave unticked what was skipped or failed and say why.

### Merge Danger

Describe whether it's a one-way or two-way door. You can walk back through two-way doors, but not one-way doors. A PR that is cheap to roll back is lower risk. Changes that involve destructive actions or hard-to-reverse decisions are one-way doors.

The blast radius is the potential impact or scope of the changes introduced by this PR. Consider all possibilities. Examples are schema migrations, breaking API contracts for consumers, queue or event format changes, performance under load, layout shift, mobile responsiveness, etc.
