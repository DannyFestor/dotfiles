# Go

## Tooling baseline

golangci-lint v2, run with the project's lint target or `golangci-lint run ./...`, and formatted with `golangci-lint fmt`. Config keys and example thresholds: `research.md`, section "Go".

| Concern | Rule |
|---|---|
| Zero findings | `linters.default: all`; `issues.max-issues-per-linter: 0`, `max-same-issues: 0`; staticcheck `checks: ["all"]` |
| Blank lines | `nlreturn`, `wsl_v5` (the old `wsl` disabled) |
| Magic numbers | `mnd` |
| Duplication | `dupl` |
| Function size and complexity | `funlen`, `cyclop`, `gocognit`, `nestif` |
| Type and file size | `interfacebloat`, revive `max-public-structs` and `file-length-limit` |
| Interfaces | `iface` (`unused`, `unusedmethod`, `opaque`), `ireturn` |
| Module boundaries | `internal/` packages, `depguard` per layer; `go-arch-lint` for a declared architecture |
| Naming form | revive `var-naming` and `receiver-naming`, staticcheck `ST1003`, `errname` |
| Modern idioms | `modernize`, `intrange`, `copyloopvar`, `usestdlibvars` |
| Dead code | `unused`, `unparam` (`check-exported: true`); `deadcode` for unused exported functions |
| Formatting and imports | formatters `gofumpt` and `gci` (`standard, default, localmodule`) |
| Linters that demand doc blocks | `godot`, `godoclint`, revive `exported` and `package-comments` disabled |

## Judgement

- **Interfaces** are declared in the package that consumes them, hold only the methods that consumer calls, and carry a `//go:generate mockgen` line for their test double.
- **Standard library first**: reach for `slices`, `maps`, `cmp`, `strings` and `errors` (`slices.ContainsFunc`, `slices.SortFunc`, `maps.Keys`, `errors.Is`/`As`) before writing a loop; `modernize` only catches the patterns it knows.
- **Layout** belongs to the formatter: write the code, run `golangci-lint fmt`, keep its output.
