# TypeScript and Vue

## Tooling baseline

Run the project's package scripts. Config keys and example thresholds: `research.md`, section "TypeScript / Vue".

| Concern | Rule |
|---|---|
| Zero findings | tsconfig `strict` plus `noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`, `noImplicitOverride`, `noPropertyAccessFromIndexSignature`, `noImplicitReturns`, `noFallthroughCasesInSwitch`; typescript-eslint `strictTypeChecked`; `vue-tsc` with `strictTemplates`; `eslint --max-warnings 0` (Biome: `--error-on-warnings`) |
| Blank lines | `@stylistic/padding-line-between-statements`, `vue/padding-line-between-blocks` |
| Comments | `no-comments/disallowComments` (third-party) |
| Magic numbers | `@typescript-eslint/no-magic-numbers` |
| Duplication | `jscpd` (`typescript`, `vue`) |
| Size and complexity | `max-lines-per-function`, `max-statements`, `complexity`, `max-depth`, `max-params`, `max-lines`, `vue/max-props`, `vue/max-template-depth` |
| Module boundaries | dependency-cruiser or eslint-plugin-boundaries |
| Naming form | `@typescript-eslint/naming-convention`, `unicorn/filename-case`, `vue/prop-name-casing` |
| Dead code | tsc `noUnusedLocals` and `noUnusedParameters`; knip for unused files and exports |
| Formatting and imports | oxfmt with `sortImports`, Biome with `organizeImports`, or Prettier with an import-sorting plugin |

oxlint and Biome have no blank-line or naming-convention rule. A project on oxlint covers those two rows with ESLint beside it.

