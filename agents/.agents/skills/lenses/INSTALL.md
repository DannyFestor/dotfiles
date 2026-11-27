# Install

The skill is harness-neutral. Model names live only in the per-harness subagent files under `harness/`. Each tier is a subagent named `lens-<tier>`; `deep` inherits the orchestrator's model, `standard` and `light` name a cheaper one.

## Claude Code

```bash
ln -s ~/.agents/skills/lenses ~/.claude/skills/lenses
mkdir -p ~/.claude/agents
for t in light standard deep; do
  ln -s ~/.agents/skills/lenses/harness/claude-code/agents/lens-$t.md ~/.claude/agents/lens-$t.md
done
```

The agent files deny `Edit`; the contract keeps `Write` to the one output page.

## OpenCode

```bash
mkdir -p ~/.config/opencode/agents
for t in light standard deep; do
  ln -s ~/.agents/skills/lenses/harness/opencode/agents/lens-$t.md ~/.config/opencode/agents/lens-$t.md
done
```

OpenCode's `edit` permission covers file creation too, so the agent files leave it on and the contract alone keeps writes to the one page. OpenCode subagents never inherit the conversation, so `troubles` always runs on `lens-deep` there.

## Change the models

Edit the `model` line of the tier's file under `harness/<harness>/agents/`. The lens-to-tier table in `SKILL.md` needs no change.
