#!/usr/bin/env bash

set -euo pipefail

# Keep in step with sketchybarrc's auto-rebuild. The fork carries
# FelixKratz/SbarLua#62; switch both back to upstream once it lands.
SBARLUA_REPO="https://github.com/hajiboy95/SbarLua.git"
SBARLUA_REF="fix/reentrant-transactions"

SBAR_LUA_DIR="$HOME/.local/share/sketchybar_lua"
if [ ! -d "$SBAR_LUA_DIR" ]; then
  echo "🎨 Installing SbarLua module..."
  rm -rf /tmp/SbarLua
  if (git clone "$SBARLUA_REPO" /tmp/SbarLua && \
      cd /tmp/SbarLua/ && \
      git checkout "$SBARLUA_REF" && \
      make install && \
      rm -rf /tmp/SbarLua/); then
      echo "✅ SbarLua installed successfully."
  else
      echo "❌ Failed to install SbarLua."
  fi
else
  echo "✔️ SbarLua already installed."
fi

if [ -x "$HOME/.local/bin/kiwidesk" ] || command -v kiwidesk &>/dev/null; then
  echo "✔️ KiwiDesk binary found."
else
  echo "⚠️ No kiwidesk binary on this machine. The bar's KiwiDesk sync stays"
  echo "   off until the KiwiDesk cask is installed."
fi
