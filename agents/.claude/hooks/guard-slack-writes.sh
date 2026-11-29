#!/usr/bin/env bash
# PreToolUse hook for Slack MCP writes: agents post only to Danny's own DM.
# Any other target is denied with a pointer to drafts, which Danny reviews and sends from Slack.
# The DM id lives outside this public repo, in OWN_DM_FILE; without it every write is denied.
set -euo pipefail

readonly OWN_DM_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/agents/slack-own-dm"
readonly DRAFT_HINT="Slack writes reach only Danny's own DM. For anyone else, save a draft with slack_send_message_draft and tell Danny, who sends it from Slack."
readonly MISSING_ID_HINT="Slack writes are blocked: ${OWN_DM_FILE} holding Danny's own DM id is missing. Save a draft with slack_send_message_draft and tell Danny."

own_dm() {
  [[ -s "$OWN_DM_FILE" ]] || return 1
  tr -d '[:space:]' < "$OWN_DM_FILE"
}

target_channel() {
  jq -r '.tool_input.channel_id // empty'
}

deny() {
  jq -n --arg reason "$1" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $reason}}'
  exit 0
}

main() {
  local dm

  dm="$(own_dm)" || deny "$MISSING_ID_HINT"

  [[ "$(target_channel)" == "$dm" ]] || deny "$DRAFT_HINT"

  exit 0
}

main
