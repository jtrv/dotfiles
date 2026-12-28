# Fable 5.2 routing review (2026-11-30)

**Verdict: no row.** Opus 5.5 stays the strongest tier. Fable 5.2 is not routed
anywhere while it needs usage credits.

## Why

- Claude Code blocks it without credits: `claude -p --model claude-fable-5-2`
  prints "Fable 5.2 requires usage credits" (checked 2026-11-30). The Pro
  promotion ended 2026-11-16. The user declined to buy credits.
- API list price is $8 / $40 per MTok against Opus 5.5's $4 / $20
  (platform.claude.com Fable 5.2 overview). Not confirmed that Claude Code's
  credit rate equals the API rate.
- Artificial Analysis coding-agents index (2026-11-30): Fable 5.2 high 58.2 at
  $7.51/task, Opus 5.5 max 58.2 at $12.61/task. Fable leads FrontierCode 2.0
  (+4.7), Opus leads SWE-Atlas-QnA (+4.1). Equal capability does not justify a
  metered cost on top of a subscription that already covers Opus.
- Fable's effort curve peaks at high/xhigh; max scored lower (55.7) at ~3× cost.
  Relevant if the review reopens: never route Fable at max.

## Not settled

Left open because the cost block decided the review: the DeepSWE row labels
(`claude-fable-5` / `claude-opus-5`, no point version), the meaning of AA's
"Default Fallback" label, and a local planted-answer probe.

## Reopen

`watches/fable-subscription.sh` prints CHECK once Fable runs without credits.
Then redo steps 2–5 of the handoff plan: the open items above, the
strongest-tier call (index vs. the QnA-heavy debugging/review row), and the
scouts Claude-side picks.
