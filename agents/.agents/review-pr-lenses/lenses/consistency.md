# Consistency

Hunt for code that does a job differently from how this codebase already does it. A **convention** is what the repo's documents prescribe, or what most sibling files do; a shape a few files share against a documented rule is a violation, never a convention.

1. **Project tooling.** Find the tools the project uses for each job, from its manifests (`go.mod`, `composer.json`, `package.json`, `pubspec.yaml`), generate directives and config: mock generation, logging, error wrapping, config loading, HTTP clients, validation, dependency wiring. Report code that does such a job by hand.
2. **Mocks.** When the project has a mock generator (`go.uber.org/mock`/`mockgen`, mockery, Mockery, PHPUnit `createMock`, `vi.mock`/`jest.mock`, mockito, mocktail), every hand-written fake, stub or canned client implementing an interface is a finding, whether or not a generated mock exists yet. Fix: the generate directive to add, and the generated mock to use.
3. **Siblings.** Naming, file placement, error and result shapes, and test layout follow the sibling files in the same package or feature.

Each finding cites the file that shows the convention.
