#!/usr/bin/env bash

set -euo pipefail

REPO_URL="https://github.com/rry0ku/dexrice.git"
REPO_DIR="${DEXRICE_DIR:-$HOME/dexrice}"

# Self-bootstrap when piped via: curl -fsSL https://raw.githubusercontent.com/rry0ku/dexrice/main/install.sh | bash
if [[ -z "${BASH_SOURCE[0]:-}" || ! -d "$(cd -- "$(dirname -- "${BASH_SOURCE[0]:-.}")" 2>/dev/null && pwd)/hypr" ]]; then
  if [[ $EUID -eq 0 ]]; then
    printf "Do not run this script as root.\n" >&2
    exit 1
  fi
  if ! command -v git >/dev/null 2>&1; then
    printf "Installing git...\n"
    sudo pacman -Syu --needed --noconfirm git
  fi
  if [[ -d "$REPO_DIR/.git" ]]; then
    printf "Updating existing repo at %s...\n" "$REPO_DIR"
    git -C "$REPO_DIR" pull --ff-only || true
  else
    printf "Cloning dexrice into %s...\n" "$REPO_DIR"
    git clone --depth 1 "$REPO_URL" "$REPO_DIR"
  fi
  if { : </dev/tty; } 2>/dev/null; then
    exec bash "$REPO_DIR/install.sh" "$@" </dev/tty
  else
    exec bash "$REPO_DIR/install.sh" "$@"
  fi
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
USER="${USER:-$(id -un)}"

if [[ -t 1 ]]; then
  C_RESET='\033[0m'
  C_BOLD='\033[1m'
  C_DIM='\033[2m'
  C_CYAN='\033[1;36m'
  C_BLUE='\033[1;34m'
  C_GREEN='\033[1;32m'
  C_YELLOW='\033[1;33m'
  C_MAGENTA='\033[1;35m'
  C_RED='\033[1;31m'
else
  C_RESET='' C_BOLD='' C_DIM='' C_CYAN='' C_BLUE='' C_GREEN='' C_YELLOW='' C_MAGENTA='' C_RED=''
fi

info() { printf "  ${C_BLUE}●${C_RESET} %b\n" "$*"; }
ok() { printf "  ${C_GREEN}✔${C_RESET} %b\n" "$*"; }
warn() { printf "  ${C_YELLOW}▲${C_RESET} %b\n" "$*" >&2; }
err() { printf "  ${C_RED}✖${C_RESET} %b\n" "$*" >&2; }
dim() { printf "  ${C_DIM}%b${C_RESET}\n" "$*"; }

hr() {
  printf "${C_DIM}──────────────────────────────────────────────────────────────${C_RESET}\n"
}

banner() {
  printf "\n"
  printf "${C_CYAN}┌──────────────────────────────────────────────────────────────┐${C_RESET}\n"
  printf "${C_CYAN}│${C_RESET}  ${C_BOLD}dexrice${C_RESET} ${C_DIM}— Hyprland (Lua) + Dank Material Shell Installer${C_RESET}    ${C_CYAN}│${C_RESET}\n"
  printf "${C_CYAN}└──────────────────────────────────────────────────────────────┘${C_RESET}\n"
  printf "\n"
}

step_header() {
  local step_num="$1"
  local step_total="$2"
  local title="$3"
  printf "\n${C_MAGENTA}[%s/%s]${C_RESET} ${C_BOLD}%s${C_RESET}\n" "$step_num" "$step_total" "$title"
  hr
}

ask_yes_no() {
  local prompt="$1"
  local default="${2:-y}"
  local hint="[Y/n]"
  [[ "$default" == "n" ]] && hint="[y/N]"

  if $NOCONFIRM; then
    [[ "$default" == "y" ]] && return 0 || return 1
  fi

  local reply
  while true; do
    printf "  ${C_CYAN}?${C_RESET} %s ${C_DIM}%s${C_RESET}: " "$prompt" "$hint"
    read -r reply || return 1
    reply="${reply:-$default}"
    case "${reply,,}" in
    y | yes) return 0 ;;
    n | no) return 1 ;;
    *) warn "Please answer y or n." ;;
    esac
  done
}

DRY_RUN=false
NOCONFIRM=false
SKIP_PACKAGES=false
SKIP_CONFIGS=false
SKIP_SERVICES=false
SKIP_SDDM=false

USE_WAYLAND=true
USE_MEDIA=true
USE_SYSTEM=true
USE_CLI=true
USE_DESKTOP=true
USE_FONTS=true

