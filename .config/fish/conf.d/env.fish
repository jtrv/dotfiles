# XDG Base Directories
set -gx XDG_CACHE_HOME    "$HOME/.cache"
set -gx XDG_CONFIG_HOME   "$HOME/.config"
set -gx XDG_DATA_HOME     "$HOME/.local/share"
set -gx XDG_DESKTOP_DIR   "$HOME/"
set -gx XDG_DOCUMENTS_DIR "$HOME/documents"
set -gx XDG_DOWNLOAD_DIR  "$HOME/downloads"
set -gx XDG_MUSIC_DIR     "$HOME/media/music"
set -gx XDG_PICTURES_DIR  "$HOME/media/pictures"
set -gx XDG_STATE_HOME    "$HOME/.local/state"

# Cache
set -gx BUNDLE_USER_CACHE "$XDG_CACHE_HOME/bundle"
set -gx CODEX_HOME        "$XDG_CACHE_HOME/codex"
set -gx LESSHISTFILE      "$XDG_CACHE_HOME/less/history"
set -gx PUB_CACHE         "$XDG_CACHE_HOME/pub"
set -gx TEXMFVAR          "$XDG_CACHE_HOME/texlive/texmf-var"

# Config
set -gx ANTIGRAVITY_CLI_CONFIG_DIR  "$XDG_CONFIG_HOME/gemini/config"
set -gx AWS_CONFIG_FILE             "$XDG_CONFIG_HOME/aws/config"
set -gx AWS_SHARED_CREDENTIALS_FILE "$XDG_CONFIG_HOME/aws/credentials"
set -gx BUNDLE_USER_CONFIG          "$XDG_CONFIG_HOME/bundle"
set -gx CLAUDE_CONFIG_DIR           "$XDG_CONFIG_HOME/claude"
set -gx PI_CODING_AGENT_DIR         "$XDG_CONFIG_HOME/pi/agent"
set -gx CONTEXT_MODE_DIR            "$XDG_STATE_HOME/context-mode"
# context-mode ignores the override in silence unless the directory already exists
test -d $CONTEXT_MODE_DIR; or mkdir -p $CONTEXT_MODE_DIR
set -gx DOCKER_CONFIG               "$XDG_CONFIG_HOME/docker"
set -gx DOTFILES                    "$XDG_CONFIG_HOME/dotfiles"
set -gx GEMRC                       "$XDG_CONFIG_HOME/gem/gemrc"
set -gx JUPYTER_CONFIG_DIR          "$XDG_CONFIG_HOME/jupyter"
set -gx NETRC                       "$XDG_CONFIG_HOME/.netrc"
set -gx NPM_CONFIG_USERCONFIG       "$XDG_CONFIG_HOME/npm/npmrc"
set -gx PARALLEL_HOME               "$XDG_CONFIG_HOME/parallel"
set -gx PRETTIERD_DEFAULT_CONFIG    "$XDG_CONFIG_HOME/prettier/prettier.config.js"
set -gx PYTHONSTARTUP               "$XDG_CONFIG_HOME/python/pythonrc"
set -gx XINITRC                     "$XDG_CONFIG_HOME/X11/xinitrc"
set -gx _JAVA_OPTIONS -Djava.util.prefs.userRoot="$XDG_CONFIG_HOME/java"

# Data
set -gx ANDROID_AVD_HOME   "$XDG_DATA_HOME/android/avd"
set -gx ANDROID_HOME       "$XDG_DATA_HOME/android"
set -gx ANDROID_USER_HOME  "$XDG_DATA_HOME/android"
set -gx BUNDLE_USER_PLUGIN "$XDG_DATA_HOME/bundle"
set -gx BUN_INSTALL        "$XDG_DATA_HOME/bun"
set -gx CARGO_HOME         "$XDG_DATA_HOME/cargo"
set -gx FORTUNE_DIR        "$XDG_DATA_HOME/fortunes"
set -gx GEM_HOME           "$XDG_DATA_HOME/gem"
set -gx GNUPGHOME          "$XDG_DATA_HOME/gnupg"
set -gx GOPATH             "$XDG_DATA_HOME/go"
set -gx GRADLE_USER_HOME   "$XDG_DATA_HOME/gradle"
set -gx NIMBLE_DIR         "$XDG_DATA_HOME/nimble"
set -gx NODE_REPL_HISTORY  "$XDG_DATA_HOME/node_repl_history"
set -gx NVM_DIR            "$XDG_DATA_HOME/nvm"
set -gx PASSWORD_STORE_DIR "$XDG_DATA_HOME/pass"
set -gx RBENV_ROOT         "$XDG_DATA_HOME/rbenv"
set -gx RUSTUP_HOME        "$XDG_DATA_HOME/rustup"
set -gx SSB_HOME           "$XDG_DATA_HOME/zoom"
set -gx USQL_HISTORY       "$XDG_DATA_HOME/usql/history"
set -gx WINEPREFIX         "$XDG_DATA_HOME/wine"
set -gx W3M_DIR            "$XDG_DATA_HOME/w3m"

