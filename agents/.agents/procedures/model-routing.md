# Model routing

Every launch picks a provider first, then the model and effort for its role within that provider. Match the model to the work's judgement load: scouting is cheap work, so the strongest models go to planning and judging.

## Provider

A thread's provider is the T3 provider instance it runs on; `orchestrator_capabilities` names yours as `inheritedProviderInstanceId`.

1. **Inherit.** A launch runs on its immediate parent's provider instance, at every level: top-level threads, planning threads, conductors, ticket threads, `Agent` subagents and `delegate_task` children. A launch into a project on the other billing side (rule 5) takes that side's default instead.
2. **Switch only when named.** Beyond the billing side, use another provider only when Danny, or the skill or runbook step being followed, names that provider for this launch. A model name in an example, a column of the tables below, or a role's cost is never a reason to switch.
3. **A switch carries down.** After a switch, the child's provider is the default for everything it launches, at every depth, until a later launch is again named otherwise.
4. **Billing follows the instance.** Keep the parent's `providerInstanceId`, not just the model family. Work pays `claudeAgent` and `codex`. Danny pays `opencode` and `antigravity`: a Claude model listed on either bills his plan, so a parent on a work instance never reaches Claude through them. On `antigravity`, never pick a Claude or GPT model: their meter is too small for any role.
5. **Billing by project.** Work projects (everything under `~/work/`) run on `claudeAgent` and `codex`. Private projects (everything else) run on `antigravity` by default, and on `opencode` for the second reviewer or when Antigravity's quota runs out (see Out of quota). Claude or Codex run on a private project only when Danny names them; the hub orchestrator thread stays on Claude by his choice.

Provider instances: `claudeAgent` (Claude), `codex` (Codex), `opencode` (OpenCode Go, Danny's personal plan), `antigravity` (Antigravity, Danny's personal Google AI plan). `cursor` has no column; use it only when Danny names it.

## Roles

Each cell is model · effort; the Antigravity Orchestrator takes no effort. A skill that says "the planner row" takes that row from your provider's column.

| Role | Work | Claude (`claudeAgent`) | Codex (`codex`) | OpenCode Go (`opencode`) | Antigravity (`antigravity`) |
|---|---|---|---|---|---|
| scout | explore code, search, fetch issues and docs, summarise | `haiku` · low | `gpt-6.1-terra` · low | `opencode-go/deepseek-v4.1-flash` · low | `gemini-4-hydrogen` · low |
| mechanic | merge branches, move files, apply a fully specified edit | `haiku` · medium | `gpt-6.1-terra` · medium | `opencode-go/deepseek-v4.1-flash` · low | `gemini-4-hydrogen` · medium |
| editor | rewrite a finished text without changing what it says: unslop, plain English, consistency fixes | `sonnet` · medium | `gpt-6.2-sol` · medium | `opencode-go/glm-5.3-flash` · high | `gemini-4-hydrogen` · medium |
| builder | implement one ticket test-first, fix a graded findings list | `sonnet` · high | `gpt-6.2-sol` · high | `opencode-go/deepseek-v4.1-flash` · high | `gemini-pro-orchestrator-neon` |
| ticket | a ticket thread: builds one ticket, grades it, signs it off | `claude-sonnet-5-5` · high | `gpt-6.2-sol` · high | `opencode-go/deepseek-v4.1-flash` · high | `gemini-pro-orchestrator-neon` |
| conductor | a session running an implementation runbook or a multi-ticket workflow | `claude-sonnet-5-5` · high | `gpt-6.2-sol` · high | `opencode-go/glm-5.3` · high | `gemini-pro-orchestrator-neon` |
| planner | a planning thread: grilling, spec, tickets | `claude-opus-5-5` · high | `gpt-6.2-astra` · high | `opencode-go/kimi-k3.1-pro` · high | `gemini-4-neon` · high |
| author | a session writing a design document with Danny (an ERD, an ADR set) | `claude-opus-5-5` · high | `gpt-6.2-astra` · high | `opencode-go/glm-5.3` · high | `gemini-4-neon` · high |
| judge | code review, grading, spec and ticket synthesis | `opus` · high | `gpt-6.2-sol` · high | `opencode-go/glm-5.3` · high | `gemini-4-neon` · high |
| second reader | a grade's second read of its failing claims | `opus` · high | `gpt-6.2-astra` · high | `opencode-go/kimi-k3.1-pro` · high | `gemini-4-carbon` · high |

## Review and lens tiers

| Tier | Claude | Codex | OpenCode Go | Antigravity |
|---|---|---|---|---|
| deep; correctness and spec reviewers | `opus` · high | `gpt-6.2-sol` · high | `opencode-go/glm-5.3` · high | `gemini-4-neon` · high |
| design reviewer | `sonnet` · high | `gpt-6.2-sol` · high | `opencode-go/glm-5.3` · high | `gemini-4-neon` · high |
| standard | `sonnet` · medium | `gpt-6.2-sol` · medium | `opencode-go/glm-5.3-flash` · high | `gemini-4-hydrogen` · high |
| fast | `haiku` · low | `gpt-6.1-terra` · low | `opencode-go/deepseek-v4.1-flash` · low | `gemini-4-hydrogen` · low |

