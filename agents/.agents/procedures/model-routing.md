# Model routing

Every launch picks a provider first, then the model and effort for its role within that provider. Match the model to the work's judgement load: scouting is cheap work, so the strongest models go to planning and judging.

## Provider

A thread's provider is the T3 provider instance it runs on; `orchestrator_capabilities` names yours as `inheritedProviderInstanceId`.

1. **Inherit.** A launch runs on its immediate parent's provider instance, at every level: top-level threads, planning threads, conductors, ticket threads, `Agent` subagents and `delegate_task` children.
2. **Switch only when named.** Use another provider only when Danny, or the skill or runbook step being followed, names that provider for this launch. A model name in an example, a column of the tables below, or a role's cost is never a reason to switch.
3. **A switch carries down.** After a switch, the child's provider is the default for everything it launches, at every depth, until a later launch is again named otherwise.
4. **Billing follows the instance.** Keep the parent's `providerInstanceId`, not just the model family. `claudeAgent` and `codex` are paid by work. `opencode` is Danny's personal OpenCode Go plan: a Claude model listed there bills that plan, so a Claude parent never reaches Claude through OpenCode.

Provider instances: `claudeAgent` (Claude), `codex` (Codex), `opencode` (OpenCode Go). `cursor` has no column; use it only when Danny names it.

## Roles

Each cell is model · effort. A skill that says "the planner row" takes that row from your provider's column.

| Role | Work | Claude (`claudeAgent`) | Codex (`codex`) | OpenCode Go (`opencode`) |
|---|---|---|---|---|
| scout | explore code, search, fetch issues and docs, summarise | `haiku` · low | `gpt-6.1-terra` · low | `opencode-go/deepseek-v4.1-flash` · low |
| mechanic | merge branches, move files, apply a fully specified edit | `haiku` · medium | `gpt-6.1-terra` · medium | `opencode-go/deepseek-v4.1-flash` · low |
| editor | rewrite a finished text without changing what it says: unslop, plain English, consistency fixes | `sonnet` · medium | `gpt-6.2-sol` · medium | `opencode-go/glm-5.3-flash` · high |
| builder | implement one ticket test-first, fix a graded findings list | `sonnet` · high | `gpt-6.2-sol` · high | `opencode-go/deepseek-v4.1-flash` · high |
| ticket | a ticket thread: builds one ticket, grades it, signs it off | `claude-sonnet-5-5` · high | `gpt-6.2-sol` · high | `opencode-go/deepseek-v4.1-flash` · high |
| conductor | a session running an implementation runbook or a multi-ticket workflow | `claude-sonnet-5-5` · high | `gpt-6.2-sol` · high | `opencode-go/glm-5.3` · high |
| planner | a planning thread: grilling, spec, tickets | `claude-opus-5-5` · high | `gpt-6.2-astra` · high | `opencode-go/kimi-k3.1-pro` · high |
| author | a session writing a design document with Danny (an ERD, an ADR set) | `claude-opus-5-5` · high | `gpt-6.2-astra` · high | `opencode-go/glm-5.3` · high |
| judge | code review, grading, spec and ticket synthesis | `opus` · high | `gpt-6.2-sol` · high | `opencode-go/glm-5.3` · high |
| second reader | a grade's second read of its failing claims | `opus` · high | `gpt-6.2-astra` · high | `opencode-go/kimi-k3.1-pro` · high |

## Review and lens tiers

| Tier | Claude | Codex | OpenCode Go |
|---|---|---|---|
| deep; correctness and spec reviewers | `opus` · high | `gpt-6.2-sol` · high | `opencode-go/glm-5.3` · high |
| design reviewer | `sonnet` · high | `gpt-6.2-sol` · high | `opencode-go/glm-5.3` · high |
| standard | `sonnet` · medium | `gpt-6.2-sol` · medium | `opencode-go/glm-5.3-flash` · high |
| fast | `haiku` · low | `gpt-6.1-terra` · low | `opencode-go/deepseek-v4.1-flash` · low |

- **Lenses** explain a branch and gate nothing. Their tiers take these rows: light the fast row, standard the standard row, deep the design reviewer row. The `lenses` skill passes each tier's model and effort on every dispatch, so a lens never runs on the session's model; on Claude it dispatches the `lens-light`, `lens-standard` and `lens-deep` agents.
- **Second reviewer**: a review skill that names one runs it on the other provider, so every review carries two providers' opinions. From a Claude session: `codex`, `gpt-6.2-sol` · `reasoningEffort: high`. From a Codex session: `claudeAgent`, `claude-opus-5-5` · `effort: high`. From an OpenCode session: ask Danny. It holds one fan-out slot, and its own subagents stay on its provider.

## Launching

- **Subagents** (`Agent` tool) run on the session's own provider: pass `model` and `effort` from your provider's column. Built-in agents count: an `Explore` agent is a scout. Work that matches no row takes the cheapest row that fits; a subagent never inherits the session's model. When the harness's native subagents cannot set the model, launch the role through `delegate_task` on your own provider.
- **Threads** (`t3_thread_launch`): set `modelSelection` to your provider instance, the row's model id, and its effort option.
- **Delegated tasks** (`delegate_task`): call `orchestrator_capabilities` first and check the model is listed. Set `target` to your provider's `driverKind`, `model` to the model id, and `options` to that provider's effort key: `effort` (Claude), `reasoningEffort` (Codex), `variant` (OpenCode).
- **Claude agents with a model in their definition** keep it in a Claude session. On another provider, do their work through `delegate_task` on your provider, with the agent's definition as the brief.
- **Fan-out**: at most 3 subagents run at once; queue the rest. A pass over one document runs as one subagent, or as at most 3 chunks.
- **Fable**: `claude-fable-5-2` at `high` replaces the Claude planner or author model only when Danny asks for it, and then only for that one session. Subagents never run on it.

## Stronger models

Each provider's models climb one ladder:

- Claude: `haiku` → `sonnet` → `opus`
- Codex: `gpt-6.1-terra` → `gpt-6.2-sol` → `gpt-6.2-astra`
- OpenCode Go: `opencode-go/deepseek-v4.1-flash` → `opencode-go/glm-5.3` → `opencode-go/kimi-k3.1-pro`

When a role's work fails twice, or your provider no longer offers a row's model, take the next rung up on the same ladder and say so in the run's report. When the top rung does not fit either, stop and ask Danny. Never cross providers to fill a gap.

The Codex and OpenCode cells follow the 2026-11-19 model guide and are mostly untried; record what a first run costs and how it went in the run's retro.
