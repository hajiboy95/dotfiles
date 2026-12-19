#!/bin/zsh
# nvm, loaded lazily: sourced by .zshrc, and eagerly by .zshenv for agent shells.

export NVM_DIR="$HOME/.nvm"

nvm_load() {
  # Drop the placeholders first, or the real commands would call back here.
  unset -f nvm node npm npx 2>/dev/null || true

  [ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && . "/opt/homebrew/opt/nvm/nvm.sh"

  [ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && . "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"

  # Always pick .nvmrc, else default: an inherited node on PATH may be stale.
  if [ -n "$(command -v nvm)" ]; then
    if [ -f .nvmrc ] && [ -r .nvmrc ]; then
      nvm use >/dev/null 2>&1 || nvm use default >/dev/null 2>&1 || true
    else
      nvm use default >/dev/null 2>&1 || true
    fi
  fi

  if [ $# -gt 0 ]; then
    "$@"
  fi
}

nvm() { nvm_load nvm "$@"; }
node() { nvm_load node "$@"; }
npm() { nvm_load npm "$@"; }
npx() { nvm_load npx "$@"; }

# Not exported on purpose: a subshell loads again for itself.
if [[ -z "$_ENV_POWER_LOADED" ]]; then
    _ENV_POWER_LOADED=1

    if [[ -n "$ANTIGRAVITY_AGENT" ]]; then
        nvm_load
    fi
fi
