#!/usr/bin/env bash

set -euo pipefail

echo "🔧 Applying macOS Mission Control and Spaces preferences..."

echo "➡️  Enabling grouping of windows by application in Mission Control..."
defaults write com.apple.dock expose-group-apps -bool true

echo "➡️  Enabling Spaces to span across multiple displays..."
defaults write com.apple.spaces spans-displays -bool true

echo "🔄 Restarting Dock to apply changes..."
# killall exits non-zero when the process isn't running, which set -e would treat
# as a setup failure.
killall Dock || true
killall SystemUIServer || true

echo "ℹ️  Please log out and log back in for the Spaces setting to fully take effect."
