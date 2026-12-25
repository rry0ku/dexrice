#!/bin/bash
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:$PATH"

for app in vesktop equibop discord discord-canary discord-ptb webcord legcord armcord dorion; do
  if command -v "$app" >/dev/null 2>&1; then
    exec "$app" "$@"
  fi
done

notify-send "No Discord client found" "Install Vesktop, Equibop, Discord, WebCord, or Legcord."