# Runtime
set -gx XAUTHORITY "$XDG_RUNTIME_DIR/Xauthority"

# State
set -gx ANALYZER_STATE_LOCATION_OVERRIDE "$XDG_STATE_HOME/Dart/analysis_server"
set -gx HISTFILE                         "$XDG_STATE_HOME/bash/history"
set -gx PI_CODING_AGENT_SESSION_DIR      "$XDG_STATE_HOME/pi/sessions"

# Misc
set -gx ATUIN_NOBIND                "true"
set -gx BAT_PAGER                   "kak"
set -gx BROWSER                     "firefox-devedition"
set -gx CARAPACE_BRIDGES            "fish,bash"
set -gx CONCEAL_FINDER              "fzf"
set -gx DELTA_PAGER                 "kak"
set -gx EDITOR                      "kak"
set -gx fish_greeting
set -gx LAST30DAYS_MEMORY_DIR       "$XDG_DOCUMENTS_DIR/Last30Days"
set -gx MANPAGER                    "kak -e 'set buffer filetype man'"
set -gx MCAT_PAGER                  "kak"
set -gx PAGER                       "kak"
set -gx SCCACHE_DIRECT              true
set -gx TERMINAL                    "alacritty"
set -gx VISUAL                      "kak"
set -gx VIRTUAL_ENV_DISABLE_PROMPT  true

# sh resolves to bash on this system; dash starts ~10x faster for %sh{} blocks.
# Leaving it unset when dash is missing — an empty value makes kakoune exec "".
command -q dash; and set -gx KAKOUNE_POSIX_SHELL (command -v dash)

set -gx FZF_DEFAULT_OPTS "\
--ansi \
--multi \
--reverse \
--tabstop=2 \
--preview-window border-vertical \
--bind='\
alt-a:select-all,\
alt-d:deselect-all,\
alt-k:preview-up,\
alt-j:preview-down,\
alt-b:preview-page-up,\
alt-f:preview-page-down,\
ctrl-b:page-up,\
ctrl-f:page-down,\
ctrl-u:half-page-up,\
ctrl-d:half-page-down,\
ctrl-space:jump,\
preview-scroll-up:preview-half-page-up,\
preview-scroll-down:preview-half-page-down\
'"

# catppucin theme
set -gx FZF_DEFAULT_OPTS "\
$FZF_DEFAULT_OPTS \
--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 \
--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
--color=marker:#f5e0dc,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 \
"

set -gx SKIM_DEFAULT_OPTIONS "\
--ansi \
--multi \
--reverse \
--tabstop=2 \
--tiebreak=score \
--bind='\
alt-a:select-all,\
alt-d:deselect-all,\
alt-k:preview-up,\
alt-j:preview-down,\
alt-b:preview-page-up,\
alt-f:preview-page-down,\
ctrl-b:page-up,\
ctrl-f:page-down,\
ctrl-u:half-page-up,\
ctrl-d:half-page-down,\
ctrl-space:jump,\
preview-scroll-up:preview-up,\
preview-scroll-down:preview-down\
'"

# catppucin theme
set -gx SKIM_DEFAULT_OPTIONS "\
$SKIM_DEFAULT_OPTIONS \
--color=fg:#cdd6f4,\
bg:#1e1e2e,\
matched:#313244,\
matched_bg:#f2cdcd,\
current:#cdd6f4,\
current_bg:#45475a,\
current_match:#1e1e2e,\
current_match_bg:#f5e0dc,\
spinner:#a6e3a1,\
info:#cba6f7,\
prompt:#89b4fa,\
cursor:#f38ba8,\
selected:#eba0ac,\
header:#94e2d5,\
border:#6c7086"

set PATH /home/sugimoto/.local/bin /home/sugimoto/.local/share/bun/bin /home/sugimoto/.local/share/cargo/bin /home/sugimoto/.local/share/go/bin $PATH
