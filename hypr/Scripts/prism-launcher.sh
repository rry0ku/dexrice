#!/bin/bash
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:$PATH"

cfg="$HOME/.local/share/PrismLauncher/prismlauncher.cfg"
if [ -f "$cfg" ] && grep -q '^Language=$' "$cfg"; then
  sed -i 's/^Language=$/Language=en_US/' "$cfg"
fi

if command -v prismlauncher >/dev/null 2>&1; then
  exec prismlauncher "$@"
fi

for appimage in "$HOME/Applications/PrismLauncher"*.AppImage; do
  if [ -x "$appimage" ]; then
    exec "$appimage" "$@"
  fi
done

if command -v flatpak >/dev/null 2>&1 && flatpak info org.prismlauncher.PrismLauncher >/dev/null 2>&1; then
  exec flatpak run org.prismlauncher.PrismLauncher "$@"
fi

notify-send "Prism Launcher not found" "Install prismlauncher or place PrismLauncher.AppImage in ~/Applications."
