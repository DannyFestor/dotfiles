# Code rules: which tools enforce them (Go, PHP/Laravel, TypeScript/Vue)

Researched 2026-11-27. Versions checked: golangci-lint 2.15.0, Mago 1.61.0 (docs), PHP-CS-Fixer 3.95, Pint 1.32, PHPStan 2.x / Larastan 3.15, deptrac 4.7, PHPat 0.12, PHPMD 3.0, oxlint 1.87 / oxfmt 0.72 (through Vite+ 1.1.0), Biome 2.x, eslint-plugin-vue 9/10, jscpd 5.

Coverage: **Full** = a tool fails the build on every violation of the rule as stated. **Partial** = a tool checks a measurable proxy or part of the rule. **None** = no check found.

## Short answer

| # | Rule | Go | PHP / Laravel | TS / Vue |
|---|---|---|---|---|
| 1 | Blank line before `return`; between logical blocks | `nlreturn` (return/branch): Full for return. `wsl_v5`: Partial for blocks | `blank_line_before_statement` (PHP-CS-Fixer/Pint; Pint `laravel` preset has `continue`,`return`): Full for return. Mago fmt `empty-line-before-return`. Blocks: None | `@stylistic/padding-line-between-statements`: Full for return (ESLint only; not in oxlint or Biome). Vue: `vue/padding-line-between-blocks`/`-tags` |
| 2 | Zero comments | None (no Go linter forbids comments). Proxies: `godox`, gocritic `commentedOutCode` | `Pint/phpdoc_type_annotations_only`: near-Full (keeps any comment containing `@`) | Core ESLint/oxlint/Biome: None. Third-party `no-comments/disallowComments`: near-Full |
| 3 | No magic numbers | `mnd`: Full (0, 1 and `_test.go` always ignored) | `phpmnd` (standalone CLI): Full. Mago/PHPMD/slevomat: none | `@typescript-eslint/no-magic-numbers`, oxlint `eslint/no-magic-numbers`, Biome `noMagicNumbers`: Full for `<script>`, none for `<template>` |
| 4 | No duplication | `dupl` (token clones): Partial | `jscpd` (php): Partial. PHPCPD archived | `jscpd` (typescript, vue), `sonarjs/no-identical-functions`: Partial |
| 5 | Short functions, one responsibility | `funlen`, `cyclop`, `gocyclo`, `gocognit`, `nestif`, `maintidx`, revive `function-length`: Partial (size only) | Mago `cyclomatic-complexity`, `kan-defect`, `halstead`, `excessive-nesting`; slevomat `Functions.FunctionLength`, `Complexity.Cognitive`; PHPMD codesize: Partial | `max-lines-per-function`, `max-statements`, `complexity`, `max-depth`, `max-params`, `sonarjs/cognitive-complexity`, Biome `noExcessiveCognitiveComplexity`: Partial |
| 6 | Small classes / one concept | revive `max-public-structs`, `file-length-limit`; `interfacebloat`. Struct size, method count, LCOM: not found. Partial | Mago `too-many-methods`, `too-many-properties`; PHPMD `TooManyMethods`, `ExcessiveClassLength`, `CouplingBetweenObjects`; slevomat `Classes.ClassLength`; PhpMetrics LCOM (report). Partial | `max-lines`, `max-classes-per-file`, `vue/max-props`, `vue/max-lines-per-block`, `vue/max-template-depth`. Method count/cohesion: not found. Partial |
| 7 | Module boundaries via public surface | `internal/` (compiler), `depguard`, `go-arch-lint` (separate binary): Full with go-arch-lint | deptrac, PHPat, Pest arch, Mago `guard`: Full | dependency-cruiser, eslint-plugin-boundaries, `no-restricted-imports`, Biome `noPrivateImports`: Full |
| 8 | Fix every error and warning | `linters.default: all`, `max-issues-per-linter: 0`, `max-same-issues: 0`, staticcheck `["all"]`: Full | PHPStan `level: max` + strict-rules + bleedingEdge; Mago analyzer; `pint --test`: Full | tsconfig `strict` + extra flags, typescript-eslint `strictTypeChecked`, `--max-warnings 0`, vue-tsc: Full |
| 9 | Formatting, import order | gofmt/gofumpt/goimports/gci via `formatters:`: Full | Pint (`ordered_imports`, `no_unused_imports`) or `mago fmt` (`sort-uses`): Full | Prettier / oxfmt (`sortImports`) / Biome + `organizeImports`: Full |
| 10 | Naming conventions | revive `var-naming`, `receiver-naming`, staticcheck ST1003, `errname`, `varnamelen`: Partial (form only) | Mago `class-name`, `function-name`, `method-name`…; PHPMD naming; Pest `toHaveSuffix`: Partial | `@typescript-eslint/naming-convention`, Biome `useNamingConvention`, `unicorn/filename-case`, `vue/*-casing`: Partial (oxlint has no naming-convention) |
| 11 | Go: interface next to consumer, narrow | `ireturn`, `iface` (`unused`), `interfacebloat`: Partial (narrowness). Consumer-side placement: not found | n/a | n/a |
| 12 | Go: modern stdlib idioms | golangci-lint `modernize` (incl. `slicescontains`), `go fix` (Go 1.26), `intrange`, `copyloopvar`: Partial (known patterns only) | n/a | n/a |
| 13 | Dead code / unused exports | `unused` (U1000), `unparam`, `cmd/deadcode`, gopls `unusedfunc`: Full for unused code | PHPStan (private), `shipmonk/dead-code-detector` (public), Rector `deadCode` set, Mago `find-unused-*`: Full for unused code | tsc `noUnused*`, knip, ts-prune, `vue/no-unused-*`, Biome `noUnused*`: Full for unused code |

## Go

