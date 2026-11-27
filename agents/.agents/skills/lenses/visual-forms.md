# Visual forms

Pick the smallest view that makes the point. Place each visual next to the short text it supports. Keep only the calls, files, states and boundaries the reader needs for the current section. One or two forms per section; a section that needs five visuals is two sections.

Every form below is CSS, native HTML or inline SVG. The classes are in `template.html`. Code and text shapes sit in `<pre>`; diagrams are HTML or SVG, never ASCII art. The examples are the exact markup; swap the content.

## Text shapes (in `<pre>`)

**Pseudocode**, for logic or an algorithm:

```
resolveSegment(segment, scope)
  if segment parses as a UUID
    found = scope.byUUID(id)
    if found                    return found
  return scope.bySlug(segment)
```

**Call tree**, for runtime control flow, with the file beside the root:

```
Project.GetTableByLogicalPath            (handler/pdp/pdp_project.go)
  Resolver.Resolve
    resolveSegment(path.ProjectSegment)
    resolveSegment(path.TableSegment)
```

**File tree**, for responsibilities or a broad refactor, one comment per file:

```
internal/usecase/pdp/logical_path/
├── resolver.go        # Resolver.Resolve, the two scopes
└── segment.go         # resolveSegment, readSegment
```

**Diff-shaped sketch** (`<pre class="shape">`), when the point is what changes and the surrounding shape already exists. Match the sketch to the topic: a file tree, a call tree, a control-flow sketch.

```html
<pre class="shape"> internal/usecase/pdp/
<span class="rm">-├── named_table/lookup.go          <span class="c"># LookupService</span></span>
<span class="ad">+└── logical_path/resolver.go        <span class="c"># Resolver</span></span></pre>
```

**Whole block**, when most of it is new or the reader needs a copyable target shape: the code itself in `<pre>`.

**Diff view** (`<pre class="diff">`), for a real hunk, kept short:

```html
<pre class="diff"><span class="fh">internal/xerror/status.go</span><span class="hk">@@ -31,3 +31,9 @@</span><span class="ln"> }</span><span class="ad">+func IsNotFound(err error) bool {</span><span class="rm">-old line</span></pre>
```

## Components

**Stat cards**, for counts and totals:

```html
<div class="stats">
  <div class="stat"><div class="n">29</div><div class="l">files</div><div class="d up">+174 production</div></div>
</div>
```

**Callouts**, one fact the reader must not miss. Four flavours: `note`, `risk`, `evidence`, `disputed`.

```html
<div class="callout risk"><b>Risk</b>The migration drops two indexes inside one transaction.</div>
```

**Bar chart**, one number per row; width is the share of the largest row:

```html
<div class="bars">
  <span>Tests</span><div class="track"><div class="fill k-test" style="width:76%"></div></div><span class="v">760</span>
</div>
```

**Stacked bar**, added and removed lines of one file, inside a table cell or a `.bars` row:

```html
<div class="stack"><div class="a" style="width:60%"></div><div class="r" style="width:10%"></div></div>
```

**Pills**: kind `prod test docs schema gen config scripts`, tier `light standard deep`, status `ok failed skipped`.

```html
<span class="pill test">test</span>
```

**Timeline**, commits or attempts in order; `class="churn"` on an item that reworked an earlier one:

```html
<ul class="timeline">
  <li><span class="h">2d9eef769</span><span class="t">Commit subject</span><div class="m">What it did.</div></li>
  <li class="churn"><span class="h">944c9f97a</span><span class="t">Review fixes</span><div class="m">Touches resolver.go for the fourth time.</div></li>
</ul>
```

**Matrix table**, behaviours against seams; cells `tick`, `cross`, `na`:

```html
<table class="matrix"><tr><th>Behaviour</th><th>HTTP</th><th>Unit</th></tr>
<tr><td>Deleted table is 404</td><td class="c tick">✓</td><td class="c na">—</td></tr></table>
```

**Ranked list**, findings by weight, with a `high`, `medium` or `low` badge and a where-to-look line:

```html
<ol class="ranked">
  <li><span class="badge high">high</span><b>The new mock is not in git.</b> One sentence of evidence.<div class="where">Where to look: <code>git status</code></div></li>
</ol>
```

**Numbered steps**, an order with a reason per step:

```html
<ol class="steps">
  <li><div><b><code>segment.go</code></b><div class="why">The rule as code, no dependencies.</div></div></li>
</ol>
```

**Before and after**, two columns:

```html
<div class="ba">
  <div class="panel before"><h4>Before</h4><ul><li>Route takes a project UUID only.</li></ul></div>
  <div class="panel after"><h4>After</h4><ul><li>Each part is a UUID or a slug.</li></ul></div>
</div>
```

**Verdict banner**, one per lens that reaches a verdict; `pass`, `mixed` or `fail`:

```html
<div class="verdict pass"><div class="big">Matches the spec</div><div class="why">39 stories. 39 covered.</div></div>
```

**Churn heat strip**, files tinted by commit count, `c1` to `c4`:

```html
<div class="churn"><span class="c4">resolver.go ·4</span><span class="c1">schema.hcl</span></div>
```

**Collapsible evidence**, for long quotes, logs and raw command output:

```html
<details><summary>Numstat the counts come from</summary><div class="body"><pre>...</pre></div></details>
```

**Table**, for anything with more than two columns. Group rows with `<tr class="group"><td colspan="N">…</td></tr>`. Numbers go in `<td class="num">`.

## SVG diagrams

Inline SVG with a `viewBox`, the classes below, and real labels. Put the `<defs>` arrow marker in every SVG that draws an edge:

```html
<defs><marker id="arr" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#6b7280"/></marker></defs>
```

**Flowchart**: `rect.box` for a step (`hot` for the changed step, `ok` for a success end, `end` for a failure end), `polygon.dia` for a decision, `path.edge` for an arrow, `text.lbl.sm` for an edge label.

```html
<svg viewBox="0 0 400 120" role="img" aria-label="One segment">
<defs>…</defs>
<polygon class="dia" points="60,20 120,60 60,100 0,60"/><text class="lbl" x="60" y="64" text-anchor="middle">UUID?</text>
<rect class="box hot" x="180" y="35" width="120" height="50" rx="8"/><text class="lbl mono" x="240" y="65" text-anchor="middle">scope.byUUID</text>
<path class="edge" d="M120,60 L180,60"/><text class="lbl sm" x="150" y="52" text-anchor="middle">yes</text>
</svg>
```

**Sequence diagram**: one `text.lbl` per participant across the top, one `line.life` per participant, `path.edge` left to right for a call and `path.edge.dash` right to left for a return, each with a `text.lbl.mono` label above it and real data in the label.

**Call graph**: the changed symbol as `rect.box.changed` in the centre, callers in a column on the left, callees in a column on the right, curved `path.edge` lines (`C` commands) between them, a `text.lbl.sm` count under each column.

Keep every SVG under about 760 units wide and lay out on a grid: columns 160 units apart, rows 50 units apart. Fewer than ten boxes per diagram; split a larger one.
