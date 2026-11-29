#!/usr/bin/env bash
set -uo pipefail

input=$(cat)

RESET='\033[0m'
BLUE='\033[2;34m'
GREEN='\033[2;32m'
YELLOW='\033[2;33m'
MAGENTA='\033[2;35m'
CYAN='\033[2;36m'
GRAY='\033[2;37m'

# Single jq call (instead of one per field) keeps the status line fast: it
# renders on every prompt, so process-spawn overhead adds up quickly.
# NB: split on \x1f, not a real tab. bash's `read` treats tab/space/newline as
# "IFS whitespace" and collapses runs of them (and strips them at the edges)
# no matter what IFS is set to, which silently drops empty fields and shifts
# every variable after them. \x1f isn't whitespace, so empty fields survive.
IFS=$'\x1f' read -r cwd model output_style used_pct total_tokens vim_mode \
  repo_owner repo_name five_hour five_hour_resets seven_day seven_day_resets \
  agent_name worktree_name pr_number effort_level < <(
    jq -r '[
    .workspace.current_dir,
    .model.display_name,
    .output_style.name,
    .context_window.used_percentage,
    .context_window.total_input_tokens,
    .vim.mode,
    .workspace.repo.owner,
    .workspace.repo.name,
    .rate_limits.five_hour.used_percentage,
    .rate_limits.five_hour.resets_at,
    .rate_limits.seven_day.used_percentage,
    .rate_limits.seven_day.resets_at,
    .agent.name,
    .worktree.name,
    .pr.number,
    .effort.level
  ] | map(if . == null then "" else (. | tostring) end) | @tsv' <<<"$input" | tr '\t' '\037'
  )

# Format a token count into a short human-readable form, e.g. 12345 -> 12.3K
format_token_count() {
  local count="$1"
  if [ "$count" -ge 1000000 ]; then
    awk -v n="$count" 'BEGIN { printf "%.1fM", n / 1000000 }'
  elif [ "$count" -ge 1000 ]; then
    awk -v n="$count" 'BEGIN { printf "%.1fK", n / 1000 }'
  else
    printf '%s' "$count"
  fi
}

branch=""
dirty=""
ahead_behind=""
if git -C "$cwd" --no-optional-locks rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null || true)
  [ -z "$branch" ] && branch=$(git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null || true)

  if [ -n "$(git -C "$cwd" --no-optional-locks status --porcelain 2>/dev/null || true)" ]; then
    dirty="*"
  fi

  upstream=$(git -C "$cwd" --no-optional-locks rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || true)
  if [ -n "$upstream" ]; then
    ab=$(git -C "$cwd" --no-optional-locks rev-list --left-right --count "$upstream...HEAD" 2>/dev/null || true)
    ahead=$(awk '{print $2}' <<<"$ab")
    behind=$(awk '{print $1}' <<<"$ab")
    [ "${ahead:-0}" -gt 0 ] 2>/dev/null && ahead_behind="${ahead_behind}\xe2\x86\x91${ahead}"
    [ "${behind:-0}" -gt 0 ] 2>/dev/null && ahead_behind="${ahead_behind}\xe2\x86\x93${behind}"
  fi
fi

time_now=$(date "+%H:%M:%S")

line1="${BLUE}${cwd}${RESET}"
[ -n "$worktree_name" ] && line1="${line1} ${GRAY}wt:${worktree_name}${RESET}"

line2=""
if [ -n "$branch" ]; then
  [ -n "$repo_owner" ] && line2="${GRAY}${repo_owner}/${repo_name}${RESET} "
  line2="${line2}${GREEN}${branch}${dirty}${RESET}"
  [ -n "$ahead_behind" ] && line2="${line2} ${YELLOW}${ahead_behind}${RESET}"
  [ -n "$pr_number" ] && line2="${line2} ${GRAY}PR#${pr_number}${RESET}"
fi

line3="${MAGENTA}${model}${RESET}"
[ -n "$agent_name" ] && line3="${line3} ${GRAY}[${agent_name}]${RESET}"
[ -n "$output_style" ] && line3="${line3} ${GRAY}(${output_style})${RESET}"
[ -n "$effort_level" ] && line3="${line3}  ${GRAY}effort:${effort_level}${RESET}"
if [ -n "$used_pct" ]; then
  ctx_pct="($(printf '%.0f' "$used_pct")%)"
  if [ -n "$total_tokens" ]; then
    ctx_str="ctx $(format_token_count "$total_tokens") ${ctx_pct}"
  else
    ctx_str="ctx ${ctx_pct}"
  fi
  line3="${line3}  ${CYAN}${ctx_str}${RESET}"
fi
[ -n "$vim_mode" ] && line3="${line3}  ${YELLOW}${vim_mode}${RESET}"

line4=""
if [ -n "$five_hour" ]; then
  five_hour_reset_str=""
  [ -n "$five_hour_resets" ] && five_hour_reset_str=" (resets $(date -r "$five_hour_resets" "+%H:%M" 2>/dev/null))"
  line4="${YELLOW}5h: $(printf '%.0f' "$five_hour")%${five_hour_reset_str}${RESET}"
fi
if [ -n "$seven_day" ]; then
  [ -n "$line4" ] && line4="${line4} "
  seven_day_reset_str=""
  [ -n "$seven_day_resets" ] && seven_day_reset_str=" (resets $(date -r "$seven_day_resets" "+%a %H:%M" 2>/dev/null))"
  line4="${line4}${YELLOW}7d: $(printf '%.0f' "$seven_day")%${seven_day_reset_str}${RESET}"
fi
[ -n "$line4" ] && line4="${line4}  "
line4="${line4}${GRAY}${time_now}${RESET}"

printf "%b" "$line1"
[ -n "$line2" ] && printf "\t%b" "$line2"
printf "\n"
printf "%b\t" "$line3"
printf "%b\n" "$line4"
