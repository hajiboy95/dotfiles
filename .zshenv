#!/bin/zsh
# Read by every zsh, interactive or not: keep it to environment only.

# Set before /etc/zprofile, which gives an unset LANG C.UTF-8.
export LANG=en_US.UTF-8

typeset -U path PATH
# Login shells read .zprofile themselves, after /etc/zprofile's path_helper.
if [[ ! -o login && -r ${ZDOTDIR:-$HOME}/.zprofile ]]; then
  source "${ZDOTDIR:-$HOME}/.zprofile"
fi

if [[ -n "$ANTIGRAVITY_AGENT" && -f "$HOME/.env_power.zsh" ]]; then
  source "$HOME/.env_power.zsh"
fi
