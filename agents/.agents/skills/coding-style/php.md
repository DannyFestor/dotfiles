# PHP and Laravel

## Tooling baseline

One tool per concern: Pint formats, Mago lints, PHPStan analyses, Rector refactors. Run the project's composer scripts. Config keys and example thresholds: `research.md`, section "PHP / Laravel".

| Concern | Rule |
|---|---|
| Zero findings | PHPStan `level: max` with Larastan, `phpstan-strict-rules` and `bleedingEdge.neon`, no baseline file; Mago `minimum-fail-level = "warning"`; `pint --test` |
| Blank lines | Pint `blank_line_before_statement` (`break`, `continue`, `return`, `throw`, `try`, `yield`) |
| Doc blocks | Pint `Pint/phpdoc_type_annotations_only` |
| Magic numbers | `phpmnd` |
| Duplication | `jscpd` (`format: php`) |
| Size and complexity | Mago `cyclomatic-complexity`, `kan-defect`, `excessive-nesting`, `too-many-methods`, `too-many-properties` |
| Module boundaries | deptrac, PHPat or Mago `guard`; Pest `arch()` for class-level fences |
| Naming form | Mago naming rules (`class-name`, `method-name`, `function-name`…) at `error` level |
| Dead code | `shipmonk/dead-code-detector` in PHPStan; Mago `find-unused-*`; Rector `deadCode` set |
| Formatting and imports | Pint `laravel` preset with `ordered_imports`, `no_unused_imports` |

