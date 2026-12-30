# GPT-6.3 Astra — 2026-12-14

## Decision

- **GPT-6.3 Astra at effort `high` replaces GPT-6.2 Astra at `xhigh`** on both
  Astra rows ("Repeated attempts have failed", and "Ambiguous, hard debugging"
  when the session is not on Opus 5.5), in the scouts deep tier, and in the Pi
  `delegate` Codex model list.
- **The Sol rows stay with GPT-6.1 Sol at `medium`.** AA publishes only the Max
  row for GPT-6.1 Sol, so the holder's configuration has no comparable number
  (see Readings).

GPT-6.3 Astra appeared in `codex debug models` (codex-cli 0.172.0) on
2026-12-14; the model cache from 2026-12-09 did not list it, so
`watches/new-models.sh` had not flagged it yet. Catalog: "Our most capable and
intuitive model", `default_reasoning_level: low`, efforts low–ultra, 272k
context. GPT-6.2 Astra is now described as "Previous generation".

## Leaderboard snapshot (fetched 2026-12-14)

**Artificial Analysis coding agents** (artificialanalysis.ai/agents/coding-agents),
parsed from the `self.__next_f` payload. Index = equal-weight FrontierCode 2.0,
SWE-Atlas-QnA and Terminal-Bench v4 (all at version 2.5.1 in the payload), the
same components as the 2026-11-30 report, so the numbers compare with it. AA's
default row for GPT-6.3 Astra is Max. Harness: Codex for every row.

| Model (effort) | Index | FrontierCode 2.0 | QnA | TB v4 | Cost/task | Wall | Total tok |
|---|---|---|---|---|---|---|---|
| GPT-6.3 Astra (max) | 55.3 | 44.6 | 55.1 | 66.2 | $6.20 | 23m | 6.58M |
| GPT-6.3 Astra (xhigh) | 53.6 | 42.8 | 52.4 | 65.7 | $3.35 | 14m | 3.49M |
| **GPT-6.3 Astra (high)** | **53.6** | 43.8 | 49.7 | 67.2 | $2.15 | 11m | 2.10M |
| GPT-6.2 Astra (max) | 53.5 | 41.7 | 55.1 | 63.6 | $5.12 | 25m | 4.67M |
| GPT-6.2 Astra (xhigh), previous holder | 53.1 | 43.5 | 53.8 | 62.1 | $3.20 | 17m | 3.09M |
| GPT-6.2 Astra (high) | 52.3 | 42.2 | 54.6 | 60.1 | $2.37 | 16m | 2.26M |
| GPT-6.1 Sol (max) | 52.2 | 42.5 | 59.9 | 54.0 | $1.51 | 22m | 4.33M |
| GPT-6.3 Astra (medium) | 50.0 | 40.0 | 46.8 | 63.1 | $1.05 | 8m | 0.90M |
| GPT-6.2 Astra (medium) | 49.1 | 39.9 | 53.8 | 53.5 | $1.20 | 12m | 1.02M |
| GPT-6.2 Astra (low) | 35.6 | 26.5 | 36.3 | 43.9 | $0.70 | 8m | 0.55M |
| GPT-6.3 Astra (low) | 34.4 | 26.4 | 32.8 | 43.9 | $0.52 | 6m | 0.35M |

**DeepSWE** (`artifacts/v1.1/leaderboard-live.json`): no GPT-6.2 or GPT-6.3
entry; the file's last update is 2026-09-22.
**RealSWE** and **BenchLM**: not checked.

## Readings

- **GPT-6.3 Astra high against the holder (GPT-6.2 Astra xhigh):** index 53.6
  vs 53.1, cost 67%, wall time 64%, tokens 68%. Better on all four, so it takes
  the rows without a judgment call.
- **High, not xhigh:** 6.3 at xhigh scores the same index (53.6, 0.5362 vs
  0.5358) for 56% more cost, 37% more time and 66% more tokens. Max adds 1.7
  points for nearly three times the cost and twice the time.
- **The one component that dropped:** SWE-Atlas-QnA (codebase question
  answering) falls from 53.8 to 49.7, while Terminal-Bench v4 rises 5.1 points
  and FrontierCode holds. For the debugging and review rows the index decides;
  if a QnA-shaped row ever routes to Astra, re-check against this column.
- **Sol rows:** 6.3 Astra medium (50.0, $1.05, 8m, 0.90M) is cheaper and
  faster than GPT-6.1 Sol max on every metric but scores 2.2 points less, and
  6.1 Sol at medium — the configuration the rows actually use — has no AA row.
  No comparison on the holder's configuration exists, so the rows stay.

## Local probe

Not run. `contexts/harnesses.md` step 4 calls for one: a bounded task shaped
like the row's work with a planted answer, on holder and candidate at each
effort. The placement rests on AA alone until it runs.

## Re-check when

- AA or DeepSWE publishes GPT-6.1 Sol at medium on this index: the Sol rows
  against GPT-6.3 Astra medium.
- DeepSWE or RealSWE adds GPT-6.3 Astra: confirm the long-horizon and
  private-codebase results hold.
