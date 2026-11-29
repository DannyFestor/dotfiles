# Comments

List every comment the diff adds: the `+` lines of `git diff <base>...HEAD` that contain a comment, in files that are not generated. Lines the diff modifies count as added.

**Generated files** are out of scope: a `Code generated … DO NOT EDIT.` header, `linguist-generated` in `.gitattributes`, `*.pb.go`, `*.g.dart`, `*.freezed.dart`, lockfiles, `vendor/`, `node_modules/`, build output, Atlas migration headers (`-- Create "…" table`, `-- Modify "…" table` and the like) and `atlas.sum`.

**Directives** stay and are never reported: `//go:*`, `// +build`, `nolint`, `eslint-disable*`, `@ts-expect-error`, `@ts-ignore`, `phpcs:*`, `@phpstan-*`, `@psalm-*`, `// ignore:`, `// ignore_for_file:`, PHPDoc type tags (`@var`, `@param`, `@return`, `@template`, `@property`, `@method`, `@throws`, `@extends`, `@implements`), and license headers. Comment syntax inside a string literal is not a comment. A comment that the repo's linter config or a documented rule *requires* (not merely allows) stays too.

Each run of consecutive comment lines is one finding: severity `minor`, anchor `rule` citing this file, fix "delete". No word limit applies to this lens.