usage() {
  cat <<'EOF'
Usage: ./install.sh [OPTIONS]

CLI installer for dexrice (Hyprland + Dank Material Shell on Arch Linux).

Options:
  -y, --noconfirm      Non-interactive full setup (passes --noconfirm to pacman)
  -n, --dry-run        Preview what would be installed/copied without making changes
      --configs-only   Copy dotfiles only (skip package installation)
      --packages-only  Install packages only (alias for --skip-configs)
      --skip-configs   Install packages only (skip copying dotfiles)
      --skip-services  Do not enable/restart user systemd services
      --no-sddm        Skip installing the bundled 'sword' SDDM theme

Package Group Flags:
      --no-wayland     Skip Wayland / Hyprland, DMS (dux-shell), portals, screenshots & clipboard packages
      --no-media       Skip Audio, PipeWire & GStreamer packages
      --no-system      Skip XDG plumbing, SDDM, Qt6, auth, Bluetooth, power & filesystem packages
      --no-cli         Skip Terminal, Fish, Starship, Neovim & CLI tool packages
      --no-desktop     Skip Nautilus, archives, GVFS, Firefox, LibreOffice & Wireshark packages
      --no-fonts       Skip font packages

  -h, --help           Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
  -y | --noconfirm) NOCONFIRM=true ;;
  -n | --dry-run) DRY_RUN=true ;;
  --configs-only) SKIP_PACKAGES=true ;;
  --packages-only) SKIP_CONFIGS=true ;;
  --skip-configs) SKIP_CONFIGS=true ;;
  --skip-services) SKIP_SERVICES=true ;;
  --no-sddm) SKIP_SDDM=true ;;
  --no-wayland) USE_WAYLAND=false ;;
  --no-media) USE_MEDIA=false ;;
  --no-system) USE_SYSTEM=false ;;
  --no-cli) USE_CLI=false ;;
  --no-desktop) USE_DESKTOP=false ;;
  --no-fonts) USE_FONTS=false ;;
  -h | --help)
    usage; exit 0
    ;;
  *)
    err "Unknown option: $1"
    usage; exit 1
    ;;
  esac
  shift
done

if [[ $EUID -eq 0 ]]; then
  err "Do not run this script as root. It will invoke sudo when needed."
  exit 1
fi

if ! $SKIP_PACKAGES && ! command -v pacman >/dev/null 2>&1; then
  err "pacman not found. This script is intended for Arch Linux / Arch-based distros."
  exit 1
fi

# Authenticate sudo once up front and keep it alive, so long package installs
# never leave a later sudo step (SDDM, usermod) waiting on a password prompt.
if ! $DRY_RUN && { ! $SKIP_PACKAGES || ! $SKIP_SDDM; }; then
  if sudo -v; then
    (
      while true; do
        sudo -n true 2>/dev/null || exit 0
        sleep 50
        kill -0 "$$" 2>/dev/null || exit 0
      done
    ) &
    SUDO_KEEPALIVE_PID=$!
    trap 'kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true' EXIT
  else
    err "sudo authentication failed."
    exit 1
  fi
fi

PKGS_WAYLAND=(
  hyprland
  dux-shell
  xorg-xwayland
  hypridle
  hyprpicker
  hyprshot
  xdg-desktop-portal
  xdg-desktop-portal-hyprland
  xdg-desktop-portal-gtk
  grim # Required for xdg-desktop-portal-hyprland screenshots
  slurp
  wl-clipboard
  wl-clip-persist # Keeps Wayland clipboard alive after closing the source app
  cliphist
  flameshot
  satty
  swappy
)

PKGS_MEDIA=(
  pipewire
  pipewire-alsa
  pipewire-pulse
  pipewire-jack
  wireplumber
  pavucontrol
  playerctl
  gstreamer
  gst-plugins-base
  gst-plugins-good # Provides autoaudiosink; prevents WebKitGTK/Tauri crashes
  gst-plugins-bad
  gst-plugins-ugly
  gst-libav
  gst-plugin-pipewire
  ffmpeg
  mpv
)

PKGS_SYSTEM=(
  xdg-user-dirs
  xdg-utils
  desktop-file-utils
  shared-mime-info
  libnotify
  polkit-gnome
  gnome-keyring
  libsecret
  brightnessctl
  network-manager-applet
  bluez
  bluez-utils
  blueman
  upower
  power-profiles-daemon
  sof-firmware
  udiskie
  ntfs-3g
  exfatprogs
  dosfstools
  qt5-wayland
  qt6-wayland
  qt6-declarative
  qt6-5compat
  qt6-multimedia
  qt6-multimedia-ffmpeg
  sddm
  kvantum
)

