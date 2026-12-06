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

`route <role>` prints a launch's model and effort, from `model-routing.json` beside this file: the `t3_thread_launch` `modelSelection`, the `delegate_task` target, and the subagent model with its provider's effort key. It defaults to your thread's own provider; pass `--provider <instance>` for a launch the rules above move to another one, and on OpenCode, which sets no `T3CODE_THREAD_ID`. `route --help` lists every role.

Pick the role by the work:

- **scout**: explore code, search, fetch issues and docs, summarise.
- **mechanic**: merge branches, move files, apply a fully specified edit.
- **editor**: rewrite a finished text without changing what it says: unslop, plain English, consistency fixes.
- **builder**: implement one ticket test-first, fix a graded findings list.
- **ticket**: a ticket thread that builds one ticket, grades it and signs it off.
- **conductor**: a session running an implementation runbook or a multi-ticket workflow.
- **planner**: a planning thread: grilling, spec, tickets.
- **author**: a session writing a design document with Danny (an ERD, an ADR set).
- **judge**: code review, grading, spec and ticket synthesis.
- **second-reader**: a grade's second read of its failing claims.

Review tiers: **deep** (correctness and spec reviewers), **design-reviewer**, **standard** and **fast**.

- **Lenses** explain a branch and gate nothing. `lens-light`, `lens-standard` and `lens-deep` route to the fast, standard and design-reviewer tiers. The `lenses` skill passes each tier's model and effort on every dispatch, so a lens never runs on the session's model; on Claude it dispatches the `lens-light`, `lens-standard` and `lens-deep` agents.
- **Second reviewer**: a review skill that names one runs it on the other provider, so every review carries two providers' opinions; `route second-reviewer` prints it from your session's provider. It holds one fan-out slot, and its own subagents stay on its provider.

## Launching

- **Subagents** (`Agent` tool) run on the session's own provider with the model and effort `route` prints. Built-in agents count: an `Explore` agent is a scout. Work that matches no role takes the cheapest role that fits; a subagent never inherits the session's model. When the harness's native subagents cannot set the model, launch the role through `delegate_task` on your own provider.
- **Threads** (`t3_thread_launch`) take `route`'s `modelSelection` as printed.
- **Delegated tasks** (`delegate_task`): call `orchestrator_capabilities` first and check the model is listed, then pass `route`'s target.
- **Claude agents with a model in their definition** keep it in a Claude session. On another provider, do their work through `delegate_task` on your provider, with the agent's definition as the brief.
- **Fan-out**: at most 3 subagents run at once; queue the rest. A pass over one document runs as one subagent, or as at most 3 chunks.
- **Fable**: `claude-fable-5-2` at `high` replaces the Claude planner or author model only when Danny asks for it, and then only for that one session. Subagents never run on it.

## Stronger models

Each provider's models climb one ladder:

- Claude: `haiku` → `sonnet` → `opus`
- Codex: `gpt-6.1-terra` → `gpt-6.2-sol` → `gpt-6.2-astra`
- OpenCode Go: `opencode-go/deepseek-v4.1-flash` → `opencode-go/glm-5.3` → `opencode-go/kimi-k3.1-pro`
- Antigravity: `gemini-4-hydrogen` → `gemini-4-neon`

When a role's work fails twice, or your provider no longer offers a role's model, take the next rung up on the same ladder and say so in the run's report. When the top rung does not fit either, stop and ask Danny. Never cross providers to fill a gap.

The Codex and OpenCode routes follow the 2026-11-19 model guide and are mostly untried; record what a first run costs and how it went in the run's retro.

The Antigravity routes follow the 2026-12-03 Model landscape note and the first ticket run (youmadeit app#47, 2026-12-03); the judge, reviewer and editor routes are untried. The Orchestrator ids (`gemini-pro-orchestrator-neon`) are undocumented, and their effort is not adjustable. Neon's context window in Antigravity is 512K. Google publishes no numeric quota; `agy usage` shows two meters, each with a five-hour and a weekly limit:

- **Gemini**: about 2.9M tokens per 1 % of the weekly limit, whichever Gemini model spends them, so about 290M a week (one run, rounded percentages). The model choice barely changes the cost.
- **Claude and GPT**: about 5.6M tokens a week; three Opus calls emptied its five-hour limit. No route uses it.

Record each private run's cost and the `agy usage` drop in its retro.

## Out of quota

A provider whose meter is empty takes no new launch.

- **Private project, Antigravity empty**: move the launch to `opencode` while it has quota. With both empty: when only a five-hour limit is empty, wait for its reset; when a weekly limit is empty, stop and ask Danny.
- **Never fall back** to `claudeAgent` or `codex` on a private project unless Danny names them.
- **Second reviewer**: when its provider is empty, skip it, and the review's report says it was skipped for quota.
- Say in the run's report which meter ran out, when, and how long the run waited.
