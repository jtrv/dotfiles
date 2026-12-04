#!/usr/bin/env bash
# agy statusline: fills the CC_* chips of Claude's starship.toml from agy's payload.
input=$(cat)

IFS=$'\x1f' read -r dir CC_GEMINI_MODEL ctxpct quota quota_max < <(jq -r '
  # Buckets that never ran report reset_in_seconds 0 (epoch reset_time).
  ([.quota // {} | to_entries[] | select(.value.reset_in_seconds > 0)
    | {five: (.key | endswith("-5h")), pct: ((1 - .value.remaining_fraction) * 100 | round)}]
   | sort_by(.five)) as $q
  | [ (.workspace.current_dir // .cwd // ""), (.model.display_name // ""),
      ((.context_window.used_percentage | numbers | round) // ""),
      ($q | map((if .five then "󰥔 " else "" end) + "\(.pct)%") | join(" ")),
      ($q | map(.pct) | max // 0) ]
  | map(tostring) | join("\u001f")' <<< "$input")
[ -n "$CC_GEMINI_MODEL" ] && export CC_GEMINI_MODEL

[ -n "$dir" ] && cd "$dir" 2>/dev/null

# Same alarm colours and thresholds as Claude's statusline.sh.
if [ -n "$quota" ]; then
    if [ "$quota_max" -ge 90 ]; then color='\033[1;38;2;243;139;168m'
    elif [ "$quota_max" -ge 75 ]; then color='\033[1;38;2;249;226;175m'
    else color=''; fi
    export CC_GEMINI="$(printf "$color")$quota"
fi

# Percent of the full window: agy reports no compact point.
if [ -n "$ctxpct" ] && [ "$ctxpct" -gt 0 ]; then
    if [ "$ctxpct" -ge 85 ]; then ctx='\033[1;38;2;243;139;168m'
    elif [ "$ctxpct" -ge 70 ]; then ctx='\033[1;38;2;245;194;231m'
    elif [ "$ctxpct" -ge 50 ]; then ctx='\033[1;38;2;249;226;175m'
    else ctx=''; fi
    export CC_CTX="$(printf "$ctx")󰕯 ${ctxpct}%"
fi

STARSHIP_CONFIG="$HOME/.config/claude/statusline/starship.toml" starship prompt
