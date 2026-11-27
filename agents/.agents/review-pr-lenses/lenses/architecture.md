# Architecture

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

Each finding cites its rule: the document path and line, or "baseline".
