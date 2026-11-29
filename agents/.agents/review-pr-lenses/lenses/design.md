# Design

Three questions about the code the diff adds: should it exist, does it sit in the right place, and does it resolve its forces with the right pattern.

## Necessity

Ask of every new package, type, helper and algorithm: should this code exist at all?

1. **Already solved.** Search, in order: this codebase, the language's standard library, the dependencies already in the manifest, a well-known library for the job. Hand-rolled parsers, lexers, predicate or query languages, number, date and URL parsing, retry and backoff, validation, encoding, crypto and CLI flag handling are the usual reinventions.
2. **Proportion.** Weigh the solution's size against its callers and the problem: a generic engine with one caller, a package nothing imports, configuration no caller sets.

The fix names the existing code, function or library to use and how to call it. When nothing existing fits, the fix describes the smallest version that serves the current callers.

## Architecture

First learn the intended architecture from the repo's documents: `ARCHITECTURE.md`, `docs/**/architecture*`, ADRs, `AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`. Where they describe layers, placement or dependencies, they are the rule. Where they are silent, apply the **baseline**:

- Handlers carry transport only: decode input, call a use case, encode output.
- Use cases carry product decisions.
- Repositories and infrastructure carry persistence and external services.
- Dependencies point inward: a use case depends on interfaces it defines itself, and the concrete repository or client is injected.

Check every added file and import against the rule:

1. **Placement**: the code sits in the layer and folder its responsibility belongs to.
2. **Dependency direction**: imports follow the rule.
3. **Layer leaks**: transport types inside use cases, persistence models in responses.
4. **Test code in production**: fakes, canned clients and request switches that select test behaviour belong in test files or a test-only package, wired through dependency injection.

Each architecture finding cites its rule: the document path and line, or "baseline".

## Patterns

A pattern earns its place only where its **force** is present in the code. Hunt for forces, then name the pattern that resolves each:

| Force in the diff | Pattern |
|---|---|
| A constructor with many optional or flag parameters, or one struct literal repeated with small variations | Builder; functional options in Go |
| The same switch on a type or kind decides *what to create*, at two or more sites | Factory |
| The same switch on a type or kind decides *how to behave*, at two or more sites | Strategy or polymorphism |
| A status field plus booleans, with transitions checked at many sites | State machine: a typed state and one transition table |
| The same before/after wrapping (logging, retry, auth, timing) around several calls | Decorator or middleware |
| An if/else chain dispatching on request type | Command, or chain of responsibility |
| One algorithm skeleton written twice with different steps | Template method, or strategy with step functions |

A force counts when it appears at least twice in the diff, or when the diff adds another instance of a force the codebase already has.

The fix uses the language's idiom (functional options in Go, composables in Vue, the service container or pipelines in Laravel) and the pattern the codebase already uses for the same force. Each pattern finding names the force and every site that shows it.
