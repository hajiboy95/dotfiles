#!/bin/zsh
# shellcheck disable=SC1071

# 🚀 Antigravity Agent Jailbreak (Fixes Terminal Blindness)
if [[ -n "$ANTIGRAVITY_AGENT" ]]; then
    export PS1='$ '
    # Unset noisy hooks that inject escape codes or extra output
    unset -f precmd precmd_functions chpwd chpwd_functions 2>/dev/null || true
    # shellcheck disable=SC2034
    precmd_functions=()
    # shellcheck disable=SC2034
    chpwd_functions=()

    # Ensure agent has full power (NVM, etc.)
    # shellcheck disable=SC1091
    [ -f "$HOME/.env_power.zsh" ] && source "$HOME/.env_power.zsh"

    return
fi

### 🛠️ Zsh Configuration

# 1. Automatically remove duplicates from these arrays
# shellcheck disable=SC2034
typeset -U path PATH fpath FPATH


### 🐳 Docker CLI Completions
fpath=("$HOME/.docker/completions" "${fpath[@]}")

# Initialize completions ONCE for everything (Docker, Git, Zsh, etc.)
# compinit's security scan walks every fpath entry on each shell start. Do the
# full scan at most once a day and reuse the cached dump (-C) in between.
autoload -Uz compinit
zmodload -F zsh/stat b:zstat
zmodload zsh/datetime
_zcompdump="${ZDOTDIR:-$HOME}/.zcompdump"
if zstat -A _zcompdump_mtime +mtime "$_zcompdump" 2>/dev/null &&
	((EPOCHSECONDS - _zcompdump_mtime[1] < 86400)); then
	compinit -C -d "$_zcompdump"
else
	compinit -d "$_zcompdump"
	# compinit only rewrites the dump when it is actually out of date, so stamp
	# it here or the check above would pick the full scan on every start.
	touch "$_zcompdump"
fi
unset _zcompdump _zcompdump_mtime

### 🐢 Toolchains (NVM, etc.)
# shellcheck disable=SC1091
[ -f "$HOME/.env_power.zsh" ] && source "$HOME/.env_power.zsh"

# 🔄 Automatic `.nvmrc` switcher
# Switches Node version automatically when entering a directory with a .nvmrc file
autoload -U add-zsh-hook
load-nvmrc() {
  if [[ -f .nvmrc && -r .nvmrc ]]; then
    nvm use
  fi
}
add-zsh-hook chpwd load-nvmrc
load-nvmrc # Run on startup

### 🧭 Utilities
# 🔐 ssh: hand remote hosts a TERM they are guaranteed to have terminfo for.
# Ghostty keeps its xterm-ghostty entry inside the app bundle, so a host that has
# never seen Ghostty would otherwise report an unknown terminal type.
ssh() {
  TERM=xterm-256color command ssh "$@"
}

# 🧭 zoxide (cd replacement)
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh --cmd cd)"
fi

# 🔍 fzf (fuzzy finder)
if command -v fzf >/dev/null 2>&1; then
  # shellcheck disable=SC1090
  source <(fzf --zsh)
  bindkey '^Z' fzf-cd-widget
fi

# Direnv Hook (Automatic Venv Switching)
if command -v direnv >/dev/null 2>&1; then
    eval "$(direnv hook zsh)"
fi

# 🦇 Use 'bat' instead of 'cat' if available
if command -v bat >/dev/null 2>&1; then
  alias cat='bat'
fi

if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons'
fi

_fzf_comprun() {
  local command=$1
  shift

  case "$command" in
    cd)
      fzf "$@" --preview 'eza --tree --color=always --level=2 --git --icons {} | head -200'
      ;;
    *)
      fzf "$@" --preview 'bat --color=always --style=numbers --line-range=:500 {}'
      ;;
  esac
}

### 🍺 Homebrew Settings
export HOMEBREW_NO_ENV_HINTS=1

# ==========================================
# 🎨 UI & COLORS (Starship + Ghostty)
# ==========================================

# 1. Leave TERM to the terminal. Ghostty reports xterm-ghostty, whose terminfo
# adds curly and coloured underlines (Smulx, Setulc) that xterm-256color lacks;
# truecolor comes from COLORTERM either way. Ghostty ships that terminfo inside
# its own bundle rather than the system database, so only remote hosts need the
# older value -- see the ssh wrapper above.

# 2. Enable color output for standard macOS commands
export CLICOLOR=1

# 3. Alias 'grep' to always use colors
alias grep='grep --color=auto'

# 4. Load Starship Prompt
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

# 5. Syntax Highlighting
# Ask Homebrew exactly where the file is so it never breaks
if command -v brew >/dev/null 2>&1; then
    syntax_path="$(brew --prefix zsh-syntax-highlighting)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

    if [ -f "$syntax_path" ]; then
        # shellcheck disable=SC1090
        source "$syntax_path"
    fi
fi

# ==========================================
# 🖼️ STARTUP EYE CANDY
# ==========================================

function generate_quote() {
    if [[ "$LINES" -lt 60 ]]; then
        if [[ "$LINES" -ge 30 ]]; then
            local small_animals=( alpaca bong bud-frogs bunny cower default elephant elephant-in-snake eyes flaming-sheep head-in hellokitty kitty koala llama luke-koala meow moofasa moose mutilated sheep skeleton small supermilker sus three-eyes tux udder vader vader-koala www )
            local random_cow=${small_animals[$RANDOM % ${#small_animals[@]} + 1]}
            fortune -s | cowsay -f "$random_cow" 2>/dev/null | lolcrab
        elif [[ "$LINES" -ge 20 ]]; then
            local very_small_animals=( bunny default hellokitty mutilated small supermilker three-eyes www )
            local random_cow=${very_small_animals[$RANDOM % ${#very_small_animals[@]} + 1]}
            fortune -s | cowsay -f "$random_cow" 2>/dev/null | lolcrab
        else
            # Not enough room for a cow, just text
            fortune -s | lolcrab
        fi
    else
        fortune | cowsay -r | lolcrab
    fi
}

# function print_banner() {
#     if [[ "$LINES" -ge "$BANNER_HEIGHT_THRESHOLD" ]]; then
#       fastfetch
#       echo ""
#     fi
#     generate_quote
# }

# # Run on startup
# print_banner

# Override clear, but only where the cow pipeline exists. Without the guard a
# fresh machine turns every `clear` into three command-not-found errors.
if command -v fortune >/dev/null 2>&1 &&
	command -v cowsay >/dev/null 2>&1 &&
	command -v lolcrab >/dev/null 2>&1; then
	alias clear='clear && generate_quote'
fi

# rustup (Homebrew, keg-only) and cargo-installed tools
export PATH="/opt/homebrew/opt/rustup/bin:$HOME/.cargo/bin:$PATH"
export LANG=en_US.UTF-8
