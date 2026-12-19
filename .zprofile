#!/bin/zsh
# PATH for every zsh. Login shells read this after /etc/zprofile, whose
# path_helper would otherwise put /usr/bin (and its python3) ahead of Homebrew;
# .zshenv sources it for the rest.

# `brew shellenv`, written out: running brew costs ~50 ms per shell.
export HOMEBREW_PREFIX=/opt/homebrew
export HOMEBREW_CELLAR=/opt/homebrew/Cellar
export HOMEBREW_REPOSITORY=/opt/homebrew
export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"

# Highest priority first. rustup is keg-only, so it is not in /opt/homebrew/bin.
path=(
  /opt/homebrew/opt/rustup/bin
  "$HOME/.cargo/bin"
  "$HOME/.antigravity-ide/antigravity-ide/bin"
  "$HOME/.local/bin"
  "$HOME/flutter/bin"
  /usr/local/bin
  /opt/homebrew/bin
  /opt/homebrew/sbin
  $path
)

# Non-interactive shells never reach .zshrc's nvm hooks, so an inherited node
# would beat the project's .nvmrc. PATH arithmetic only: nvm.sh is too slow here.
_pin_node_from_nvmrc() {
  # NVM_BIN is only set by a real `nvm use`: an ancestor shell chose
  # deliberately, so keep its node in front of path_helper's reordering.
  [[ -n $NVM_BIN ]] && { path=( $NVM_BIN $path ); return; }

  local nvm_root="${NVM_DIR:-$HOME/.nvm}/versions/node"
  [[ -d $nvm_root ]] || return

  # Nearest .nvmrc walking up from $PWD, else the `default` alias.
  local dir=$PWD want=''
  while [[ -n $dir ]]; do
    [[ -r $dir/.nvmrc ]] && { want=$(<"$dir/.nvmrc"); break; }
    dir=${dir%/*}
  done
  [[ -z $want && -r ${NVM_DIR:-$HOME/.nvm}/alias/default ]] &&
    want=$(<"${NVM_DIR:-$HOME/.nvm}/alias/default")
  want=${${want//[[:space:]]/}#v}
  [[ -n $want ]] || return

  # Highest installed version matching the request: `24` -> v24.18.0. The `n`
  # glob qualifier sorts numerically, so v24.18.0 beats v24.9.0 (lexical would
  # pick the wrong one).
  local -a matches=( ${nvm_root}/v${want}*(Nn/) )
  (( $#matches )) || return
  local bin=${matches[-1]}/bin
  [[ -x $bin/node ]] || return

  # Drop any other nvm node bin so the pinned one cannot be shadowed.
  local -a keep=() p
  for p in $path; do
    [[ $p == ${nvm_root}/*/bin ]] || keep+=( $p )
  done
  path=( $bin $keep )
}
_pin_node_from_nvmrc
unfunction _pin_node_from_nvmrc
