#!/usr/bin/env bash
input=$(cat)

# \x1f, not tab: IFS whitespace would merge empty fields and shift the rest.
IFS=$'\x1f' read -r dir CC_MODEL effort added removed rate5h rate7d ctxtok ctxwin transcript < <(jq -r '[
    (.workspace.current_dir // .cwd // ""), (.model.display_name // ""),
    ((.effort | if type == "object" then .level elif type == "string" then . else null end) // ""),
    (.cost.total_lines_added // 0), (.cost.total_lines_removed // 0),
    ((.rate_limits.five_hour.used_percentage | numbers | round) // ""),
    ((.rate_limits.seven_day.used_percentage | numbers | round) // ""),
    (.context_window.total_input_tokens // 0), (.context_window.context_window_size // 0),
    (.transcript_path // "")
  ] | map(tostring) | join("\u001f")' <<< "$input")
[ -n "$CC_MODEL" ] && export CC_MODEL
[ -n "$effort" ] && export CC_EFFORT="(${effort^})"

[ -n "$dir" ] && cd "$dir" 2>/dev/null

[ "$added" = 0 ] && [ "$removed" = 0 ] || export CC_LINES="+${added}/-${removed}"

# Alarm colours (mocha red/yellow) ride inside the env value; starship passes them through.
sev() { # $1 percent, $2 warn at, $3 high at
    if [ "$1" -ge "${3:-90}" ]; then printf '\033[1;38;2;243;139;168m'
    elif [ "$1" -ge "${2:-75}" ]; then printf '\033[1;38;2;249;226;175m'; fi
}

[ -n "$rate5h" ] && export CC_RATE_5H="$(sev "$rate5h")${rate5h}%"

[ -n "$rate7d" ] && export CC_RATE_7D="$(sev "$rate7d")${rate7d}%"

# Codex has no usage API: read the last rate_limits record of the newest rollout.
# Only the two newest day dirs: a session crossing midnight keeps writing yesterday's file.
days=("${CODEX_HOME:-$HOME/.codex}"/sessions/*/*/*)
# Not ${days[@]: -2}: with < 2 elements it expands to nothing and `ls -t` lists the cwd.
rollouts=()
for d in "${days[@]:${#days[@]}>2 ? ${#days[@]}-2 : 0}"; do rollouts+=("$d"/rollout-*.jsonl); done
codex_rollout=$(ls -t "${rollouts[@]}" 2>/dev/null | head -1)
if [ -f "$codex_rollout" ]; then
    codex="" codex_max=0
    # pct first: `read` swallows a leading empty field.
    while IFS=$'\t' read -r pct label; do
        codex="${codex}${codex:+ }${label:+$label }${pct}%"
        [ "$pct" -gt "$codex_max" ] && codex_max=$pct
    done < <(tac "$codex_rollout" | grep -m1 '"rate_limits":{' | jq -r '
        (.payload.rate_limits // .rate_limits) as $rl | [$rl.primary, $rl.secondary]
        | map(select(. != null and .resets_at > now)) | sort_by(.window_minutes) | reverse
        | .[] | "\(.used_percent | round)\t\(if .window_minutes < 1440 then "󰥔" else "" end)"')
    [ -n "$codex" ] && export CC_CODEX="$(sev "$codex_max")$codex"
fi

# OpenRouter balance (claude-deepseek sessions), cached 5 min; a failed fetch keeps the last value.
if [[ "${ANTHROPIC_BASE_URL:-}" == *openrouter.ai* ]] && [ -n "${ANTHROPIC_AUTH_TOKEN:-}" ]; then
    or_cache="${XDG_RUNTIME_DIR:-/tmp}/claude-statusline/openrouter-credits"
    if [ -z "$(find "$or_cache" -mmin -5 2>/dev/null)" ]; then
        mkdir -p "${or_cache%/*}"
        or_left=$(curl -sf -m 2 -H "Authorization: Bearer $ANTHROPIC_AUTH_TOKEN" \
            https://openrouter.ai/api/v1/credits | jq -r '.data | .total_credits - .total_usage | numbers')
        [ -n "$or_left" ] && printf '%s\n' "$or_left" > "$or_cache"
    fi
    or_left=$(cat "$or_cache" 2>/dev/null)
    if [ -n "$or_left" ]; then
        or_color=$(awk -v d="$or_left" 'BEGIN {
            if (d < 1) printf "\033[1;38;2;243;139;168m"
            else if (d < 5) printf "\033[1;38;2;249;226;175m" }')
        export CC_OPENROUTER="${or_color}\$$(printf '%.2f' "$or_left")"
    fi
fi

# Percent used of the auto-compact point (400k), not the 1M window; the payload omits it.
if [ "$ctxtok" -gt 0 ] 2>/dev/null; then
    compact=${CLAUDE_CODE_AUTO_COMPACT_WINDOW:-400000}
    [ "$ctxwin" -gt 0 ] && [ "$ctxwin" -lt "$compact" ] && compact=$ctxwin
    ctxpct=$(( ctxtok * 100 / compact ))
    if [ "$ctxpct" -ge 85 ]; then ctx='\033[1;38;2;243;139;168m'
    elif [ "$ctxpct" -ge 70 ]; then ctx='\033[1;38;2;245;194;231m'
    elif [ "$ctxpct" -ge 50 ]; then ctx='\033[1;38;2;249;226;175m'
    else ctx=''; fi
    export CC_CTX="$(printf "$ctx")󰕯 ${ctxpct}%"
fi

# Prompt-cache time left: last response timestamp + 1h subscription TTL (API-key sessions are 5m).
if [ -f "$transcript" ]; then
    last=$(tac "$transcript" | grep -m1 '"usage":{' | jq -r '.timestamp // empty | sub("\\.[0-9]+Z$"; "Z") | fromdateiso8601')
    if [ -n "$last" ]; then
        age=$(( $(date +%s) - last ))
        if [ "$age" -ge 3600 ]; then color='\033[1;38;2;243;139;168m'
        elif [ "$age" -ge 2700 ]; then color='\033[1;38;2;245;194;231m'
        elif [ "$age" -ge 1800 ]; then color='\033[1;38;2;249;226;175m'
        else color=''; fi
        [ "$age" -lt 3600 ] && cache="$(( 60 - age / 60 ))m" || cache="cold"
        export CC_CACHE="$(printf "$color")󰔟 $cache"
    fi
fi

# Restart chip: claude never reloads its binary or env, nor plugins and hooks short of /reload-plugins.
# First render per exec snapshots the config; later renders compare. /restart execs in place,
# keeping pid and start time, so the key also takes the stack address, which each exec moves.
# Only keys a running process won't pick up are hashed, so /model writes don't trip it.
claude_pid=$PPID
for _ in 1 2 3; do
    [ "$(cat /proc/$claude_pid/comm 2>/dev/null)" = claude ] && break
    claude_pid=$(awk '{print $4}' /proc/$claude_pid/stat 2>/dev/null)
done
if [ "$(cat /proc/$claude_pid/comm 2>/dev/null)" = claude ]; then
    cfg="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
    running=$(readlink /proc/$claude_pid/exe); running=${running% (deleted)}
    installed=$(readlink -f "$(command -v claude)")
    loaded=$( { jq -cS '[.enabledPlugins, .hooks, .env]' "$cfg/settings.json"
                jq -cS '.plugins | map_values(map(.version))' "$cfg/plugins/installed_plugins.json"
              } 2>/dev/null | cksum)
    snap="${XDG_RUNTIME_DIR:-/tmp}/claude-statusline/$claude_pid-$(awk '{print $22 "-" $28}' /proc/$claude_pid/stat)"
    [ -f "$snap" ] || { mkdir -p "${snap%/*}"; printf '%s\n' "$loaded" > "$snap"; }
    stale=""
    [ -n "$installed" ] && [ "$running" != "$installed" ] && stale="${installed##*/}"
    [ "$loaded" != "$(cat "$snap")" ] && stale="${stale:+$stale }config"
    [ -n "$stale" ] && export CC_STALE="$stale"
fi

# Mirrors the cholo hook's own on/off test.
[ "${CHOLO_OFF:-}" != 1 ] && [ -f "$HOME/.config/agents/skills/cholo/SKILL.md" ] && export CC_CHOLO=cholo

[ -n "${CC_RATE_7D:-}${CC_RATE_5H:-}${CC_CODEX:-}${CC_OPENROUTER:-}" ] && export CC_QUOTA_SEP=1
[ -n "${CC_CTX:-}${CC_CACHE:-}" ] && export CC_CTX_SEP=1
[ -n "${CC_CHOLO:-}${CC_LINES:-}" ] && export CC_EXTRA_SEP=1

STARSHIP_CONFIG="$HOME/.config/claude/statusline/starship.toml" starship prompt
