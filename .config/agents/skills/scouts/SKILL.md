---
name: scouts
description: >
  Use when the user says "scouts", "send scouts", "/scouts", or asks for
  several independent takes, alternative approaches, or different paths
  forward on a problem before choosing one — a design fork, an unclear fix,
  a migration strategy, a "how should we even approach this". Fans the
  context out to N read-only workers split across two model families of
  matched tier, each pushed toward a different angle, then reports the
  spread of options found.
---

# Scouts

Scouts map the option space; they do not pick the winner or build anything.
Value comes from *spread*: two model families so their training blind spots
differ, and a distinct angle per scout so they do not all walk the same
obvious road. Five scouts returning the same answer is one finding, not five.

## 1. Frame the context

Write one **context brief** every scout receives verbatim:

- the problem and the goal, in the user's terms;
- hard constraints (must keep X, cannot add Y, deadline, platform);
- where to look: repo paths, docs, URLs, logs — the scout reads them itself;
- what "a path forward" means here (a design, a fix, a plan, a tool choice).

Leave out your own preferred answer and reasoning about it. A scout handed
the lead's hypothesis anchors on it, and the spread collapses.

## 2. Pick the tier

Match the tier to how hard the context is to reason about, not how large it
is. Both families run at the same tier, so no scout is the "weak" opinion.

| Tier | Context looks like | Claude family | Second family |
|---|---|---|---|
| light | well-trodden problem, small surface, options mostly known | `sonnet` | Gemini `gemini-4-neon-medium` |
| standard | real tradeoffs, a few files or systems, default | `sonnet` | Codex `gpt-6.1-sol` (effort `medium`) |
| deep | architecture, ambiguous root cause, high cost of a wrong path | `opus` | Codex `gpt-6.2-astra` (effort `xhigh`) |

The pair is the same whichever harness or model is steering: scouts are
spawned through each family's own CLI, never the session's subagent tool,
so a Codex or Pi session gets the same Claude + non-Claude split. A Gemini
scout runs read-only under agy, which cannot list or search files, so its
brief names every file it needs by absolute path.

## 3. Pick N

**User gave a number** → use it. Do not ask about the count.

**No number** → choose one and **confirm with the user before dispatching**
(one short question: N, tier, the angle list). Size it by two things:

- *how much the answer can vary* — one plausible fix vs. many credible designs;
- *how much the spread matters* — reversible tweak vs. a choice that is
  expensive to undo.

| Variation × stakes | N |
|---|---|
| low × low | 2 |
| low × high, or high × low | 4 |
| high × high | 6 |
| wide open and expensive to get wrong | 8 |

Above 8, angles start repeating; say so if the user asks for more and
offer to raise it anyway.

Split N evenly between the two families; an odd N gives the extra scout to
the Claude column at light tier and to the second family otherwise.

## 4. Assign angles

Each scout gets one angle, appended to the context brief. Pick angles that
fit the problem; draw from these and invent better ones:

- **minimal** — smallest change that resolves it, accepting known limits;
- **root** — fix the underlying cause even if the change is larger;
- **reuse** — what already exists (in the repo, stdlib, platform, a mature
  tool) that makes this mostly go away;
- **prior art** — how other projects or ecosystems solved this, adapted;
- **reframe** — question the goal or a constraint; is a different problem
  the real one?
- **contrarian** — the option a reasonable engineer would dismiss first,
  argued seriously;
- **long horizon** — what holds up in a year as the system grows;
- **fastest to learn** — the cheapest experiment that tells us which path is right.

When N exceeds the angles that genuinely fit, give the same angle to one
scout from *each* family rather than inventing a hollow one — that pairing
is itself a useful cross-family comparison.

## 5. Dispatch

`scripts/scouts-run` runs every scout in parallel and read-only from plain
shell, so it works the same in Claude Code, Codex and Pi. Do not
dispatch scouts through the harness's own subagent tool: that ties the
families to whichever harness started the run.

Make a run directory in the scratchpad (or `$TMPDIR`) holding one brief
per scout (`<id>.md`: context + angle + output contract) and a
tab-separated `scouts.tsv`:

```
s1	sonnet	web
s2	gpt-6.1-sol
s3	sonnet
s4	gpt-6.1-sol
```

Column 2 is the model from the tier table; it picks the CLI (`claude -p`,
`codex exec`, `agy-run`). A Codex model carries its effort as a suffix
(`gpt-6.2-astra:xhigh`); without one it runs at `medium`. `web` in column 3 gives a Claude scout
`WebSearch,WebFetch`, for angles that need outside research (prior art,
reuse). Run from the repo the scouts should read:

```sh
~/.config/agents/skills/scouts/scripts/scouts-run run "$RUN"
```

It blocks until every scout finishes (minutes; 10–30 at the deep tier,
capped per scout by `SCOUT_TIMEOUT`, default 1800 s) and then prints one
status line per scout. Answers land in `$RUN/<id>.out`, errors in
`<id>.err`; `scouts-run status "$RUN"` shows progress from another call.
Run it the way the harness runs a long command, or its tool timeout kills
every scout with it: Claude Code `run_in_background`, Codex a long-running
exec session, Pi bash with a timeout above `SCOUT_TIMEOUT`. Do not detach
it with `setsid`/`nohup`: Codex's sandbox kills detached children the
moment the launching command returns.

In Codex, run it **outside the sandbox** (request escalation). Under
`workspace-write` every scout fails: no network for the APIs, and a
read-only `$CODEX_HOME` for the nested `codex exec`.

Every brief ends with this output contract, verbatim:

> You are one of several scouts exploring different ways forward. Do not
> edit files. Return at most 3 distinct paths, best first, each with:
> **Name** (a few words) · **What** (2–4 sentences) · **Steps** (short list)
> · **Costs and risks** · **Evidence** (file:line, doc, or command output you
> actually checked — not general knowledge) · **Kill condition** (what fact
> would make this path wrong). Stay on your angle; a path off your angle
> must be labelled as such.

## 6. Report

Wait for every scout. A scout that timed out, errored or returned nothing
is reported as failed with the reason — never silently dropped and never
filled in by guessing.

Then report to the user:

1. **Paths found** — cluster duplicates into one path, and for each path
   list which scouts reached it and from which family. Independent arrival
   from both families is a signal worth stating; one family only is too.
2. **Comparison** — a short table: path · effort · risk · reversibility ·
   strongest evidence.
3. **Outliers** — any path only one scout found that would change the
   decision if true.
4. **Your read** — clearly separated from the findings: which path you would
   take and the cheapest check that would confirm it. Do not let this
   section overwrite what scouts actually said.
5. **Failures** — scouts that returned nothing, if any.

Scout evidence is unverified until checked. Before recommending a path,
confirm the one or two facts it stands on yourself.
