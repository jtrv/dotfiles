#!/usr/bin/env bash
# Bar: Claude Code runs claude-fable-5-2 on the subscription, without usage credits
# -> redo the Fable routing review (research/2026-11-30-fable-5-2-routing.md).
# Deferred 2026-11-30: Fable 5.2 needs metered credits; the user won't buy them.
set -uo pipefail
out=$(timeout 90 claude -p --model claude-fable-5-2 "Reply with the word ok." </dev/null 2>&1)
if grep -qi 'requires usage credits' <<<"$out"; then
  echo "NOT-READY: Fable 5.2 still requires usage credits"
elif grep -qiw 'ok' <<<"$out"; then
  echo "CHECK: Fable 5.2 answered without a credits block — confirm it is on the subscription, not credits"
else
  echo "UNKNOWN: unexpected reply — $(head -c 160 <<<"$out" | tr '\n' ' ')"
fi