PKGS_CLI=(
  kitty
  fish
  starship
  tmux
  neovim
  eza
  bat
  ripgrep
  fd
  fzf
  zoxide
  jq
  btop
  cava
  cmatrix
  fastfetch
  matugen
  git
  github-cli
  curl
  wget
  unzip
  7zip
  tar
  rsync
  base-devel
  pacman-contrib
  openssh
  usbutils
  pciutils
  lsof
  man-db
  man-pages
)

PKGS_DESKTOP=(
  nautilus
  file-roller
  gvfs
  gvfs-mtp
  gvfs-smb
  nwg-look
  firefox
  libreoffice-fresh
  wireshark-qt
)

PKGS_FONTS=(
  ttf-jetbrains-mono-nerd
  noto-fonts
  noto-fonts-cjk
  noto-fonts-emoji
  otf-font-awesome
)

banner

ALL_PKGS=()
$USE_WAYLAND && ALL_PKGS+=("${PKGS_WAYLAND[@]}")
$USE_MEDIA && ALL_PKGS+=("${PKGS_MEDIA[@]}")
$USE_SYSTEM && ALL_PKGS+=("${PKGS_SYSTEM[@]}")
$USE_CLI && ALL_PKGS+=("${PKGS_CLI[@]}")
$USE_DESKTOP && ALL_PKGS+=("${PKGS_DESKTOP[@]}")
$USE_FONTS && ALL_PKGS+=("${PKGS_FONTS[@]}")
if ((${#ALL_PKGS[@]} == 0)); then
  SKIP_PACKAGES=true
fi

ALREADY_INSTALLED=0
INSTALLED_COUNT=0
COPIED_COUNT=0
BACKUP_DIR=""
BACKUP_CREATED=false

step_header 1 3 "Packages"

if $SKIP_PACKAGES; then
  dim "Skipped package installation."
else
  declare -A INSTALLED=()
  while IFS= read -r p; do
    INSTALLED["$p"]=1
  done < <(pacman -Qq)

  declare -A AVAILABLE=()
  while IFS= read -r p; do
    AVAILABLE["$p"]=1
  done < <(pacman -Ssq 2>/dev/null || true)

  if ((${#AVAILABLE[@]} == 0)) && ! $DRY_RUN; then
    info "Pacman sync database is empty — syncing databases first..."
    sudo pacman -Sy
    while IFS= read -r p; do
      AVAILABLE["$p"]=1
    done < <(pacman -Ssq 2>/dev/null || true)
  fi

  TO_INSTALL=()
  UNAVAILABLE=()

  for pkg in "${ALL_PKGS[@]}"; do
    if [[ -n "${INSTALLED[$pkg]:-}" ]]; then
      ((ALREADY_INSTALLED += 1))
    elif [[ -n "${AVAILABLE[$pkg]:-}" ]]; then
      TO_INSTALL+=("$pkg")
    else
      UNAVAILABLE+=("$pkg")
    fi
  done

  info "Already installed: ${C_GREEN}${ALREADY_INSTALLED}${C_RESET}"
  info "To install:        ${C_CYAN}${#TO_INSTALL[@]}${C_RESET}"

  if ((${#UNAVAILABLE[@]} > 0)); then
    warn "Not in enabled repos (skipping): ${UNAVAILABLE[*]}"
  fi

  if ((${#TO_INSTALL[@]} == 0)); then
    ok "All selected packages are already installed."
  else
    printf "\n"
    dim "Packages to install:"
    {
      printf '%s  ' "${TO_INSTALL[@]}"
      printf '\n'
    } | fold -s -w 58 | sed "s/^/    /" | while IFS= read -r line; do
      printf "${C_DIM}%s${C_RESET}\n" "$line"
    done
    printf "\n"

    if $DRY_RUN; then
      info "[dry-run] Would run system update and install ${#TO_INSTALL[@]} package(s)."
    elif ask_yes_no "Install these ${#TO_INSTALL[@]} package(s) now?" "y"; then
      PACMAN_ARGS=(-S --needed)
      if $NOCONFIRM; then
        # --ask 4 auto-answers "yes" to "Remove <pkg>? [y/N]" conflict prompts
        # (e.g. jack2 vs pipewire-jack), which --noconfirm alone answers "no".
        PACMAN_ARGS+=(--noconfirm --ask 4)
      fi

      info "Updating system packages first..."
      if $NOCONFIRM; then
        UPDATE_CMD=(sudo pacman -Syu --noconfirm --ask 4)
      else
        UPDATE_CMD=(sudo pacman -Syu)
      fi
      if ! "${UPDATE_CMD[@]}"; then
        err "System update failed (check your network/mirrors). Aborting to avoid a partial upgrade."
        exit 1
      fi

      if sudo pacman "${PACMAN_ARGS[@]}" "${TO_INSTALL[@]}"; then
        INSTALLED_COUNT=${#TO_INSTALL[@]}
        ok "Installed ${INSTALLED_COUNT} package(s)."
      else
        warn "pacman reported errors — some packages may not be installed. Continuing with the rest of the setup."
      fi
    else
      warn "Skipped package installation."
    fi
  fi

  if ! $DRY_RUN && getent group wireshark >/dev/null 2>&1 && ! id -nG "$USER" | grep -qw wireshark; then
    sudo usermod -aG wireshark "$USER" &&
      ok "Added $USER to the wireshark group." ||
      warn "Could not add $USER to the wireshark group."
  fi
fi

step_header 2 3 "Dotfiles (excluding personal/)"

if $SKIP_CONFIGS; then
  dim "Skipped config deployment."
else
  CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
  DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
  BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

  backup_if_exists() {
    local target="$1"
    if [[ -e "$target" || -L "$target" ]]; then
      local rel="${target#"$HOME"/}"
      if $DRY_RUN; then
        dim "[dry-run] backup  $target -> $BACKUP_DIR/$rel"
      else
        mkdir -p "$(dirname "$BACKUP_DIR/$rel")"
        mv "$target" "$BACKUP_DIR/$rel"
        BACKUP_CREATED=true
      fi
    fi
  }

  deploy_item() {
    local src="$1"
    local dst="$2"
    [[ -e "$src" ]] || return 0
    backup_if_exists "$dst"
    if $DRY_RUN; then
      info "[dry-run] copy    $(basename "$src") -> $dst"
    else
      mkdir -p "$(dirname "$dst")"
      cp -a "$src" "$dst"
      ((COPIED_COUNT += 1))
      ok "Copied $(basename "$src") -> $dst"
    fi
  }

  PROCEED_CONFIGS=true
  if ! $DRY_RUN && ! $NOCONFIRM; then
    info "Existing files will be backed up to: ${C_DIM}${BACKUP_DIR}${C_RESET}"
    ask_yes_no "Copy dexrice configs into ~/.config now?" "y" || PROCEED_CONFIGS=false
  fi

  if $PROCEED_CONFIGS; then
    CONFIG_DIRS=(
      fastfetch
      btop
      cava
      fish
      hypr
      kitty
      matugen
      nvim
      pipewire
      vesktop
      wezterm
    )

    for dir in "${CONFIG_DIRS[@]}"; do
      deploy_item "$SCRIPT_DIR/$dir" "$CONFIG_HOME/$dir"
    done

    deploy_item "$SCRIPT_DIR/starship.toml" "$CONFIG_HOME/starship.toml"
    deploy_item "$SCRIPT_DIR/vscodium/settings.json" "$CONFIG_HOME/VSCodium/User/settings.json"
    deploy_item "$SCRIPT_DIR/.bashrc" "$HOME/.bashrc"

    if [[ -d "$SCRIPT_DIR/icons" ]]; then
      for theme in "$SCRIPT_DIR/icons"/*; do
        [[ -e "$theme" ]] || continue
        deploy_item "$theme" "$DATA_HOME/icons/$(basename "$theme")"
      done
    fi

    if [[ -d "$SCRIPT_DIR/backgrounds" ]]; then
      deploy_item "$SCRIPT_DIR/backgrounds" "$HOME/Pictures/Wallpapers"
    fi

    if [[ -d "$SCRIPT_DIR/firefox" ]]; then
      find_ff_profile() {
        for ff_base in "$CONFIG_HOME/mozilla/firefox" "$HOME/.mozilla/firefox"; do
          for cand in "$ff_base"/*.default-release "$ff_base"/*.default; do
            if [[ -d "$cand" ]]; then
              printf '%s\n' "$cand"
              return 0
            fi
          done
        done
        return 1
      }

      FF_PROFILE="$(find_ff_profile || true)"
      if [[ -z "$FF_PROFILE" ]] && ! $DRY_RUN && command -v firefox >/dev/null 2>&1; then
        info "Initializing default Firefox profile headlessly..."
        timeout 20 firefox --headless --first-startup >/dev/null 2>&1 || true
        FF_PROFILE="$(find_ff_profile || true)"
      fi

      if [[ -n "$FF_PROFILE" ]]; then
        deploy_item "$SCRIPT_DIR/firefox/user.js" "$FF_PROFILE/user.js"
        deploy_item "$SCRIPT_DIR/firefox/chrome" "$FF_PROFILE/chrome"
      elif $DRY_RUN; then
        info "[dry-run] Would initialize Firefox profile and copy firefox/user.js + firefox/chrome"
      else
        warn "No Firefox profile found — launch Firefox once, then re-run with --configs-only to apply firefox/ theme."
      fi
    fi

    if [[ -f "$SCRIPT_DIR/dms/dms-settings.tar.gz" ]]; then
      if command -v dms >/dev/null 2>&1; then
        if $DRY_RUN; then
          info "[dry-run] restore DMS settings from dms/dms-settings.tar.gz"
        else
          dms backup restore "$SCRIPT_DIR/dms/dms-settings.tar.gz" &&
            ok "Restored DMS settings backup." ||
            warn "Could not restore DMS settings automatically."
        fi
      else
        warn "dms not installed — skipping dms-settings.tar.gz restore."
      fi
    fi
  else
    warn "Skipped config deployment."
  fi
fi

step_header 3 3 "Services & Portals"

if $SKIP_SERVICES || $DRY_RUN; then
  dim "Skipped service setup."
else
  if command -v xdg-user-dirs-update >/dev/null 2>&1; then
    xdg-user-dirs-update
    ok "Updated XDG user directories."
  fi

  if systemctl --user list-units >/dev/null 2>&1; then
    for svc in pipewire.service pipewire-pulse.service wireplumber.service; do
      if systemctl --user list-unit-files "$svc" >/dev/null 2>&1; then
        systemctl --user enable --now "$svc" >/dev/null 2>&1 || warn "Could not enable $svc"
      fi
    done
    ok "PipeWire / WirePlumber user services enabled."

    if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
      systemctl --user restart xdg-desktop-portal-hyprland.service xdg-desktop-portal.service >/dev/null 2>&1 &&
        ok "Restarted xdg-desktop-portal services." ||
        warn "Could not restart portals (will start on next login)."
    fi
  else
    warn "No active systemd user session — skipping user service activation."
  fi
fi

if $SKIP_SDDM; then
  dim "Skipped SDDM theme setup."
elif [[ ! -d "$SCRIPT_DIR/sddm/sword" ]]; then
  warn "sddm/sword not found in dexrice — skipping SDDM theme setup."
elif $DRY_RUN; then
  info "[dry-run] Would copy sddm/sword -> /usr/share/sddm/themes/sword and enable sddm"
else
  info "Installing 'sword' SDDM theme..."
  sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
  sudo rm -rf /usr/share/sddm/themes/sword
  sudo cp -r "$SCRIPT_DIR/sddm/sword" /usr/share/sddm/themes/sword
  printf "[Theme]\nCurrent=sword\n" | sudo tee /etc/sddm.conf.d/theme.conf >/dev/null
  sudo systemctl enable --force sddm.service >/dev/null 2>&1 ||
    warn "Could not enable sddm.service — run: sudo systemctl enable --force sddm"
  ok "Installed and enabled 'sword' SDDM theme."
fi

printf "\n"
printf "${C_GREEN}┌──────────────────────────────────────────────────────────────┐${C_RESET}\n"
if $DRY_RUN; then
  printf "${C_GREEN}│${C_RESET}  ${C_BOLD}Dry Run Complete${C_RESET} ${C_DIM}(no changes were made)${C_RESET}                     ${C_GREEN}│${C_RESET}\n"
else
  printf "${C_GREEN}│${C_RESET}  ${C_BOLD}Setup Complete!${C_RESET}                                             ${C_GREEN}│${C_RESET}\n"
fi
printf "${C_GREEN}└──────────────────────────────────────────────────────────────┘${C_RESET}\n"

if ! $DRY_RUN; then
  printf "\n"
  info "Packages installed: ${C_BOLD}${INSTALLED_COUNT}${C_RESET} ${C_DIM}(${ALREADY_INSTALLED} already present)${C_RESET}"
  info "Config items copied: ${C_BOLD}${COPIED_COUNT}${C_RESET}"
  if $BACKUP_CREATED; then
    info "Backup saved to:    ${C_YELLOW}${BACKUP_DIR}${C_RESET}"
  fi
  printf "\n"
  dim "Tip: Run 'hyprctl reload' (or log out & back in) to apply all changes."
fi
printf "\n"