### Rule 1: blank lines
- **`nlreturn`** wants a blank line before `return` and branch statements, "except when the return is alone inside a statement group". Setting `block-size` (default 1). It also covers `break`/`continue`/`goto`. https://github.com/ssgreg/nlreturn, https://github.com/golangci/golangci-lint/blob/main/.golangci.reference.yml
- **`wsl_v5`** (since v2.2.0) enforces "cuddling" rules (which statements may sit next to each other). Checks on by default: `assign, branch, decl, defer, expr, for, go, if, inc-dec, label, range, return, select, send, switch, type-switch, append, err, leading-whitespace, trailing-whitespace`. Off by default: `after-block, after-decl, after-defer, after-expr, after-go, assign-exclusive, assign-expr, cuddle-group`. Keys: `default`, `enable`, `disable`, `allow-first-in-block`, `allow-whole-block`, `branch-max-lines: 2`, `case-max-lines`, `cuddle-max-statements: 1`. The old `wsl` (v4) is deprecated in favour of `wsl_v5`. https://github.com/bombsimon/wsl, https://golangci-lint.run/docs/linters/
- **`whitespace`** checks only blank lines at the start/end of blocks (`multi-if`, `multi-func`). https://github.com/ultraware/whitespace
- **gofumpt** *removes* blank lines around function bodies, around a lone statement, and before a simple error check. It requires blank lines between multiline top-level declarations. https://github.com/mvdan/gofumpt

### Rule 2: comments
- No linter in golangci-lint forbids comments (122 linters checked in `builder_linter.go`). https://github.com/golangci/golangci-lint/blob/main/pkg/lint/lintersdb/builder_linter.go
- Closest proxies:
  - `godox` flags only comments starting with `TODO`/`BUG`/`FIXME`.
  - gocritic `commentedOutCode` flags commented-out code (`minLength: 15`). https://go-critic.com/overview.html#commentedoutcode
  - `forbidigo` matches identifiers, not comments. https://github.com/ashanbrown/forbidigo
