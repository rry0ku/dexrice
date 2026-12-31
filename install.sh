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
    if ! command -v sudo >/dev/null 2>&1; then
      printf "sudo not found. Install git and sudo manually, then re-run.\n" >&2
      exit 1
    fi
    printf "Installing git...\n"
    sudo pacman -Syu --needed --noconfirm --ask 4 git || {
      printf "Could not install git. Install it manually and re-run.\n" >&2
      exit 1
    }
  fi
  if [[ -d "$REPO_DIR/.git" ]]; then
    printf "Updating existing repo at %s...\n" "$REPO_DIR"
    git -C "$REPO_DIR" pull --ff-only || true
  elif [[ -n "$(ls -A "$REPO_DIR" 2>/dev/null)" ]]; then
    printf "%s exists and is not a dexrice git repo. Move it, or set DEXRICE_DIR to another path.\n" "$REPO_DIR" >&2
    exit 1
  else
    printf "Cloning dexrice into %s...\n" "$REPO_DIR"
    git clone --depth 1 "$REPO_URL" "$REPO_DIR" || {
      printf "Could not clone %s (check your network).\n" "$REPO_URL" >&2
      exit 1
    }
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
      --no-desktop     Skip Luciole, archives, GVFS, LibreWolf, Firefox, LibreOffice & Wireshark packages
      --no-fonts       Skip font packages

  -h, --help           Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
  -y | --yes | --noconfirm) NOCONFIRM=true ;;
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
  imagemagick
  img2pdf
  pandoc-cli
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
  luciole
  file-roller
  gvfs
  gvfs-mtp
  gvfs-smb
  nwg-look
  librewolf
  firefox
  zed
  libreoffice-fresh
  wireshark-qt
  prismlauncher
)

PKGS_FONTS=(
  ttf-jetbrains-mono-nerd
  noto-fonts
  noto-fonts-cjk
  noto-fonts-emoji
  otf-font-awesome
)

# Wait for another package manager (PackageKit, pamac, a running pacman) to release
# the database lock; remove the lock only if it is stale (no process holds it).
wait_for_pacman_lock() {
  local waited=0
  while [[ -e /var/lib/pacman/db.lck ]] && pgrep -x 'pacman|pamac|pamac-daemon|packagekitd' >/dev/null 2>&1; do
    if ((waited == 0)); then
      warn "Another package manager is running — waiting for it to finish..."
    fi
    sleep 3
    waited=$((waited + 3))
    if ((waited >= 180)); then
      warn "Package database still locked after 3 minutes."
      break
    fi
  done
  if [[ -e /var/lib/pacman/db.lck ]] && ! pgrep -x 'pacman|pamac|pamac-daemon|packagekitd' >/dev/null 2>&1; then
    warn "Removing stale pacman lock (/var/lib/pacman/db.lck)."
    sudo rm -f /var/lib/pacman/db.lck || true
  fi
  return 0
}

# Full system update. On failure (commonly an out-of-date keyring on an old ISO),
# refresh the keyrings and retry once.
system_update() {
  local args=(-Syu)
  if $NOCONFIRM; then
    args+=(--noconfirm --ask 4)
  fi
  wait_for_pacman_lock
  if sudo pacman "${args[@]}"; then
    return 0
  fi
  warn "System update failed — refreshing keyrings and retrying once..."
  local keyrings=(archlinux-keyring)
  if pacman -Qq cachyos-keyring >/dev/null 2>&1; then
    keyrings+=(cachyos-keyring)
  fi
  wait_for_pacman_lock
  sudo pacman -Sy --needed --noconfirm "${keyrings[@]}" || true
  wait_for_pacman_lock
  sudo pacman "${args[@]}"
}

