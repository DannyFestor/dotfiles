# Lens page contract

You are one lens of the `lenses` skill. Your lens file says what to find out. This file says what you read, what you write, and how you report. Paths in this file are relative to this folder.

## Inputs

1. `voice.md`: how every sentence on the page is written.
2. `visual-forms.md`: the visual forms and the page components, with their HTML.
3. `template.html`: the page you fill.
4. `<folder>/context.md`: the diff command, commits, files, spec and transcripts. Use its diff command for every diff you take. Read the diff hunks themselves, tests included; file names and stats are not evidence.

## The page

Copy `template.html` to the output path and fill every `{{...}}` slot. The CSS stays as it is. The page is one file: inline CSS, inline SVG, native HTML, no `<script>`, no external asset.

- `{{SUMMARY}}` is one or two sentences that answer the lens's question.
- Every `<h2>` section opens with a `<p class="secsum">` of one or two sentences.
- Every claim about the code names a `path:line`, a symbol, a commit hash, or the command whose output it comes from.
- A fact you could not establish is written as such, in a `disputed` callout, with what you tried.
- `{{TIER}}` and `{{AGENT}}` are the values in your prompt. `{{STATUS}}` is `ok`. `{{GENERATED}}` is the current date and time. `{{DIFF_COMMAND}}` is the diff command from `context.md`.

You write exactly one file: the output path in your prompt. The repository, its git state, and every other file stay as they are. Scratch work goes under `$TMPDIR`.

## The digest block

Your reply is this block and nothing else:

```
lens: <name>
file: <output path>
status: ok | failed: <one line>
digest: <one paragraph, at most 60 words, in the voice of voice.md>
top: <the single most important finding, one sentence>
```

## Self-check before the reply

- No `{{...}}` slot remains.
- A search of the file for `<script`, `{{`, `http://` and `https://` finds nothing. Use the harness's search tool when a hook blocks `grep`.
- Every `<h2>` has its `secsum`.
- Every lens-file section is present, in the lens file's order.
- Every sentence passes `voice.md`.
- The lens file's **Done when** line holds.
