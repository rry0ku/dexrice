#!/usr/bin/env bash
# essentials.sh — Essential packages and post-install setup for a fresh
# Hyprland + Wayland Arch Linux (or Arch-based) installation.
#
# Usage:
#   ./essentials.sh                  # Interactive install
#   ./essentials.sh -y               # Non-interactive (--noconfirm)
#   ./essentials.sh --dry-run        # Preview what would be installed
#   ./essentials.sh --skip-services  # Skip systemd user service setup
#   ./essentials.sh -h | --help      # Show help

set -euo pipefail

# ---------------------------------------------------------------------------
# Colors & logging
# ---------------------------------------------------------------------------
if [[ -t 1 ]]; then
    C_RESET='\033[0m'
    C_BOLD='\033[1m'
    C_BLUE='\033[1;34m'
    C_GREEN='\033[1;32m'
    C_YELLOW='\033[1;33m'
    C_RED='\033[1;31m'
else
    C_RESET='' C_BOLD='' C_BLUE='' C_GREEN='' C_YELLOW='' C_RED=''
fi

info()    { printf "${C_BLUE}[INFO]${C_RESET} %s\n" "$*"; }
ok()      { printf "${C_GREEN}[ OK ]${C_RESET} %s\n" "$*"; }
warn()    { printf "${C_YELLOW}[WARN]${C_RESET} %s\n" "$*" >&2; }
err()     { printf "${C_RED}[ERR ]${C_RESET} %s\n" "$*" >&2; }
section() { printf "\n${C_BOLD}==> %s${C_RESET}\n" "$*"; }

# ---------------------------------------------------------------------------
# CLI flags
# ---------------------------------------------------------------------------
DRY_RUN=false
NOCONFIRM=false
SKIP_SERVICES=false

usage() {
    cat <<'EOF'
Usage: ./essentials.sh [OPTIONS]

Install essential packages for a fresh Hyprland + Wayland Arch Linux setup.

Options:
  -y, --noconfirm      Pass --noconfirm to pacman
  -n, --dry-run        Show packages that would be installed without installing
      --skip-services  Do not enable/restart user systemd services
  -h, --help           Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -y|--noconfirm)   NOCONFIRM=true ;;
        -n|--dry-run)     DRY_RUN=true ;;
        --skip-services)  SKIP_SERVICES=true ;;
        -h|--help)        usage; exit 0 ;;
        *)                err "Unknown option: $1"; usage; exit 1 ;;
    esac
    shift
done

# ---------------------------------------------------------------------------
# Preflight checks
# ---------------------------------------------------------------------------
if [[ $EUID -eq 0 ]]; then
    err "Do not run this script as root. It will invoke sudo when needed."
    exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
    err "pacman not found. This script is intended for Arch Linux / Arch-based distros."
    exit 1
fi

# ---------------------------------------------------------------------------
# Package groups (comment out anything you don't want)
# ---------------------------------------------------------------------------

# Wayland / Hyprland core, portals, screenshots, and clipboard
PKGS_WAYLAND=(
    hyprland
    xorg-xwayland
    hypridle
    hyprpicker                  # Wayland color picker for Hyprland
    hyprshot                    # Hyprland screenshot utility
    xdg-desktop-portal
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
    grim                        # Required for Hyprland screenshot portal & Flameshot
    slurp                       # Interactive region selection for screenshots/portal
    wl-clipboard                # wl-copy / wl-paste for terminal, Neovim, Fish, etc.
    wl-clip-persist             # Keeps Wayland clipboard alive after closing source app
    cliphist                    # Wayland clipboard history
    flameshot                   # Screenshot & annotation tool
    satty                       # Modern Wayland screenshot annotator
    swappy                      # Wayland screenshot editor
)

# Audio, PipeWire, and GStreamer (prevents WebKitGTK / Tauri audio-sink crashes)
PKGS_MEDIA=(
    pipewire
    pipewire-alsa
    pipewire-pulse
    pipewire-jack
    wireplumber
    pavucontrol
    playerctl
    gstreamer
    gst-plugins-base            # Core GStreamer audio/video elements
    gst-plugins-good            # Provides autoaudiosink / pulsesink (needed by WebKitGTK)
    gst-plugins-bad
    gst-plugins-ugly
    gst-libav
    gst-plugin-pipewire
    ffmpeg
    mpv
)