# Install packages in one transaction; if that fails, retry one by one so a single
# bad or conflicting package cannot block everything else. Always returns 0.
install_packages() {
  if (($# == 0)); then
    return 0
  fi
  local args=(-S --needed)
  if $NOCONFIRM; then
    args+=(--noconfirm --ask 4)
  fi
  wait_for_pacman_lock
  if sudo pacman "${args[@]}" "$@"; then
    INSTALLED_COUNT=$((INSTALLED_COUNT + $#))
    return 0
  fi
  warn "Bulk install failed — retrying package by package..."
  local p failed=()
  for p in "$@"; do
    wait_for_pacman_lock
    if sudo pacman "${args[@]}" "$p"; then
      INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
    else
      failed+=("$p")
    fi
  done
  if ((${#failed[@]} > 0)); then
    warn "Could not install: ${failed[*]}"
  fi
  return 0
}

ALL_PKGS=()
if $USE_WAYLAND; then ALL_PKGS+=("${PKGS_WAYLAND[@]}"); fi
if $USE_MEDIA; then ALL_PKGS+=("${PKGS_MEDIA[@]}"); fi
if $USE_SYSTEM; then ALL_PKGS+=("${PKGS_SYSTEM[@]}"); fi
if $USE_CLI; then ALL_PKGS+=("${PKGS_CLI[@]}"); fi
if $USE_DESKTOP; then ALL_PKGS+=("${PKGS_DESKTOP[@]}"); fi
if $USE_FONTS; then ALL_PKGS+=("${PKGS_FONTS[@]}"); fi
if ((${#ALL_PKGS[@]} == 0)); then
  SKIP_PACKAGES=true
fi

# Authenticate sudo once up front and keep it alive, so long package installs
# never leave a later sudo step (SDDM, usermod) waiting on a password prompt.
if ! $DRY_RUN && { ! $SKIP_PACKAGES || ! $SKIP_SDDM; }; then
  if ! command -v sudo >/dev/null 2>&1; then
    err "sudo not found. Install sudo or run with --configs-only --no-sddm."
    exit 1
  fi
  if sudo -v; then
    (
      while true; do
        sudo -n true 2>/dev/null || exit 0
        sleep 50 &
        wait $! || exit 0
        kill -0 "$$" 2>/dev/null || exit 0
      done
    ) &
    SUDO_KEEPALIVE_PID=$!
    trap 'pkill -P "$SUDO_KEEPALIVE_PID" 2>/dev/null || true; kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true' EXIT
  else
    err "sudo authentication failed."
    exit 1
  fi
fi

banner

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
    [[ -n "$p" ]] && INSTALLED["$p"]=1
  done < <(pacman -Qq 2>/dev/null || true)

  declare -A AVAILABLE=()
  while IFS= read -r p; do
    [[ -n "$p" ]] && AVAILABLE["$p"]=1
  done < <(pacman -Ssq 2>/dev/null || true)

  if ((${#AVAILABLE[@]} == 0)) && ! $DRY_RUN; then
    info "Pacman sync database is empty — syncing databases first..."
    wait_for_pacman_lock
    sync_args=(-Sy)
    if $NOCONFIRM; then
      sync_args+=(--noconfirm)
    fi
    if ! sudo pacman "${sync_args[@]}"; then
      err "Failed to sync pacman databases (check your network/mirrors)."
      exit 1
    fi
    while IFS= read -r p; do
      [[ -n "$p" ]] && AVAILABLE["$p"]=1
    done < <(pacman -Ssq 2>/dev/null || true)
  fi

  TO_INSTALL=()
  UNAVAILABLE=()
  declare -A SEEN=()

  for pkg in "${ALL_PKGS[@]}"; do
    if [[ -n "${SEEN[$pkg]:-}" ]]; then
      continue
    fi
    SEEN["$pkg"]=1
    if [[ -n "${INSTALLED[$pkg]:-}" ]]; then
      ALREADY_INSTALLED=$((ALREADY_INSTALLED + 1))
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
      FREE_KB="$(df --output=avail -k / 2>/dev/null | tail -n 1 | tr -d ' ' || true)"
      if [[ "$FREE_KB" =~ ^[0-9]+$ ]] && ((FREE_KB < 10 * 1024 * 1024)); then
        warn "Less than 10 GiB free on / — the install (LibreOffice, fonts, DMS) may run out of space."
      fi

      info "Updating system packages first..."
      if ! system_update; then
        err "System update failed (check your network/mirrors). Aborting to avoid a partial upgrade."
        exit 1
      fi

      install_packages "${TO_INSTALL[@]}"
      if ((INSTALLED_COUNT > 0)); then
        ok "Installed ${INSTALLED_COUNT} package(s)."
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
      rel="${rel#/}"
      if $DRY_RUN; then
        dim "[dry-run] backup  $target -> $BACKUP_DIR/$rel"
      else
        if mkdir -p "$(dirname "$BACKUP_DIR/$rel")" && mv "$target" "$BACKUP_DIR/$rel"; then
          BACKUP_CREATED=true
        else
          return 1
        fi
      fi
    fi
    return 0
  }

  # Never aborts the script: a failure on one item is reported and skipped.
  deploy_item() {
    local src="$1"
    local dst="$2"
    [[ -e "$src" ]] || return 0
    if [[ "$(realpath -m "$src")" == "$(realpath -m "$dst")" ]]; then
      dim "Skipping $(basename "$src") (source and destination are identical)."
      return 0
    fi
    if ! backup_if_exists "$dst"; then
      warn "Could not back up $dst — skipping $(basename "$src")"
      return 0
    fi
    if $DRY_RUN; then
      info "[dry-run] copy    $(basename "$src") -> $dst"
    elif mkdir -p "$(dirname "$dst")" && cp -a "$src" "$dst"; then
      COPIED_COUNT=$((COPIED_COUNT + 1))
      ok "Copied $(basename "$src") -> $dst"
    else
      warn "Failed to copy $(basename "$src") -> $dst"
    fi
    return 0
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
      luciole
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

    # Merge (never replace) so wallpapers the user already has are kept in place.
    if [[ -d "$SCRIPT_DIR/backgrounds" ]]; then
      if $DRY_RUN; then
        info "[dry-run] merge   backgrounds -> $HOME/Pictures/Wallpapers (existing files kept)"
      elif mkdir -p "$HOME/Pictures/Wallpapers" && cp -a --update=none "$SCRIPT_DIR/backgrounds/." "$HOME/Pictures/Wallpapers/"; then
        COPIED_COUNT=$((COPIED_COUNT + 1))
        ok "Merged backgrounds -> $HOME/Pictures/Wallpapers"
      else
        warn "Could not copy wallpapers to $HOME/Pictures/Wallpapers"
      fi
    fi

    if [[ -d "$SCRIPT_DIR/firefox" ]]; then
      # Prefer the profile Firefox itself marks as default; fall back to a glob.
      find_ff_profile() {
        local base def cand
        for base in "$CONFIG_HOME/mozilla/firefox" "$HOME/.mozilla/firefox"; do
          [[ -d "$base" ]] || continue
          def=""
          if [[ -f "$base/installs.ini" ]]; then
            def="$(awk -F= '$1=="Default"{print $2; exit}' "$base/installs.ini" 2>/dev/null || true)"
          fi
          if [[ -z "$def" && -f "$base/profiles.ini" ]]; then
            def="$(awk -F= '/^\[Install/{f=1;next} /^\[/{f=0} f && $1=="Default"{print $2; exit}' "$base/profiles.ini" 2>/dev/null || true)"
          fi
          if [[ -n "$def" ]]; then
            [[ "$def" == /* ]] || def="$base/$def"
            if [[ -d "$def" ]]; then
              printf '%s\n' "$def"
              return 0
            fi
          fi
          for cand in "$base"/*.default-release "$base"/*.default; do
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
        timeout -k 5 20 firefox --headless --first-startup >/dev/null 2>&1 || true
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

    if [[ -d "$SCRIPT_DIR/librewolf" ]]; then
      # Prefer the profile LibreWolf itself marks as default; fall back to a glob.
      find_lw_profile() {
        local base def cand
        for base in "$CONFIG_HOME/librewolf/librewolf" "$HOME/.librewolf" "$CONFIG_HOME/librewolf"; do
          [[ -d "$base" ]] || continue
          def=""
          if [[ -f "$base/installs.ini" ]]; then
            def="$(awk -F= '$1=="Default"{print $2; exit}' "$base/installs.ini" 2>/dev/null || true)"
          fi
          if [[ -z "$def" && -f "$base/profiles.ini" ]]; then
            def="$(awk -F= '/^\[Install/{f=1;next} /^\[/{f=0} f && $1=="Default"{print $2; exit}' "$base/profiles.ini" 2>/dev/null || true)"
          fi
          if [[ -n "$def" ]]; then
            [[ "$def" == /* ]] || def="$base/$def"
            if [[ -d "$def" ]]; then
              printf '%s\n' "$def"
              return 0
            fi
          fi
          for cand in "$base"/*.default-release "$base"/*.default; do
            if [[ -d "$cand" ]]; then
              printf '%s\n' "$cand"
              return 0
            fi
          done
        done
        return 1
      }

      LW_PROFILE="$(find_lw_profile || true)"
      if [[ -z "$LW_PROFILE" ]] && ! $DRY_RUN && command -v librewolf >/dev/null 2>&1; then
        info "Initializing default LibreWolf profile headlessly..."
        librewolf --headless --first-startup >/dev/null 2>&1 &
        lw_pid=$!
        for _ in $(seq 1 30); do
          LW_PROFILE="$(find_lw_profile || true)"
          if [[ -n "$LW_PROFILE" && -f "$LW_PROFILE/prefs.js" ]]; then
            break
          fi
          kill -0 "$lw_pid" 2>/dev/null || break
          sleep 0.5
        done
        kill -TERM "$lw_pid" 2>/dev/null || true
        for _ in $(seq 1 10); do
          kill -0 "$lw_pid" 2>/dev/null || break
          sleep 0.3
        done
        kill -KILL "$lw_pid" 2>/dev/null || true
        wait "$lw_pid" 2>/dev/null || true
        LW_PROFILE="$(find_lw_profile || true)"
      fi

      if [[ -n "$LW_PROFILE" ]]; then
        deploy_item "$SCRIPT_DIR/librewolf/user.js" "$LW_PROFILE/user.js"
        deploy_item "$SCRIPT_DIR/librewolf/chrome" "$LW_PROFILE/chrome"
      elif $DRY_RUN; then
        info "[dry-run] Would initialize LibreWolf profile and copy librewolf/user.js + librewolf/chrome"
      else
        warn "No LibreWolf profile found — launch LibreWolf once, then re-run with --configs-only to apply librewolf/ theme."
      fi
    fi

    if [[ -f "$SCRIPT_DIR/dms/dms-settings.tar.gz" ]]; then
      if command -v dms >/dev/null 2>&1; then
        if $DRY_RUN; then
          info "[dry-run] restore DMS settings from dms/dms-settings.tar.gz"
        else
          timeout 120 dms backup restore "$SCRIPT_DIR/dms/dms-settings.tar.gz" </dev/null &&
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
    xdg-user-dirs-update && ok "Updated XDG user directories." ||
      warn "xdg-user-dirs-update failed (non-fatal)."
  fi

  if systemctl --user list-units >/dev/null 2>&1; then
    svc_enabled=0
    svc_failed=0
    for svc in pipewire.service pipewire-pulse.service wireplumber.service; do
      if systemctl --user list-unit-files "$svc" >/dev/null 2>&1; then
        if systemctl --user enable --now "$svc" >/dev/null 2>&1; then
          svc_enabled=$((svc_enabled + 1))
        else
          warn "Could not enable $svc"
          svc_failed=$((svc_failed + 1))
        fi
      fi
    done
    if ((svc_enabled > 0 && svc_failed == 0)); then
      ok "PipeWire / WirePlumber user services enabled."
    fi

    if [[ -n "${WAYLAND_DISPLAY:-}" ]] && systemctl --user list-unit-files xdg-desktop-portal-hyprland.service >/dev/null 2>&1; then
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
  install_sddm_theme() {
    sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d &&
      sudo rm -rf /usr/share/sddm/themes/sword &&
      sudo cp -r "$SCRIPT_DIR/sddm/sword" /usr/share/sddm/themes/sword &&
      sudo chmod -R a+rX,go-w /usr/share/sddm/themes/sword &&
      printf "[Theme]\nCurrent=sword\n" | sudo tee /etc/sddm.conf.d/theme.conf >/dev/null
  }
  if install_sddm_theme; then
    ok "Installed 'sword' SDDM theme."
    if systemctl cat sddm.service >/dev/null 2>&1; then
      sudo systemctl enable --force sddm.service >/dev/null 2>&1 &&
        ok "Enabled sddm.service." ||
        warn "Could not enable sddm.service — run: sudo systemctl enable --force sddm"
    else
      warn "sddm is not installed — theme copied, but sddm.service was not enabled."
    fi
  else
    warn "Could not install the 'sword' SDDM theme (see errors above)."
  fi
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
