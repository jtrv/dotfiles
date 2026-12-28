#!/usr/bin/env bash
# agy statusline: populates AGY_* chips for ~/.config/gemini/starship.toml from agy's payload.
input=$(cat)

IFS=$'\x1f' read -r dir model_raw effort_raw ctxpct q7d q5h < <(jq -r '
  # Buckets that never ran report reset_in_seconds 0 (epoch reset_time).
  ([.quota // {} | to_entries[] | select(.value.reset_in_seconds > 0)
    | {five: (.key | endswith("-5h")), pct: ((1 - .value.remaining_fraction) * 100 | round)}]) as $q
  | [ (.workspace.current_dir // .cwd // ""),
      (.model.display_name // ""),
      (.model.effort // ""),
      ((.context_window.used_percentage | numbers | round) // ""),
      ($q | map(select(.five | not) | .pct | tostring) | join(" ")),
      ($q | map(select(.five) | .pct | tostring) | join(" ")) ]
  | map(tostring) | join("\u001f")' <<< "$input")

[ -n "$dir" ] && cd "$dir" 2>/dev/null

# Split trailing "(High)" effort tag out of display_name so it can render dimmer than the model.
model_re='^(.+)[[:space:]](\([^)]+\))$'
if [[ "$model_raw" =~ $model_re ]]; then
    export AGY_MODEL="${BASH_REMATCH[1]}"
    export AGY_EFFORT="${BASH_REMATCH[2]}"
elif [ -n "$model_raw" ]; then
    export AGY_MODEL="$model_raw"
    [ -n "$effort_raw" ] && export AGY_EFFORT="(${effort_raw^})"
fi

# Alarm colours (Catppuccin Mocha red/yellow) ride inside the env value; starship passes them through.
sev() { # $1 percent, $2 base ANSI sequence
    if [ "$1" -ge 90 ]; then printf '\033[1;38;2;243;139;168m'
    elif [ "$1" -ge 75 ]; then printf '\033[1;38;2;249;226;175m'
    else printf '%b' "$2"; fi
}

format_quota() { # $1 glyph, $2 base ANSI sequence, $3 space-separated pcts
    local glyph=$1 base=$2 out="" pct
    for pct in $3; do
        out="${out}${out:+ }$(sev "$pct" "$base")${glyph} ${pct}%"
    done
    printf '%s' "$out"
}

if [ -n "$q7d" ]; then
    export AGY_QUOTA_SEP=1
    export AGY_QUOTA_7D="$(format_quota $'\U000F0AE2' '\033[1;38;2;148;226;213m' "$q7d")"
fi

if [ -n "$q5h" ]; then
    export AGY_QUOTA_SEP=1
    export AGY_QUOTA_5H="$(format_quota '󰥔' '\033[1;38;2;148;226;213m' "$q5h")"
fi

# Percent of the full window: agy reports no compact point.
if [ -n "$ctxpct" ] && [ "$ctxpct" -gt 0 ]; then
    if [ "$ctxpct" -ge 85 ]; then ctx='\033[1;38;2;243;139;168m'
    elif [ "$ctxpct" -ge 70 ]; then ctx='\033[1;38;2;245;194;231m'
    elif [ "$ctxpct" -ge 50 ]; then ctx='\033[1;38;2;249;226;175m'
    else ctx=''; fi
    export AGY_CTX="$(printf "$ctx")󰕯 ${ctxpct}%"
fi

STARSHIP_CONFIG="$HOME/.config/gemini/starship.toml" starship prompt