- **Lenses** explain a branch and gate nothing. Their tiers take these rows: light the fast row, standard the standard row, deep the design reviewer row. The `lenses` skill passes each tier's model and effort on every dispatch, so a lens never runs on the session's model; on Claude it dispatches the `lens-light`, `lens-standard` and `lens-deep` agents.
- **Second reviewer**: a review skill that names one runs it on the other provider, so every review carries two providers' opinions. From a Claude session: `codex`, `gpt-6.2-sol` · `reasoningEffort: high`. From a Codex session: `claudeAgent`, `claude-opus-5-5` · `effort: high`. From an Antigravity session: `opencode`, `opencode-go/glm-5.3` · `variant: high`. From an OpenCode session: `antigravity`, `gemini-4-neon` · `thought_level: high`. It holds one fan-out slot, and its own subagents stay on its provider.

## Launching

- **Subagents** (`Agent` tool) run on the session's own provider: pass `model` and `effort` from your provider's column. Built-in agents count: an `Explore` agent is a scout. Work that matches no row takes the cheapest row that fits; a subagent never inherits the session's model. When the harness's native subagents cannot set the model, launch the role through `delegate_task` on your own provider.
- **Threads** (`t3_thread_launch`): `modelSelection` is `{"instanceId": "<provider instance>", "model": "<model id>", "options": {"<effort key>": "<effort>"}}`, with the effort key from the Delegated tasks bullet. For example `{"instanceId": "antigravity", "model": "gemini-4-neon", "options": {"thought_level": "high"}}`, or `{"instanceId": "codex", "model": "gpt-6.2-sol", "options": {"reasoningEffort": "high"}}`. The Orchestrator takes no `options`: `{"instanceId": "antigravity", "model": "gemini-pro-orchestrator-neon"}`.
- **Delegated tasks** (`delegate_task`): call `orchestrator_capabilities` first and check the model is listed. Set `target` to your provider's `driverKind`, `model` to the model id, and `options` to that provider's effort key: `effort` (Claude), `reasoningEffort` (Codex), `variant` (OpenCode), `thought_level` (Antigravity). The Orchestrator model takes no effort option.
- **Claude agents with a model in their definition** keep it in a Claude session. On another provider, do their work through `delegate_task` on your provider, with the agent's definition as the brief.
- **Fan-out**: at most 3 subagents run at once; queue the rest. A pass over one document runs as one subagent, or as at most 3 chunks.
- **Fable**: `claude-fable-5-2` at `high` replaces the Claude planner or author model only when Danny asks for it, and then only for that one session. Subagents never run on it.

## Stronger models

Each provider's models climb one ladder:

- Claude: `haiku` → `sonnet` → `opus`
- Codex: `gpt-6.1-terra` → `gpt-6.2-sol` → `gpt-6.2-astra`
- OpenCode Go: `opencode-go/deepseek-v4.1-flash` → `opencode-go/glm-5.3` → `opencode-go/kimi-k3.1-pro`
- Antigravity: `gemini-4-hydrogen` → `gemini-4-neon`

When a role's work fails twice, or your provider no longer offers a row's model, take the next rung up on the same ladder and say so in the run's report. When the top rung does not fit either, stop and ask Danny. Never cross providers to fill a gap.

The Codex and OpenCode cells follow the 2026-11-19 model guide and are mostly untried; record what a first run costs and how it went in the run's retro.

The Antigravity cells follow the 2026-12-03 Model landscape note and the first ticket run (youmadeit app#47, 2026-12-03); the judge, reviewer and editor cells are untried. The Orchestrator ids (`gemini-pro-orchestrator-neon`) are undocumented, and their effort is not adjustable. Neon's context window in Antigravity is 512K. Google publishes no numeric quota; `agy usage` shows two meters, each with a five-hour and a weekly limit:

- **Gemini**: about 2.9M tokens per 1 % of the weekly limit, whichever Gemini model spends them, so about 290M a week (one run, rounded percentages). The model choice barely changes the cost.
- **Claude and GPT**: about 5.6M tokens a week; three Opus calls emptied its five-hour limit. No row uses it.

Record each private run's cost and the `agy usage` drop in its retro.

## Out of quota

A provider whose meter is empty takes no new launch.

- **Private project, Antigravity empty**: move the launch to `opencode` while it has quota. With both empty: when only a five-hour limit is empty, wait for its reset; when a weekly limit is empty, stop and ask Danny.
- **Never fall back** to `claudeAgent` or `codex` on a private project unless Danny names them.
- **Second reviewer**: when its provider is empty, skip it, and the review's report says it was skipped for quota.
- Say in the run's report which meter ran out, when, and how long the run waited.
