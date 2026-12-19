#!/bin/zsh

# Antigravity's agent reads the terminal as text: a plain prompt and no hooks,
# whose escape codes it cannot parse.
if [[ -n "$ANTIGRAVITY_AGENT" ]]; then
    export PS1='$ '
    unset -f precmd precmd_functions chpwd chpwd_functions 2>/dev/null || true
    precmd_functions=()
    chpwd_functions=()

    return
fi

typeset -U fpath FPATH
fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)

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

[ -f "$HOME/.env_power.zsh" ] && source "$HOME/.env_power.zsh"

autoload -U add-zsh-hook
load-nvmrc() {
  if [[ -f .nvmrc && -r .nvmrc ]]; then
    nvm use
  fi
}
add-zsh-hook chpwd load-nvmrc
load-nvmrc

# ssh: hand remote hosts a TERM they are guaranteed to have terminfo for.
# Ghostty keeps its xterm-ghostty entry inside the app bundle, so a host that has
# never seen Ghostty would otherwise report an unknown terminal type.
ssh() {
  TERM=xterm-256color command ssh "$@"
}

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh --cmd cd)"
fi

if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
  bindkey '^Z' fzf-cd-widget
fi

if command -v direnv >/dev/null 2>&1; then
    eval "$(direnv hook zsh)"
fi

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

export HOMEBREW_NO_ENV_HINTS=1

# TERM is left to Ghostty: its xterm-ghostty terminfo adds curly and coloured
# underlines that xterm-256color lacks (remote hosts get the ssh wrapper above).
export CLICOLOR=1
alias grep='grep --color=auto'

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

syntax_path="$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
[[ -f $syntax_path ]] && source "$syntax_path"
unset syntax_path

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
            fortune -s | lolcrab
        fi
    else
        fortune | cowsay -r | lolcrab
    fi
}

# Override clear, but only where the cow pipeline exists. Without the guard a
# fresh machine turns every `clear` into three command-not-found errors.
if command -v fortune >/dev/null 2>&1 &&
	command -v cowsay >/dev/null 2>&1 &&
	command -v lolcrab >/dev/null 2>&1; then
	alias clear='clear && generate_quote'
fi