# Auth, keyring, XDG plumbing, hardware controls, Bluetooth, and filesystems
PKGS_SYSTEM=(
    xdg-user-dirs               # Standard ~/Desktop, ~/Downloads, etc.
    xdg-utils                   # xdg-open, xdg-mime, xdg-settings
    desktop-file-utils          # update-desktop-database, desktop-file-validate
    shared-mime-info            # MIME database for file associations
    libnotify                   # notify-send CLI for notifications
    polkit-gnome
    polkit-kde-agent
    gnome-keyring
    libsecret
    brightnessctl
    network-manager-applet
    bluez
    bluez-utils
    blueman
    upower
    power-profiles-daemon
    sof-firmware                # Sound Open Firmware for modern laptop audio
    udiskie
    ntfs-3g                     # Mount NTFS drives
    exfatprogs                  # exFAT USB drives
    dosfstools                  # FAT32 drives
    qt5-wayland
    qt6-wayland
    qt6ct
    kvantum
)

# Terminal, shell, and modern CLI utilities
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
    fastfetch
    git
    github-cli
    curl
    wget
    unzip
    7zip
    tar
    rsync
    base-devel
    pacman-contrib              # paccache, checkupdates
    openssh
    usbutils
    pciutils
    lsof
    man-db
    man-pages
)

# File manager & desktop integration
PKGS_DESKTOP=(
    nautilus
    file-roller
    gvfs
    gvfs-mtp
    gvfs-smb
    nwg-look
)

# Fonts
PKGS_FONTS=(
    ttf-jetbrains-mono-nerd
    noto-fonts
    noto-fonts-cjk
    noto-fonts-emoji
    otf-font-awesome
)

ALL_PKGS=(
    "${PKGS_WAYLAND[@]}"
    "${PKGS_MEDIA[@]}"
    "${PKGS_SYSTEM[@]}"
    "${PKGS_CLI[@]}"
    "${PKGS_DESKTOP[@]}"
    "${PKGS_FONTS[@]}"
)

# ---------------------------------------------------------------------------
# Filter already-installed & verify availability
# ---------------------------------------------------------------------------
section "Checking packages"

# Build fast lookup maps from installed packages and sync repos
declare -A INSTALLED=()
while IFS= read -r p; do
    INSTALLED["$p"]=1
done < <(pacman -Qq)

declare -A AVAILABLE=()
while IFS= read -r p; do
    AVAILABLE["$p"]=1
done < <(pacman -Ssq)

TO_INSTALL=()
ALREADY_INSTALLED=0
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

info "Already installed: ${ALREADY_INSTALLED}"
info "To install:        ${#TO_INSTALL[@]}"

if (( ${#UNAVAILABLE[@]} > 0 )); then
    warn "Skipping ${#UNAVAILABLE[@]} package(s) not found in enabled repos: ${UNAVAILABLE[*]}"
fi

# ---------------------------------------------------------------------------
# Install packages
# ---------------------------------------------------------------------------
if (( ${#TO_INSTALL[@]} == 0 )); then
    ok "All available essential packages are already installed."
else
    section "Installing ${#TO_INSTALL[@]} package(s)"
    printf '  %s\n' "${TO_INSTALL[@]}"

    if $DRY_RUN; then
        info "Dry run enabled — skipping pacman install."
    else
        PACMAN_ARGS=(-S --needed)
        $NOCONFIRM && PACMAN_ARGS+=(--noconfirm)

        info "Refreshing package databases and upgrading system first..."
        if $NOCONFIRM; then
            sudo pacman -Syu --noconfirm
        else
            sudo pacman -Syu
        fi

        sudo pacman "${PACMAN_ARGS[@]}" "${TO_INSTALL[@]}"
        ok "Package installation complete."
    fi
fi

# ---------------------------------------------------------------------------
# Post-install setup
# ---------------------------------------------------------------------------
if $SKIP_SERVICES || $DRY_RUN; then
    info "Skipping post-install service setup."
else
    section "Post-install setup"

    if command -v xdg-user-dirs-update >/dev/null 2>&1; then
        xdg-user-dirs-update
        ok "Updated XDG user directories."
    fi

    if systemctl --user status >/dev/null 2>&1; then
        for svc in pipewire.service pipewire-pulse.service wireplumber.service; do
            if systemctl --user list-unit-files "$svc" >/dev/null 2>&1; then
                systemctl --user enable --now "$svc" >/dev/null 2>&1 || warn "Could not enable $svc"
            fi
        done
        ok "PipeWire / WirePlumber user services enabled."

        if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
            systemctl --user restart xdg-desktop-portal-hyprland.service xdg-desktop-portal.service >/dev/null 2>&1 \
                && ok "Restarted xdg-desktop-portal services." \
                || warn "Could not restart xdg-desktop-portal services (will start on next login)."
        fi
    else
        warn "No active systemd user session — skipping user service activation."
    fi
fi

section "Done"
ok "Hyprland / Wayland essentials are ready!"
