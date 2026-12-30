# Opus 5.6, Sonnet 5.6 and Gemini Helium — 2026-12-28

`watches/new-models.sh` flagged all three on 2026-12-28.

## Decision

- **Opus 5.6 replaces Opus 5.5 as the strongest tier** (`AGENTS.md`, "Agent
  instructions get the strongest model").
- **Gemini Helium takes no row.** Gemini 4 Neon keeps the agy one-shot row.
- **Sonnet 5.6 at `high` replaces GPT-6.1 Sol (`medium`) on both coding rows**
  ("Substantial separable task", judgment half, and "Demanding coding work"),
  in every harness. Chosen by the user 2026-12-28 without a local probe. Sol
  keeps delegated prose, the scouts standard tier's Codex option and Pi
  `delegate`'s default, which has no Claude runner.
- **Opus 5.6 runs at `medium`**, not `high`. Chosen by the user 2026-12-28.

## Leaderboard snapshot (fetched 2026-12-28)

Artificial Analysis coding agents, parsed from the `self.__next_f` payload.
Component columns are in the order of the 2026-12-14 report; its GPT-6.3 Astra
rows reproduce exactly, so the numbers compare with it. Harness: Claude Code,
Codex or Antigravity CLI by family.

| Model (effort) | Index | FrontierCode 2.0 | QnA | TB v4 | Cost/task | Wall | Total tok |
|---|---|---|---|---|---|---|---|
| Opus 5.6 (max) | 59.8 | 53.2 | 57.5 | 68.7 | $10.92 | 65m | 21.88M |
| Opus 5.6 (xhigh) | 59.7 | 54.5 | 58.1 | 66.7 | $3.11 | 24m | 4.51M |
| Opus 5.6 (high) | 58.7 | 53.7 | 57.8 | 64.6 | $2.07 | 18m | 2.56M |
| Opus 5.6 (medium) | 57.6 | 53.0 | 57.3 | 62.6 | $1.64 | 15m | 1.74M |
| Opus 5.6 (low) | 57.5 | 53.9 | 59.9 | 58.6 | $1.56 | 13m | 1.67M |
| Fable 5.2 (xhigh) | 58.5 | 49.2 | 62.1 | 64.1 | $15.47 | 53m | 9.75M |
| Opus 5.5 (max) | 58.2 | 44.0 | 65.9 | 64.6 | $12.61 | 65m | 15.89M |
| Opus 5.5 (medium) | 46.8 | 26.0 | 60.5 | 54.0 | $1.88 | 17m | 2.80M |
| Sonnet 5.6 (max) | 57.3 | 49.9 | 54.3 | 67.7 | $3.93 | 42m | 14.85M |
| Sonnet 5.6 (xhigh) | 57.2 | 51.2 | 55.6 | 64.6 | $1.68 | 24m | 4.85M |
| Sonnet 5.6 (high) | 53.6 | 51.1 | 51.6 | 58.1 | $1.00 | 18m | 2.44M |
| Sonnet 5.6 (medium) | 50.2 | 42.8 | 51.3 | 56.6 | $0.66 | 15m | 1.40M |
| Sonnet 5.6 (low) | 48.5 | 43.0 | 48.4 | 54.0 | $0.51 | 13m | 0.98M |
| GPT-6.3 Astra (high) | 53.6 | 43.8 | 49.7 | 67.2 | $2.15 | 11m | 2.10M |
| GPT-6.1 Sol (max) | 52.2 | 42.5 | 59.9 | 54.0 | $1.51 | 22m | 4.33M |
| GPT-6.2 Sol (medium) | 45.4 | 36.3 | 50.3 | 49.5 | $0.57 | 8m | 2.28M |
| Gemini 4 Neon (high) | 55.2 | 41.4 | 59.7 | 64.6 | $4.10 | 23m | 7.87M |
| Gemini Helium (xhigh) | 50.1 | 39.7 | 51.1 | 59.6 | $1.72 | 16m | 6.30M |
| Gemini Helium (high) | 46.9 | 35.1 | 46.0 | 59.6 | $1.27 | 14m | 4.83M |
| Gemini Helium (medium) | 33.8 | 23.8 | 30.6 | 47.0 | $0.63 | 8m | 2.28M |

**DeepSWE** (file generated 2026-09-22): no entry for any of the three.
**RealSWE**: no entry; Opus 5.5 still leads it at 56.8%.
**BenchLM**: Opus 5.6 and Sonnet 5.6 carry estimated scores only and are
unranked; Helium is listed, its score was not read.

## Readings

- **Opus 5.6 against Opus 5.5:** at medium it is better on all four metrics
  (+10.8 index). At max it is +1.6 for less money, the same wall time and 38%
  more tokens. API price is unchanged ($4/$20 per MTok). QnA is the component
  that dropped (57.5 vs 65.9 at max, 57.3 vs 60.5 at medium). Above xhigh the
  index is flat: max costs 3.5 times as much for 0.1.
- **Opus 5.6 against Fable 5.2:** higher index at xhigh for a fifth of the cost.
- **Astra rows stay.** Opus 5.6 low beats Astra high on index, cost and tokens
  but is 2 minutes slower. Those rows also buy a different family's judgment.
- **Helium:** no AA row exists for Neon medium, the row's holder, so there is no
  like-for-like comparison. At high, Helium gives up 8.3 points to Neon for
  31% of the cost; at medium its index is 33.8.
- **Sonnet 5.6 against Sol:** Sonnet high beats GPT-6.1 Sol max on all four, but
  the rows run Sol at medium, which has no AA row. Sol max is the only
  comparison available, and it says nothing about Sol medium's cost or speed.
- **Consequences of the swap:** coding workers now spend the Claude plan, not
  the ChatGPT plan, and a Claude reviewer is same-family for their code.

## Not done

No local probe was run, so nothing here is confirmed in this setup.
