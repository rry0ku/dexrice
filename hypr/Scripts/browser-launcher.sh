#!/bin/bash
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:$PATH"

PRIVATE=0
if [ "$1" = "private" ]; then
  PRIVATE=1
  shift
fi

for b in firefox helium brave-origin brave zen-browser vivaldi librewolf; do
  if command -v "$b" >/dev/null 2>&1; then
    if [ "$PRIVATE" = 1 ]; then
      case "$b" in
      firefox | zen-browser | librewolf) exec "$b" --private-window "$@" ;;
      *) exec "$b" --incognito "$@" ;;
      esac
    fi
    exec "$b" "$@"
  fi
done

notify-send "No browser found" "Install Brave, Firefox, Zen Browser, Vivaldi, or LibreWolf."
