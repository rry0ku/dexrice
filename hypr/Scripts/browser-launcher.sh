#!/bin/bash
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:$PATH"

for b in firefox brave-origin helium-browser brave zen-browser vivaldi librewolf; do
  if command -v "$b" >/dev/null 2>&1; then
    exec "$b" "$@"
    exit 0
  fi
done

# If nothing found
notify-send "No browser found" "Install Brave, Firefox, Zen Browser, Vivaldi, or LibreWolf."
