---
name: coding-style
description: "Danny's code rules in detail and each language's tooling baseline (Go, PHP/Laravel, TypeScript/Vue). Use when writing, reviewing or planning code, or when setting up or auditing a project's formatters, linters and analysers."
---

# Coding style

The global instructions list the rules; this skill holds their detail. Tools come first: whatever a formatter, linter or analyser can check belongs in the project's config, and prose covers only the judgement left over.

## Tools first

- Run the project's own gates (Makefile, composer or package scripts, lefthook) and fix every finding, warnings included. A finding is fixed in the code; a baseline entry, ignore line or lowered threshold needs Danny's yes.
- Each language file has a **Tooling baseline**: the rules a project should have switched on. A baseline rule the project lacks is a gap: report it to Danny as a follow-up for that project, and keep to the project's current config in the change at hand.
- `research.md` holds the evidence behind each baseline: which tool checks which rule, how fully, with config keys and sources. Read it when you set up or audit a project's config.

## Judgement

- **Single responsibility**: a class has one reason to change, a function does one thing. A function whose name needs "and" is two functions.
- **Cohesion**: a class holds one concept. When its methods split into groups that use separate fields, each group is a class of its own.
- **Modules**: domain logic lives outside controllers, views and components. One module reaches another only through the surface that module chose to expose; name that surface before you add the call.
- **Open/closed**: new behaviour arrives as a new class behind an existing seam, not as a branch on a type or a flag.
- **Substitution**: a subtype keeps its parent's contract.
- **Interface segregation**: an interface holds only what its callers use.
- **Dependency inversion**: a class receives its collaborators through its constructor.
- **Proportion**: each SOLID rule and design pattern applies where a second implementation or a test seam needs it. Build for today's requirements; a seam with one implementation and no test using it is removed.
- **One source**: logic that exists twice, even reworded, becomes one function that both callers use. Clone detectors find copies; finding reworded logic is your job.
- **Names**: a name says what the thing is or does in the domain's words, without the type, the pattern or "Manager"/"Helper"/"Util". When a block needs explaining, extract it into a function whose name is the explanation.
- **Rationale** lives in the commit message, PR body, spec or ADR, where it stays tied to the change that made it.
- **Clean replacement**: a change deletes the path it replaces: no fallback, shim, deprecated alias or migration kept for the old shape.
- **Strict reading**: a smell counts as a break of the rule it points at. A review reports it as a finding, not as a nit.

## Languages

- Go: `go.md`
- PHP and Laravel: `php.md`
- TypeScript and Vue: `typescript.md`
