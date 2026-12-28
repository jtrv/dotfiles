# Python verify loop

Stack: `uv` (env/runner) + `ruff` (format + lint) + `ty` (types) + `pytest`.
Everything runs through `uv run` / `uv tool` — never bare `pip`/`python`.

## 1. The gate

One command, ideally a mise task (`mise run check`) so it's discoverable and canonical:

```sh
uv run ruff format --check .
uv run ruff check .
uv run ty check
uv run pytest -q
```

No task/script yet → write one before the second change; the loop is only cheap as
one command. `uv run` auto-syncs the env from the lockfile, so the gate also catches
drift a stale venv would hide.

**Strictness parity with clippy `-D warnings`:**

- ruff: broad `lint.select` (at minimum `E,W,F,I,UP,B,SIM,RUF,PTH,FBT,TRY,C4,PIE,PERF,ANN`
  — lint rules beat prose: annotations, pathlib, boolean traps, exception style, comprehension and
  perf idioms are enforced, not requested), zero violations,
  **no per-file-ignores dumping ground**. `# noqa: RULE` is the `#[allow]` analog —
  rule code mandatory (`lint.unfixable` aside, enforce via `RUF100` unused-noqa +
  ruff's `noqa` requires-code behavior), documented reason, last resort.
- ty: every rule an error. ty has no strict mode and never flags unannotated
  code — ruff's `ANN` group is what makes annotations mandatory.

  ```toml
  [tool.ty.rules]
  all = "error"

  [tool.ty.analysis]
  respect-type-ignore-comments = false
  ```

  - `all = "error"` turns on `blanket-ignore-comment` (bare `# ty: ignore` fails)
    and `unused-ignore-comment` (stale suppressions fail, the RUF100 analog), plus
    the opt-in strict rules (`unsound-return`, `missing-type-argument`,
    `redundant-condition`, …).
  - `respect-type-ignore-comments = false` — otherwise a blanket `# type: ignore`
    silently suppresses; suppressions are `# ty: ignore[rule-name]` only.
  - Known gap vs basedpyright `all`: no `reportUnknown*` equivalent, so `Any`
    leaking in from untyped dependencies passes silently. Wrap such libraries at
    the boundary (see "Parse, don't validate").
- **Tests are type-checked too** — fixture/mock type drift should be red before
  pytest runs. New code: annotate test params (`ANN` requires it). Legacy
  suites: relax *only* `ANN` for `tests/` via a scoped per-file ignore — never
  exclude `tests/` from ty wholesale, which
  hides the drift the check exists to catch.
- pytest runtime warnings are errors:

  ```toml
  [tool.pytest.ini_options]
  filterwarnings = ["error"]
  addopts = "--strict-markers --strict-config"
  xfail_strict = true
  ```

  Expect to curate a small `ignore::...` list for third-party deprecations from day
  one — pytest applies the filter during collection/import too, so upstream noise
  *will* hit the gate; each entry gets a comment, same discipline as `# noqa`.
  `pytest.warns(...)` and `@pytest.mark.filterwarnings` are the per-test escape
  hatches. `xfail_strict` makes an XPASS a failure, not silent green.
- **One version of truth:** `requires-python` (lower bound = oldest supported
  version) plus `.python-version`. ruff and ty both take their target version from
  the `requires-python` lower bound; don't also set `python-version` in
  `[tool.ty.environment]` — two numbers drift.
- **No baselines or bulk suppression.** ty has a `baseline` setting and
  `ty check --add-ignore`; never use either. They convert today's entire debt into
  permanently invisible passes. A repo that already has one: treat it as gate-rot
  to burn down.
- Exhaustiveness: `match` over enums/unions ends in `case _: assert_never(x)`
  (`typing.assert_never`) — adding a variant must be a type error, the sealed-`when`
  analog.
- Editor = gate: use ty's language server (`ty server`), not Pylance — spec disagreements
  between engines generate noise that trains you to ignore squiggles.

## 2. Cadence

Narrow first, gate before commit:

```sh
uv run ruff check --fix path/touched.py && uv run ruff format path/touched.py
uv run ty check path/touched.py              # types on touched files
uv run pytest tests/test_touched.py -x -q    # touched tests only
mise run check                               # full gate, pre-commit
```

**Failures:** `pytest --tb=short` for the assertion + first repo frame; add
`--junitxml=build/test-results.xml` in CI so failures are greppable, don't scroll
console output. ruff prints `file:line:rule` directly; ty does with `--output-format concise`.

## 3. Named idioms

The un-lintable residue — each names a specific idiom because generic "be pythonic"
prose measurably does nothing (and the checkable subset lives in the ruff select
above). Mostly anti-Java-isms:

- **No class wrappers around functions.** A class with only static/class methods or
  a single `run()` is a module — use module-level functions.
- **Plain attributes, no getters/setters.** `@property` only when behavior is
  actually needed — that's what makes it safe to start with a plain attribute.
- **`Protocol` over ABC inheritance for interfaces.** Structural typing is the
  idiom; skip the `@abstractmethod` ceremony unless shared behavior is inherited.
- **Parse, don't validate.** Convert external data (JSON, DB rows, config) into
  frozen `slots=True` dataclasses at the boundary; don't pass dicts through the
  core — typed objects are what make the strict type gate bite.
- **Let exceptions propagate.** Catch only where you can handle or add context;
  never blanket try/except-log-and-continue. `TRY` lints the shape; where to catch
  is judgment.
- **`collections`/`itertools` before hand-rolling** — `Counter`, `defaultdict`,
  `groupby` over accumulation loops.

## 4. Notes

- **Flake vs regression:** re-run the failing test alone. Passes alone, fails under
  full-suite load = load flake — say so; don't "fix" the test and destroy its signal.
- **A test asserting a default you changed** gets updated to pin the NEW value —
  never loosened or deleted. The assertion is the record of the decision.
- **Fixtures over mocks where a real object is cheap**; a mock that re-implements the
  dependency's behavior is a second copy of the bug surface.
- **Pin the clock** through one injectable seam (`freezegun` or an explicit `now()`
  parameter); a direct `datetime.now()` read in screen/report-facing code is a
  production bug to fix, not a fixture problem.
- **Lockfile is part of the gate:** `uv lock --check` fails if `pyproject.toml` and
  `uv.lock` drifted — cheap, add it to the task.
- **One-off scripts:** PEP 723 inline metadata (`# /// script` block) + `uv run
  script.py` — deps declared in the file, isolated ephemeral env, `requires-python`
  even fetches a matching interpreter. No ad-hoc venvs for quick scripts.

## 5. Shared discipline

- **Never buy gate speed with gate coverage.** Hash-stamps and skip-lanes stop
  checking files that can break the build while still reading green — strictly worse
  than no change. Ask what a speed-up stops checking; measure claimed numbers
  yourself.
- **Review goes cross-model:** hand the diff to Codex (`codex:codex-rescue`), told
  to hunt defects and not praise. Findings back to the implementer; re-review only
  what changed. A same-family reviewer mostly confirms — leaving the family is the
  point. Plans get the same treatment via the `plan-refute` skill.
- **Mutation testing** (break wiring, confirm red) and **negative controls** (remove
  the fix, confirm the regression test fails).
- **Reproduce empirically** in a separate `git worktree` — never stash/reset in a
  shared tree.
- **A load-bearing number lives in a runnable assertion**, not a doc comment; then
  mutation-test the assertion.
- **Fix at the root, not the fixture:** when production disagrees with the harness,
  first ask whether production is simply wrong.
- **A subagent's report is evidence, not verdict** — re-derive key claims before
  acting; when a review says you're wrong, verify rather than concede reflexively.
