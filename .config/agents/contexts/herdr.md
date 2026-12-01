# herdr

herdr is the terminal multiplexer every session here runs inside:
workspaces (one per project: `dotfiles`, `nix`, …) hold tabs, tabs hold
panes, and herdr recognises the coding agent in each pane. Use it when work
should be **visible and outlive your turn**: a server or watcher the user
wants to see, a long build or test run, an interactive agent the user may
take over, a new project workspace. A delegated task whose result only you
read stays on the routing table's routes (Agent tool, `codex-rescue`,
`agy-run`), which do not take the user's screen space.

## Before the first command

1. `test "${HERDR_ENV:-}" = 1`, or say you are not inside herdr and stop.
   Never drive the session from outside it.
2. Run `herdr --skill` once and read it. It ships with the binary, so it
   matches the installed version; this file only adds what it leaves out.
   For syntax, run a group bare (`herdr tab`, `herdr pane`): that prints
   help. Bare `herdr` launches the TUI, and a mutating subcommand with its
   arguments left off (`herdr workspace create`) runs with defaults.

## Rules

- **Never take focus.** Pass `--no-focus` to every `create`, `split`,
  `move` and `worktree` call, and never run `focus` or `agent attach`
  unless the user asks. A `create` without it may switch the user's view.
- **Target by ID, never by focus.** Use `--current` or an ID read from a
  JSON response (`jq -r .result.root_pane.pane_id`). IDs are opaque
  (`w1D:t2`, `wN:pX`); never build or guess one.
- **Close what you open, and only that.** Track every tab, pane and
  workspace you create, and close it when its job is done unless the user
  should keep watching it — then say so under Needs you. CLI closes skip
  the TUI's confirmation, so closing someone else's tab kills their agent.
- **Label what you create** (`--label`): an unlabelled tab shows as a bare
  number in the user's sidebar. Use the job, not your name: `tests`,
  `serve`, `review`.
- **Placement:** a command for the current task gets a tab in
  `$HERDR_WORKSPACE_ID`; a split only when the user wants it side by side.
  A new workspace only for a new project or when the user asks; label it
  with the project name, like the existing ones.

## Running commands in a pane

Panes run the user's login shell, **fish**: bash syntax such as `$((…))`
or `$?` fails there. Use `(math …)` and `$status`, or wrap the command in
`bash -c '…'`.

`pane run` prints nothing on success and only queues the text: it does not
wait for the command. `pane wait-output` searches the screen, **including
the echoed command line**, so a sentinel that appears in the command
matches at once, before anything ran. Make the sentinel appear only in the
output — split it with quotes:

```sh
r=$(herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd "$PWD" --label tests --no-focus)
t=$(jq -r .result.tab.tab_id <<<"$r"); p=$(jq -r .result.root_pane.pane_id <<<"$r")
herdr pane run "$p" 'mise run test; echo "rc"=$status'
herdr pane wait-output "$p" --regex '^rc=\d+$' --timeout 600000 | jq -r .result.matched_line
herdr pane read "$p" --source recent-unwrapped --lines 80   # plain text, not JSON
herdr tab close "$t"
```

Most commands answer in JSON, errors on stderr with exit 1; `pane read`
returns plain text. A long log belongs in `ctx_execute`, not a raw read.
To check whether a pane's shell is free, use `herdr pane process-info
--pane "$p"`: the shell is idle when it is the only foreground process
(ignore prompt helpers such as atuin hooks).

## Agents in panes

Follow `herdr --skill` for `agent start` / `prompt --wait` / `read`. Here:

- Name every agent you start (`[a-z][a-z0-9_-]*`) after its job, and pass
  the routing table's model and effort as native args after `--`
  (`herdr agent start review --kind codex --pane "$p" -- -m <model>`).
- `blocked` means a permission or question dialog: read it, and ask the
  user before answering it. Never send keys to approve.
- Every pane already running an agent belongs to another session of the
  user's. Read them freely (`herdr agent list` shows what each is doing);
  never prompt, send keys to, rename or close one you did not start.
- Several agents editing one repo follow `parallel-agents.md`; `herdr
  worktree create --no-focus` gives each its own worktree and workspace.

## State integrations

`herdr integration status` shows which harnesses have herdr's hooks. Pi,
Claude, Codex and antigravity-cli are installed. herdr finds each harness's
config through that harness's own variable (`CLAUDE_CONFIG_DIR`,
`CODEX_HOME`, `PI_CODING_AGENT_DIR`) and falls back to a dot-dir in `$HOME`.
agy has no such variable, so `env.fish` sets herdr's own,
`ANTIGRAVITY_CLI_CONFIG_DIR=$XDG_CONFIG_HOME/gemini/config`. A shell without
it shows antigravity-cli as `not installed`, and an install from that shell
writes to `~/.gemini`. Check that the status line shows the XDG path before
installing or upgrading. The agy hook only reports the session so herdr can
resume the pane. Its `idle`/`working` state comes from screen detection, so
confirm it with `agent read`.