- Some checks *require* comments: revive `exported` and `package-comments` (both in revive's default rule set), staticcheck ST1000 (non-default), and godoclint `require-doc`. The golangci-lint `comments` exclusion preset suppresses these. https://github.com/revive-lint/revive/blob/master/defaults.toml, https://staticcheck.dev/docs/checks/, https://golangci-lint.run/docs/linters/false-positives/
- Comments that must stay because they are directives:
  - `//go:build` https://pkg.go.dev/cmd/go#hdr-Build_constraints
  - `//go:generate` https://pkg.go.dev/cmd/go#hdr-Generate_Go_files_by_processing_source
  - `//go:embed` https://pkg.go.dev/embed
  - `//nolint:` https://golangci-lint.run/docs/linters/false-positives/
  - Directive comments "are not considered part of a doc comment". https://go.dev/doc/comment#directives

### Rule 3: magic numbers
- **`mnd`** checks default to `[argument, case, condition, operation, return, assign]`. It always ignores `0`, `0.0`, `1`, `1.0`, `_test.go` files, `time.Date` and `strconv` functions. Keys: `ignored-numbers`, `ignored-files`, `ignored-functions`. https://github.com/tommy-muehle/go-mnd, reference config above.
- **`goconst`** handles repeated strings (`min-occurrences: 3`, `numbers: false`). Reference config.

### Rule 4: duplication
- **`dupl`**: `threshold` (default 150 tokens). It compares serialized ASTs and "ignores values of AST nodes". https://github.com/mibk/dupl
- No other Go clone detector is in golangci-lint.

### Rule 5: function size and complexity (reference config defaults)
| Linter | Keys (defaults) |
|---|---|
| `funlen` | `lines: 60`, `statements: 40`, `ignore-comments: true` |
| `gocyclo` | `min-complexity: 30` |
| `cyclop` | `max-complexity: 10`, `package-average: 0.0` |
| `gocognit` | `min-complexity: 30` |
| `nestif` | `min-complexity: 5` |
| `maintidx` | `under: 20` |
| revive `function-length` / `cognitive-complexity` / `cyclomatic` / `max-control-nesting` | 50 statements, 75 lines / 7 / 10 / 5 |

Sources: https://github.com/golangci/golangci-lint/blob/main/.golangci.reference.yml, https://github.com/revive-lint/revive/blob/master/RULES_DESCRIPTIONS.md

### Rule 6: type and file size
- `interfacebloat` `max: 10`.
- revive `max-public-structs` (default 5, per file), `file-length-limit` (`max: 0` = off, `skip-comments`, `skip-blank-lines`), `argument-limit` (8), `function-result-limit` (3).
- Struct field count, method count per type and cohesion (LCOM): not found. Sources: reference config, revive RULES_DESCRIPTIONS.md.

### Rule 7: boundaries
- **`internal/`**: "Code in or below a directory named 'internal' is importable only by code that shares the same import path above the internal directory." https://pkg.go.dev/cmd/go#hdr-Internal_packages
- **`depguard`** rule keys: `list-mode` (`original`/`strict`/`lax`), `files` (`$all`, `$test`, `!` negation), `allow` (`$gostd`, prefixes), `deny` (`pkg`, `desc`). If no rules are defined, only `$gostd` is allowed. Reference config.
- **`go-arch-lint`** (`.go-arch-lint.yml`: `version: 3`, `components.<name>.in`, `deps.<c>.mayDependOn`, `commonComponents`) checks layers. It is not part of golangci-lint. https://github.com/fe3dback/go-arch-lint
- **`importas`** enforces import aliases, not boundaries. **`gomodguard_v2`** works at module level.

### Rule 8: zero findings
- `linters.default: all` (default `standard`).
- `issues.max-issues-per-linter: 0` (default 50) and `issues.max-same-issues: 0` (default 3); 0 means unlimited.
- `govet.enable-all: true`.
- staticcheck `checks` default is `["all","-ST1000","-ST1003","-ST1016","-ST1020","-ST1021","-ST1022"]`. Since v2, stylecheck and gosimple are merged into staticcheck.
- Sources: reference config, https://golangci-lint.run/docs/product/migration-guide/
- Caveat: `default: all` turns on linters that conflict with each other (e.g. godoclint / revive `exported` versus rule 2).

### Rule 9: formatting
- v2 has a top-level `formatters:` section (gci, gofmt, gofumpt, goimports, golines, swaggo). `golangci-lint fmt` rewrites files; `run` reports formatter diffs. https://golangci-lint.run/docs/formatters/, https://golangci-lint.run/docs/configuration/cli/
- **gofumpt**: "`std` imports must be in a separate group at the top". https://github.com/mvdan/gofumpt
- **gci** `sections` (`standard`, `default`, `prefix()`, `blank`, `dot`, `alias`, `localmodule`) orders all groups.

### Rule 10: naming
- revive `var-naming` (allow/deny lists, `skip-initialism-name-checks`, `upper-case-const`) and `receiver-naming` (`max-length`).
- staticcheck ST1003 (initialisms).
- `errname` (`Err…` sentinels, `…Error` types).
- `varnamelen` (`max-distance: 5`, `min-name-length: 3`).
- `predeclared`.
- Sources: reference config, revive RULES_DESCRIPTIONS.md.

### Rule 11: interfaces
- **`ireturn`**: "Accept Interfaces, Return Concrete Types"; `allow` defaults to `[anon, error, empty, stdlib]`, `reject` is the alternative. https://github.com/butuzov/ireturn
- **`iface`** (since v1.62.0): `enable` defaults to `[identical]`; options `unused`, `unusedmethod`, `opaque`, `unexported`. `unused` flags interfaces not used in their own package, which is the nearest proxy for "declared next to the consumer". https://github.com/uudashr/iface
- **`interfacebloat`** `max` keeps interfaces narrow.
- A check that an interface lives in the consumer package: **not found**.

### Rule 12: modern idioms
- **golangci-lint `modernize`** (since v2.6.0) has one setting, `disable`. It runs the modernize `Suite`: `any, atomictypes, embedlit, errorsastype, forvar, importcomment, mapsloop, minmax, newexpr, omitzero, plusbuild, rangeint, reflecttypeassert, reflecttypefor, slicesbackward, slicesclip, slicescontains, slicessort, stditerators, stringscut, stringscutprefix, stringsseq, stringsbuilder, testingcontext, unsafefuncs, waitgroupgo`. `appendclipped`, `bloop`, `fmtappendf` and `slicesdelete` are not in the Suite. https://pkg.go.dev/golang.org/x/tools/go/analysis/passes/modernize, https://github.com/golang/tools/blob/master/go/analysis/passes/modernize/modernize.go
- **`slicescontains`** is the analyzer that rewrites hand-written loops into `slices.Contains`/`slices.ContainsFunc` (same pkg.go.dev page).
- **Go 1.26 `go fix`**: "completely revamped and is now the home of Go's modernizers". https://go.dev/doc/go1.26
- Related linters: `intrange`, `copyloopvar`, `usestdlibvars`, `perfsprint` (reference config).

### Rule 13: dead code
- **`unused`** (U1000) keys: `field-writes-are-uses: true`, `exported-fields-are-used: true`, `parameters-are-used: true`, `local-variables-are-used: true`, `generated-is-used: true`. Reference config.
- **`unparam`** `check-exported: false` (default).
- **revive** `unused-parameter`, `unused-receiver`.
- **gopls `unusedfunc`** reports unused unexported declarations. It is "not as precise as … cmd/deadcode". https://github.com/golang/tools/blob/master/gopls/doc/analyzers.md
- **`deadcode`** does whole-program RTA from `main` (`-test`, `-filter`, `-generated`). https://pkg.go.dev/golang.org/x/tools/cmd/deadcode
- golangci-lint checks look inside each package only; unused *exported* functions need `deadcode`.

### Config (golangci-lint v2 keys; thresholds illustrative)
```yaml
version: "2"
linters:
  default: all
  disable: [wsl, godoclint, godot]
  settings:
    nlreturn: { block-size: 1 }
    wsl_v5: { default: default }
    mnd: { ignored-numbers: [] }
    dupl: { threshold: 100 }
    funlen: { lines: 40, statements: 25 }
    cyclop: { max-complexity: 10 }
    gocognit: { min-complexity: 10 }
    interfacebloat: { max: 5 }
    iface: { enable: [identical, unused, unusedmethod, opaque, unexported] }
    depguard: { rules: { main: { list-mode: strict, allow: [$gostd] } } }
    staticcheck: { checks: ["all", "-ST1000"] }
    unparam: { check-exported: true }
    revive:
      rules:
        - { name: exported, disabled: true }
        - { name: package-comments, disabled: true }
issues: { max-issues-per-linter: 0, max-same-issues: 0 }
formatters:
  enable: [gofumpt, gci]
  settings: { gci: { sections: [standard, default, localmodule] } }
```

## PHP / Laravel

### Rule 1: blank lines
- **PHP-CS-Fixer `blank_line_before_statement`** `{statements: [...]}`. Allowed values include `return`, `throw`, `try`, `if`, `foreach`, `yield`…; the default is `['break','continue','declare','return','throw','try']`. https://cs.symfony.com/doc/rules/whitespace/blank_line_before_statement.html
- **Pint `laravel` preset** sets `blank_line_before_statement: ['statements' => ['continue','return']]`. https://github.com/laravel/pint/blob/main/resources/presets/laravel.php
- **Mago formatter**: `empty-line-before-return` (bool, default `false`) and `empty-line-after-control-structure` (default `false`). Presets: `default`, `psr-12`, `laravel`, `drupal`. https://mago.carthage.software/latest/en/tools/formatter/configuration-reference/
- **slevomat `SlevomatCodingStandard.ControlStructures.JumpStatementsSpacing`** (`linesCountBefore`, `linesCountBeforeFirst`, `jumpStatements`) needs PHP_CodeSniffer. https://github.com/slevomat/coding-standard/blob/master/doc/control-structures.md
- **`no_extra_blank_lines`** only collapses blank lines. https://cs.symfony.com/doc/rules/whitespace/no_extra_blank_lines.html

### Rule 2: comments
- **`Pint/phpdoc_type_annotations_only`** (opt-in): "removes all comments and docblock prose from your code, keeping only lines that contain `@` annotations". Comments prefixed `@note`, `@warning` or `@todo` survive, and `config/` is skipped. https://laravel.com/docs/pint#rules
- In the fixer source, any `//` comment containing `@` is kept whole. So `@var`, generics, `@phpstan-ignore` survive, but so does a comment that happens to contain an email address. https://github.com/laravel/pint/blob/main/app/Fixers/TypeAnnotationsOnlyFixer.php
- **Partial alternatives:**
  - PHP-CS-Fixer `no_empty_comment`, `no_superfluous_phpdoc_tags`, `phpdoc_no_useless_inheritdoc`, `general_phpdoc_annotation_remove`. https://cs.symfony.com/doc/rules/index.html
  - slevomat `Commenting.ForbiddenComments` (docblock descriptions only), `DisallowCommentAfterCode`, `UselessFunctionDocComment`. https://github.com/slevomat/coding-standard/blob/master/doc/commenting.md
  - Mago `no-hash-comment`, `no-empty-comment`, `tagged-todo`, `tagged-fixme`. https://mago.carthage.software/latest/en/tools/linter/rules/
  - Rector `RemoveUselessParamTagRector` / `RemoveUselessReturnTagRector`. https://getrector.com/rule-detail/remove-useless-param-tag-rector
- **Needed exception:** PHPStan `reportIgnoresWithoutComments` requires a reason on `@phpstan-ignore`. https://phpstan.org/user-guide/ignoring-errors

### Rule 3: magic numbers
- **`povils/phpmnd`**: `--extensions` (argument, array, assign, default_parameter, operation, property, return, condition, switch_case, all), `--ignore-numbers`, `--strings`, `--exclude`. A config file and the exit code on findings are not documented. https://github.com/povils/phpmnd
- Mago, PHPMD, slevomat: none. https://mago.carthage.software/latest/en/tools/linter/rules/, https://phpmd.org/rules/cleancode.html

### Rule 4: duplication
- **jscpd** supports `php` (`.php`, `.phtml`; Blade not listed) with a `--threshold` gate. https://github.com/kucherenko/jscpd/blob/master/FORMATS.md
- **PHPCPD** was archived 2023-01-10. https://github.com/sebastianbergmann/phpcpd
- Mago: none found.

### Rules 5 and 6: size, complexity, cohesion
| Tool | Rule (default) |
|---|---|
| Mago | `cyclomatic-complexity` (threshold 15, `method-threshold`), `kan-defect` (1.6), `halstead` (volume/difficulty/effort thresholds), `excessive-nesting` (7, `function-like-threshold`), `excessive-parameter-list` (5), `too-many-methods` (10), `too-many-properties` (10), `too-many-enum-cases` (20). No cognitive-complexity or function-length rule. https://mago.carthage.software/latest/en/tools/linter/rules/ |
| PHPMD codesize/design | `CyclomaticComplexity` 10, `NPathComplexity` 200, `ExcessiveMethodLength` 100, `ExcessiveClassLength` 1000, `ExcessiveParameterList` 10, `TooManyFields` 15, `TooManyMethods` 25, `TooManyPublicMethods` 10, `ExcessiveClassComplexity` 50, `CouplingBetweenObjects` 13. https://phpmd.org/rules/codesize.html, https://phpmd.org/rules/design.html |
| slevomat | `Functions.FunctionLength` (20), `Classes.ClassLength` (250), `Files.FileLength` (250), `Complexity.Cognitive` (6). https://github.com/slevomat/coding-standard/blob/master/doc/functions.md, https://github.com/slevomat/coding-standard/blob/master/doc/complexity.md |
| PHPStan ext | `tomasvotruba/cognitive-complexity` `cognitive_complexity: {class: 40, function: 9}`. https://github.com/TomasVotruba/cognitive-complexity |
| Pest arch | `->toHaveLineCountLessThan(n)` per file. https://pestphp.com/docs/arch-testing |
| PHPat | `HaveOnlyOnePublicMethod`. https://github.com/carlosas/phpat/blob/main/docs/documentation/assertions.md |
| PhpMetrics | LCOM search with `failIfFound: true`. The docs say it "stops execution" but do not document an exit code. https://phpmetrics.github.io/website/configuration/ |

### Rule 7: boundaries
- **deptrac** (`deptrac/deptrac`): `layers` + `collectors` (`classLike`, `directory`, `glob`, `layer`, `composer`…) + `ruleset`; run `vendor/bin/deptrac analyse`. https://deptrac.github.io/deptrac/, https://github.com/deptrac/deptrac/blob/main/docs/collectors.md
- **PHPat** (a PHPStan extension): `PHPat::rule()->classes(Selector::inNamespace(...))->shouldNot()->dependOn()->classes(...)`, plus `canOnly()->dependOn()`. https://github.com/carlosas/phpat/blob/main/docs/getting-started.md
- **Pest arch**: `toOnlyBeUsedIn`, `toOnlyUse`, `not->toBeUsed`, and presets `php()`, `security()`, `laravel()`, `strict()`, `relaxed()`. https://pestphp.com/docs/arch-testing
- **Mago guard**: `[guard.perimeter]` with `layering`, `[[guard.perimeter.rules]]` (`namespace`, `permit`: `@native`, `@self`, `@layer:x`, globs), and `[[guard.structural.rules]]`. https://mago.carthage.software/latest/en/tools/guard/configuration-reference/

### Rule 8: strictest analysis
- **PHPStan levels** go 0–10; `max` is the highest, and level 10 adds implicit `mixed`. https://phpstan.org/user-guide/rule-levels
- **Opt-in parameters:** `checkMissingCallableSignature`, `checkUninitializedProperties`, `checkBenevolentUnionTypes`, `reportPossiblyNonexistentGeneralArrayOffset`, `checkTooWideReturnTypesInProtectedAndPublicMethods`, `checkMissingOverrideMethodAttribute`. `treatPhpDocTypesAsCertain` already defaults to `true`. https://phpstan.org/config-reference
- **Extensions:** `phpstan/phpstan-strict-rules` (https://github.com/phpstan/phpstan-strict-rules) and bleedingEdge (`phar://phpstan.phar/conf/bleedingEdge.neon`).
- **Larastan** parameters: `checkModelProperties`, `checkModelAppends`, `checkConfigTypes`. https://github.com/larastan/larastan/blob/3.x/docs/custom-config-parameters.md
- **Mago analyzer** strictness keys: `find-unused-parameters`, `check-missing-type-hints`, `strict-array-index-existence`, `check-throws`, `check-missing-override`… https://mago.carthage.software/latest/en/tools/analyzer/configuration-reference/
- **Mago linter** `minimum-fail-level` decides which levels fail the run (seen in `mago.toml`).
- **Format gates:** `pint --test` exits non-zero on violations (https://laravel.com/docs/pint), and `mago fmt --check` does the same.

### Rule 9: formatting
- **Pint presets:** `laravel`, `per`, `psr12`, `symfony`, `empty`. https://laravel.com/docs/pint
- **The `laravel` preset** sets `ordered_imports` (alpha; const, class, function) and `no_unused_imports`. https://github.com/laravel/pint/blob/main/resources/presets/laravel.php
- **`global_namespace_import`** is a separate rule. https://cs.symfony.com/doc/rules/import/global_namespace_import.html
- **Mago fmt:** `sort-uses` (default `alpha-ascending`), `separate-use-types`, `expand-use-groups`. The formatter does not remove unused imports; the linter rule `no-redundant-use` reports them.

### Rule 10: naming
- **Mago:** `class-name`, `interface-name`, `trait-name`, `enum-name`, `constant-name`, `function-name`, `file-name`. `method-name`, `property-name` and `variable-name` are off by default. https://mago.carthage.software/latest/en/tools/linter/rules/
- **PHPMD:** `ShortVariable`, `LongVariable`, `ShortMethodName`, `BooleanGetMethodName`, `CamelCase*`. https://phpmd.org/rules/naming.html, https://phpmd.org/rules/controversial.html
- **Pest arch:** `toHaveSuffix` / `toHavePrefix`.

### Rule 13: dead code
- **PHPStan core** detects unused *private* methods, properties and constants (`method.unused`, `property.unused`). https://phpstan.org/blog/detecting-unused-private-properties-methods-constants
- **`shipmonk/dead-code-detector`** covers public members and has Laravel support. Run with `--error-format removeDeadCode` to remove findings; `usageExcluders.tests.enabled` keeps test-only usages from counting. https://github.com/shipmonk-rnd/dead-code-detector
- **`tomasvotruba/unused-public`** was archived 2026-10-11. https://github.com/TomasVotruba/unused-public
- **Rector:** `->withPreparedSets(deadCode: true)` or `->withDeadCodeLevel(N)`. https://getrector.com/documentation/set-lists, https://getrector.com/documentation/levels
- **Mago:**
  - Analyzer: `find-unused-definitions`, `find-unused-parameters`, `analyze-dead-code`.
  - Linter: `no-redundant-use`, `no-dead-store`, `no-unused-closure-capture`.
- **PHPMD unusedcode.** https://phpmd.org/rules/unusedcode.html

### Config (documented keys; thresholds illustrative)
```json
// pint.json
{ "preset": "laravel",
  "rules": {
    "blank_line_before_statement": { "statements": ["break", "continue", "return", "throw", "try", "yield"] },
    "Pint/phpdoc_type_annotations_only": true } }
```
```toml
# mago.toml
[linter]
minimum-fail-level = "warning"
[linter.rules]
cyclomatic-complexity = { threshold = 10, method-threshold = 5 }
excessive-nesting = { threshold = 3 }
too-many-methods = { threshold = 10 }
method-name = { enabled = true, level = "error" }
[guard.perimeter]
layering = ["App\\Domain", "App\\Application", "App\\Http"]
```
```neon
# phpstan.neon
includes:
  - vendor/larastan/larastan/extension.neon
  - vendor/phpstan/phpstan-strict-rules/rules.neon
  - vendor/shipmonk/dead-code-detector/rules.neon
  - phar://phpstan.phar/conf/bleedingEdge.neon
parameters:
  level: max
  checkMissingCallableSignature: true
  checkUninitializedProperties: true
  checkBenevolentUnionTypes: true
  reportIgnoresWithoutComments: true
```
```php
// Pest arch
arch()->preset()->strict();
arch()->expect('App\Models')->toOnlyBeUsedIn('App\Repositories');
```

## TypeScript / Vue

General: in ESLint, core/typescript-eslint/@stylistic rules apply in `.vue` `<script>` through `vue-eslint-parser`. Only `vue/*` rules see `<template>`. https://eslint.vuejs.org/user-guide/
- **oxlint:** its vue plugin covers script rules only (https://oxc.rs/docs/guide/usage/linter/plugins). JS plugins are alpha and do not support Vue parsers (https://oxc.rs/docs/guide/usage/linter/js-plugins).
- **Biome:** Vue support is experimental. https://biomejs.dev/internals/language-support/
- **Vite+:** `vp lint` "lints code with Oxlint"; config goes in the `lint` block of `vite.config.ts`. https://viteplus.dev/guide/lint, https://viteplus.dev/guide

### Rule 1: blank lines
- **`@stylistic/padding-line-between-statements`** `[{ blankLine: 'always', prev: '*', next: 'return' }]`; statement types include `block-like`, `multiline-expression`. https://eslint.style/rules/padding-line-between-statements
- **The core rule** has been deprecated since ESLint v8.53.0. https://eslint.org/docs/latest/rules/padding-line-between-statements
- **`@stylistic/lines-between-class-members`.** https://eslint.style/rules/lines-between-class-members
- **Vue:**
  - `vue/padding-line-between-blocks`. https://eslint.vuejs.org/rules/padding-line-between-blocks.html
  - `vue/padding-line-between-tags`. https://eslint.vuejs.org/rules/padding-line-between-tags.html
  - `vue/padding-lines-in-component-definition`. https://eslint.vuejs.org/rules/padding-lines-in-component-definition.html
- **oxlint:** no padding rule in its 873-rule list. https://oxc.rs/docs/guide/usage/linter/rules.html
- **Biome:** none. https://biomejs.dev/linter/javascript/rules/
- **Prettier** preserves existing blank lines (collapsing runs) but never inserts them. https://prettier.io/docs/rationale
- **oxfmt** uses Prettier's output as its baseline. https://oxc.rs/docs/guide/usage/formatter

### Rule 2: comments
- **Core ESLint has no rule that bans all comments.**
  - `no-warning-comments` covers `terms` only. https://eslint.org/docs/latest/rules/no-warning-comments
  - `no-inline-comments` covers same-line comments only. https://eslint.org/docs/latest/rules/no-inline-comments
  - `no-restricted-syntax` selects AST nodes; comments are not documented as selectable. https://eslint.org/docs/latest/extend/selectors
- **`eslint-plugin-no-comments`** → `no-comments/disallowComments` disallows every comment except those starting `eslint`/`global`; `allow: [...]` replaces those defaults. It is third-party. Not verified: `@ts-expect-error` and `/// <reference>` handling, and Vue `<!-- -->`. https://github.com/wisniewski94/eslint-plugin-no-comments
- **Narrower checks:**
  - `@eslint-community/eslint-comments/no-use` restricts eslint directives. https://eslint-community.github.io/eslint-plugin-eslint-comments/rules/no-use.html
  - `@typescript-eslint/ban-ts-comment`: `ts-expect-error: 'allow-with-description'`. https://typescript-eslint.io/rules/ban-ts-comment/
  - `sonarjs/no-commented-code`. https://github.com/SonarSource/SonarJS/blob/master/packages/analysis/src/jsts/rules/README.md
- **oxlint** has `eslint/no-warning-comments` and `eslint/no-inline-comments`, with no full ban. https://oxc.rs/docs/guide/usage/linter/rules.html
- **`vue/no-html-comments`:** not found. https://eslint.vuejs.org/rules/

### Rule 3: magic numbers
- **`@typescript-eslint/no-magic-numbers`** (`ignoreEnums`, `ignoreNumericLiteralTypes`, `ignoreReadonlyClassProperties`, `ignoreTypeIndexes`, plus core options `ignore`, `ignoreArrayIndexes`, `enforceConst`). https://typescript-eslint.io/rules/no-magic-numbers/, https://eslint.org/docs/latest/rules/no-magic-numbers
- **oxlint** `eslint/no-magic-numbers`. https://oxc.rs/docs/guide/usage/linter/rules.html
- **Biome `noMagicNumbers`** (v2.1+) always allows 0, 1, 2, 10, 24, 60, and has no documented options. https://biomejs.dev/linter/rules/no-magic-numbers/
- **No `vue/` template wrapper** exists for magic numbers.

### Rule 4: duplication
- **jscpd** formats include `typescript`, `tsx`, `vue` (tokenized per SFC block). Defaults: `minTokens` 50, `minLines` 5; it exits 1 when `--threshold` (%) is exceeded. https://github.com/kucherenko/jscpd/blob/master/FORMATS.md, https://github.com/kucherenko/jscpd/blob/master/docs/rust.md
- **`sonarjs/no-identical-functions`** and **`sonarjs/no-duplicate-string`.** https://github.com/SonarSource/SonarJS/blob/master/packages/analysis/src/jsts/rules/README.md
- **oxlint** has no sonarjs plugin.

### Rules 5 and 6: size and complexity
- **Core ESLint and SonarJS:**
  - `max-lines-per-function` (`max` 50). https://eslint.org/docs/latest/rules/max-lines-per-function
  - `max-statements` (10). https://eslint.org/docs/latest/rules/max-statements
  - `complexity` (20, `variant`). https://eslint.org/docs/latest/rules/complexity
  - `max-depth`, `max-params`, `max-nested-callbacks`.
  - `max-lines` (whole file, `.vue` included). https://eslint.org/docs/latest/rules/max-lines
  - `max-classes-per-file`.
  - `sonarjs/cognitive-complexity`. https://github.com/SonarSource/SonarJS/blob/master/packages/analysis/src/jsts/rules/S3776/config.ts
- **Vue:**
  - `vue/max-lines-per-block`. https://eslint.vuejs.org/rules/max-lines-per-block.html
  - `vue/max-props`. https://eslint.vuejs.org/rules/max-props.html
  - `vue/max-template-depth`. https://eslint.vuejs.org/rules/max-template-depth.html
- **Biome:**
  - `noExcessiveCognitiveComplexity` (15, not recommended). https://biomejs.dev/linter/rules/no-excessive-cognitive-complexity/
  - `noExcessiveLinesPerFunction` (50). https://biomejs.dev/linter/rules/no-excessive-lines-per-function/
- **oxlint** has the `eslint/` versions of these rules plus `vue/max-props`. https://oxc.rs/docs/guide/usage/linter/rules.html
- **Class method count and cohesion:** not found.

### Rule 7: boundaries
- **dependency-cruiser:**
  - `forbidden` rules with regex `from.path` / `to.path` / `pathNot`, and `$1` back-references. https://github.com/sverweij/dependency-cruiser/blob/main/doc/rules-reference.md
  - `.vue` support through `@vue/compiler-sfc`. https://github.com/sverweij/dependency-cruiser/blob/main/doc/faq.md
- **eslint-plugin-boundaries** (v7): `settings['boundaries/elements']` + `boundaries/dependencies` `{default: 'disallow', policies: [...]}`. `entry-point`, `no-private` and `external` are deprecated. https://www.jsboundaries.dev/docs/rules/dependencies/, https://github.com/javierbrea/eslint-plugin-boundaries
- **Core `no-restricted-imports`** `patterns` (gitignore-style). https://eslint.org/docs/latest/rules/no-restricted-imports
- **`@typescript-eslint/no-restricted-imports`** is deprecated. https://typescript-eslint.io/rules/no-restricted-imports/
- **Biome:**
  - `noRestrictedImports`. https://biomejs.dev/linter/rules/no-restricted-imports/
  - `noPrivateImports` (JSDoc `@private`/`@package`). https://biomejs.dev/linter/rules/no-private-imports/
- **oxlint:** `eslint/no-restricted-imports`, `import/no-cycle`.

### Rule 8: strictest
- **tsconfig:** `strict` turns on `noImplicitAny`, `strictNullChecks`, `useUnknownInCatchVariables`, and the other strict-family flags. These are not part of `strict` and must be added: `noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`, `noImplicitOverride`, `noPropertyAccessFromIndexSignature`, `noFallthroughCasesInSwitch`, `noImplicitReturns`. https://www.typescriptlang.org/tsconfig/
- **typescript-eslint** `strictTypeChecked` + `stylisticTypeChecked` ("not considered stable under semver"). https://typescript-eslint.io/users/configs/
- **ESLint CLI:** `eslint --max-warnings 0`. https://eslint.org/docs/latest/use/command-line-interface
- **vue-tsc** with `vueCompilerOptions.strictTemplates`. https://github.com/vuejs/language-tools/tree/master/packages/tsc
- **eslint-plugin-vue** `flat/recommended-error`. https://eslint.vuejs.org/user-guide/
- **Biome** `--error-on-warnings`. https://biomejs.dev/reference/cli/
- **oxlint:** Vite+ `typeAware` / `typeCheck`. https://viteplus.dev/guide/lint

### Rule 9: formatting
- **Prettier** does not sort imports. https://prettier.io/docs/rationale
- **`prettier-plugin-organize-imports`** sorts imports (with `vue-tsc` for `.vue`). https://github.com/simonhaenisch/prettier-plugin-organize-imports
- **oxfmt** has import sorting `sortImports` (disabled by default). https://oxc.rs/docs/guide/usage/formatter/sorting
- **Biome** `assist.actions.source.organizeImports`. https://biomejs.dev/assist/actions/organize-imports/
- **`perfectionist/sort-imports`.** https://perfectionist.dev/rules/sort-imports

### Rule 10: naming
- **`@typescript-eslint/naming-convention`** (selectors, formats). https://typescript-eslint.io/rules/naming-convention/
- **Biome `useNamingConvention`.** https://biomejs.dev/linter/rules/use-naming-convention/
- **`unicorn/filename-case`** (also in oxlint). https://github.com/sindresorhus/eslint-plugin-unicorn/blob/main/docs/rules/filename-case.md
- **Vue:** `vue/component-name-in-template-casing`, `vue/multi-word-component-names`, `vue/prop-name-casing`, `vue/custom-event-name-casing`. https://eslint.vuejs.org/rules/
- **oxlint** has no naming-convention rule. https://oxc.rs/docs/guide/usage/linter/rules.html

### Rule 13: dead code
- **tsc:** `noUnusedLocals`, `noUnusedParameters`, `allowUnreachableCode: false`. https://www.typescriptlang.org/tsconfig/
- **ESLint:**
  - `@typescript-eslint/no-unused-vars`. https://typescript-eslint.io/rules/no-unused-vars/
  - `vue/no-unused-components`, `vue/no-unused-refs`, `vue/no-unused-vars`, `vue/no-unused-properties`. https://eslint.vuejs.org/rules/no-unused-properties.html
- **knip** finds unused files, exports and dependencies, with `--production` and `--strict` modes.
  - Its built-in `.vue` compiler is regex-based, so "unused exports inside these files go unreported" unless `compilers.vue` uses `vue/compiler-sfc`. https://knip.dev/features/compilers, https://knip.dev/features/production-mode, https://knip.dev/reference/configuration
- **ts-prune** "has been resurrected"; `-e` exits 1 on findings. https://github.com/nadeesha/ts-prune
- **Biome** `noUnusedImports`, `noUnusedVariables` (the docs advise turning them off for `.vue` without full HTML support). https://biomejs.dev/internals/language-support/

### Config (documented keys; thresholds illustrative)
```js
// eslint.config.js
import stylistic from '@stylistic/eslint-plugin';
import tseslint from 'typescript-eslint';
import vue from 'eslint-plugin-vue';
export default [
  ...tseslint.configs.strictTypeChecked,
  ...vue.configs['flat/recommended-error'],
  { plugins: { '@stylistic': stylistic },
    rules: {
      '@stylistic/padding-line-between-statements': ['error',
        { blankLine: 'always', prev: '*', next: 'return' },
        { blankLine: 'always', prev: 'block-like', next: '*' }],
      'no-magic-numbers': 'off',
      '@typescript-eslint/no-magic-numbers': ['error', { ignore: [0, 1], ignoreEnums: true }],
      'max-lines-per-function': ['error', { max: 30, skipBlankLines: true }],
      complexity: ['error', 8],
      '@typescript-eslint/naming-convention': 'error',
      'vue/padding-line-between-blocks': 'error',
    } },
];
```
```js
// .dependency-cruiser.cjs: only reach another module through its index
module.exports = { forbidden: [{
  name: 'only-via-module-index', severity: 'error',
  from: { path: '^src/modules/([^/]+)/' },
  to: { path: '^src/modules/[^/]+/.+', pathNot: ['^src/modules/$1/', '^src/modules/[^/]+/index\\.ts$'] } }] };
```
```json
// knip.json
{ "entry": ["src/main.ts!"], "project": ["src/**/*.{ts,vue}!"] }
```
```json
// .jscpd.json
{ "path": ["src"], "format": ["typescript", "vue"], "minTokens": 50, "threshold": 0 }
```

## Not enforceable by tools (remains agent judgement)

1. **Blank lines between *logical* blocks.** Tools only place blank lines by statement type or cuddling rules (wsl_v5, `padding-line-between-statements`, `blank_line_before_statement`); none detects where one logical step ends. In oxlint and Biome even the `return` part has no rule. Prettier and oxfmt never insert blank lines.
2. **Zero comments.**
   - Go: no tool.
   - TS/Vue: core ESLint, oxlint and Biome have none; only the third-party `eslint-plugin-no-comments`, whose handling of `@ts-expect-error`, `/// <reference>` and Vue `<!-- -->` is unverified.
   - PHP: `Pint/phpdoc_type_annotations_only` is near-complete, but it keeps any comment containing `@`.
3. **Magic numbers in Vue `<template>`.** No rule found.
4. **Duplication of logic that is not a token-level clone.** dupl and jscpd find copy-paste only.
5. **"One responsibility" per function and "one concept" per class.** Tools check size and complexity proxies only.
   - Go and TS: no method-count or cohesion (LCOM) gate.
   - PHP: PhpMetrics LCOM, with no documented exit code.
6. **What counts as a module's public surface.** Tools enforce declared layer and path rules only; someone has to write them.
7. **Name quality.** Tools check casing, length and affixes, not meaning.
8. **Go: interfaces declared next to the consumer.** No check found; `iface` `unused` is the nearest proxy.
9. **Go: modern idioms beyond the known modernize analyzers.**
10. **"No backward-compat shims / remove the old path".** Dead-code tools catch unused code only, not a fallback or compatibility layer that is still called.
11. **"Self-documenting code" and "use design patterns where they fit".** No check exists.

## Sources

Go:
- https://golangci-lint.run/docs/linters/
- https://golangci-lint.run/docs/linters/configuration/
- https://golangci-lint.run/docs/formatters/
- https://golangci-lint.run/docs/configuration/cli/
- https://golangci-lint.run/docs/linters/false-positives/
- https://golangci-lint.run/docs/product/migration-guide/
- https://github.com/golangci/golangci-lint/blob/main/.golangci.reference.yml
- https://github.com/golangci/golangci-lint/blob/main/pkg/lint/lintersdb/builder_linter.go
- https://github.com/golangci/golangci-lint/releases/tag/v2.15.0
- https://github.com/ssgreg/nlreturn
- https://github.com/bombsimon/wsl
- https://github.com/ultraware/whitespace
- https://github.com/mvdan/gofumpt
- https://github.com/tommy-muehle/go-mnd
- https://github.com/mibk/dupl
- https://github.com/revive-lint/revive/blob/master/RULES_DESCRIPTIONS.md
- https://github.com/revive-lint/revive/blob/master/defaults.toml
- https://staticcheck.dev/docs/checks/
- https://go-critic.com/overview.html#commentedoutcode
- https://github.com/ashanbrown/forbidigo
- https://pkg.go.dev/cmd/go#hdr-Internal_packages
- https://pkg.go.dev/cmd/go#hdr-Build_constraints
- https://pkg.go.dev/embed
- https://go.dev/doc/comment#directives
- https://github.com/fe3dback/go-arch-lint
- https://github.com/butuzov/ireturn
- https://github.com/uudashr/iface
- https://pkg.go.dev/golang.org/x/tools/go/analysis/passes/modernize
- https://github.com/golang/tools/blob/master/go/analysis/passes/modernize/modernize.go
- https://github.com/golang/tools/blob/master/gopls/doc/analyzers.md
- https://go.dev/doc/go1.26
- https://pkg.go.dev/golang.org/x/tools/cmd/deadcode

PHP:
- https://laravel.com/docs/pint
- https://github.com/laravel/pint/blob/main/resources/presets/laravel.php
- https://github.com/laravel/pint/blob/main/app/Fixers/TypeAnnotationsOnlyFixer.php
- https://cs.symfony.com/doc/rules/index.html
- https://cs.symfony.com/doc/rules/whitespace/blank_line_before_statement.html
- https://cs.symfony.com/doc/rules/whitespace/no_extra_blank_lines.html
- https://cs.symfony.com/doc/rules/import/global_namespace_import.html
- https://mago.carthage.software/latest/en/tools/formatter/configuration-reference/
- https://mago.carthage.software/latest/en/tools/linter/rules/
- https://mago.carthage.software/latest/en/tools/analyzer/configuration-reference/
- https://mago.carthage.software/latest/en/tools/guard/configuration-reference/
- https://github.com/slevomat/coding-standard/tree/master/doc
- https://github.com/povils/phpmnd
- https://github.com/sebastianbergmann/phpcpd
- https://phpmd.org/rules/codesize.html
- https://phpmd.org/rules/design.html
- https://phpmd.org/rules/naming.html
- https://phpmd.org/rules/controversial.html
- https://phpmd.org/rules/unusedcode.html
- https://phpmd.org/rules/cleancode.html
- https://github.com/TomasVotruba/cognitive-complexity
- https://github.com/TomasVotruba/unused-public
- https://phpmetrics.github.io/website/configuration/
- https://deptrac.github.io/deptrac/
- https://github.com/deptrac/deptrac/blob/main/docs/collectors.md
- https://github.com/carlosas/phpat/blob/main/docs/getting-started.md
- https://github.com/carlosas/phpat/blob/main/docs/documentation/assertions.md
- https://pestphp.com/docs/arch-testing
- https://phpstan.org/user-guide/rule-levels
- https://phpstan.org/config-reference
- https://phpstan.org/user-guide/ignoring-errors
- https://phpstan.org/blog/detecting-unused-private-properties-methods-constants
- https://github.com/phpstan/phpstan-strict-rules
- https://github.com/larastan/larastan/blob/3.x/docs/custom-config-parameters.md
- https://github.com/shipmonk-rnd/dead-code-detector
- https://getrector.com/documentation/set-lists
- https://getrector.com/documentation/levels
- https://getrector.com/rule-detail/remove-useless-param-tag-rector

TypeScript / Vue:
- https://eslint.style/rules/padding-line-between-statements
- https://eslint.style/rules/lines-between-class-members
- https://eslint.org/docs/latest/rules/padding-line-between-statements
- https://eslint.org/docs/latest/rules/no-warning-comments
- https://eslint.org/docs/latest/rules/no-inline-comments
- https://eslint.org/docs/latest/extend/selectors
- https://eslint.org/docs/latest/rules/no-magic-numbers
- https://eslint.org/docs/latest/rules/max-lines-per-function
- https://eslint.org/docs/latest/rules/max-statements
- https://eslint.org/docs/latest/rules/complexity
- https://eslint.org/docs/latest/rules/max-lines
- https://eslint.org/docs/latest/rules/no-restricted-imports
- https://eslint.org/docs/latest/use/command-line-interface
- https://typescript-eslint.io/rules/no-magic-numbers/
- https://typescript-eslint.io/rules/naming-convention/
- https://typescript-eslint.io/rules/ban-ts-comment/
- https://typescript-eslint.io/rules/no-unused-vars/
- https://typescript-eslint.io/rules/no-restricted-imports/
- https://typescript-eslint.io/users/configs/
- https://eslint.vuejs.org/user-guide/
- https://eslint.vuejs.org/rules/
- https://eslint-community.github.io/eslint-plugin-eslint-comments/rules/no-use.html
- https://github.com/wisniewski94/eslint-plugin-no-comments
- https://github.com/SonarSource/SonarJS/blob/master/packages/analysis/src/jsts/rules/README.md
- https://biomejs.dev/linter/javascript/rules/
- https://biomejs.dev/linter/rules/no-magic-numbers/
- https://biomejs.dev/linter/rules/no-excessive-cognitive-complexity/
- https://biomejs.dev/linter/rules/no-excessive-lines-per-function/
- https://biomejs.dev/linter/rules/no-restricted-imports/
- https://biomejs.dev/linter/rules/no-private-imports/
- https://biomejs.dev/linter/rules/use-naming-convention/
- https://biomejs.dev/assist/actions/organize-imports/
- https://biomejs.dev/internals/language-support/
- https://biomejs.dev/reference/cli/
- https://oxc.rs/docs/guide/usage/linter/rules.html
- https://oxc.rs/docs/guide/usage/linter/plugins
- https://oxc.rs/docs/guide/usage/linter/js-plugins
- https://oxc.rs/docs/guide/usage/formatter
- https://oxc.rs/docs/guide/usage/formatter/sorting
- https://viteplus.dev/guide
- https://viteplus.dev/guide/lint
- https://prettier.io/docs/rationale
- https://github.com/simonhaenisch/prettier-plugin-organize-imports
- https://perfectionist.dev/rules/sort-imports
- https://github.com/sindresorhus/eslint-plugin-unicorn/blob/main/docs/rules/filename-case.md
- https://github.com/sverweij/dependency-cruiser/blob/main/doc/rules-reference.md
- https://github.com/sverweij/dependency-cruiser/blob/main/doc/faq.md
- https://github.com/javierbrea/eslint-plugin-boundaries
- https://www.jsboundaries.dev/docs/rules/dependencies/
- https://github.com/kucherenko/jscpd/blob/master/FORMATS.md
- https://github.com/kucherenko/jscpd/blob/master/docs/rust.md
- https://knip.dev/features/compilers
- https://knip.dev/features/production-mode
- https://knip.dev/reference/configuration
- https://github.com/nadeesha/ts-prune
- https://www.typescriptlang.org/tsconfig/
- https://github.com/vuejs/language-tools/tree/master/packages/tsc

