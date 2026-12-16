#!/usr/bin/env bash
# install.sh — Interactive Hyprland + Dank Material Shell (DMS) installer
# for a fresh Arch Linux (or Arch-based) installation.
#
# Usage:
#   ./install.sh                  # Interactive TUI menu
#   ./install.sh -y               # Non-interactive full setup (--noconfirm)
#   ./install.sh --dry-run        # Preview packages & config changes
#   ./install.sh --configs-only   # Copy configs only (skip packages)
#   ./install.sh --skip-configs   # Install packages only (skip configs)
#   ./install.sh --skip-services  # Skip systemd user service setup
#   ./install.sh -h | --help      # Show help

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
        sudo pacman -Sy --needed --noconfirm git
    fi
    if [[ -d "$REPO_DIR/.git" ]]; then
        printf "Updating existing repo at %s...\n" "$REPO_DIR"
        git -C "$REPO_DIR" pull --ff-only || true
    else
        printf "Cloning dexrice into %s...\n" "$REPO_DIR"
        git clone --depth 1 "$REPO_URL" "$REPO_DIR"
    fi
    if [[ -r /dev/tty ]]; then
        exec bash "$REPO_DIR/install.sh" "$@" </dev/tty
    else
        exec bash "$REPO_DIR/install.sh" "$@"
    fi
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# ---------------------------------------------------------------------------
# Colors & TUI helpers
# ---------------------------------------------------------------------------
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

info()    { printf "  ${C_BLUE}●${C_RESET} %b\n" "$*"; }
ok()      { printf "  ${C_GREEN}✔${C_RESET} %b\n" "$*"; }
warn()    { printf "  ${C_YELLOW}▲${C_RESET} %b\n" "$*" >&2; }
err()     { printf "  ${C_RED}✖${C_RESET} %b\n" "$*" >&2; }
dim()     { printf "  ${C_DIM}%b${C_RESET}\n" "$*"; }

hr() {
    printf "${C_DIM}──────────────────────────────────────────────────────────────${C_RESET}\n"
}

banner() {
    if [[ -t 1 ]] && ! $DRY_RUN; then
        clear || true
    fi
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
            y|yes) return 0 ;;
            n|no)  return 1 ;;
            *)     warn "Please answer y or n." ;;
        esac
    done
}

# ---------------------------------------------------------------------------
# CLI flags
# ---------------------------------------------------------------------------
DRY_RUN=false
NOCONFIRM=false
SKIP_PACKAGES=false
SKIP_CONFIGS=false
SKIP_SERVICES=false
NON_INTERACTIVE_MODE=false

# Package group toggles (all enabled by default)
USE_WAYLAND=true
USE_MEDIA=true
USE_SYSTEM=true
USE_CLI=true
USE_DESKTOP=true
USE_FONTS=true

usage() {
    cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Interactive installer for dexrice (Hyprland + Dank Material Shell on Arch Linux).
Installs essential packages and copies dotfiles into ~/.config (excluding personal/).

Options:
  -y, --noconfirm      Non-interactive full setup (passes --noconfirm to pacman)
  -n, --dry-run        Preview what would be installed/copied without making changes
      --configs-only   Copy dotfiles only (skip package installation)
      --skip-configs   Install packages only (skip copying dotfiles)
      --skip-services  Do not enable/restart user systemd services
  -h, --help           Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -y|--noconfirm)   NOCONFIRM=true; NON_INTERACTIVE_MODE=true ;;
        -n|--dry-run)     DRY_RUN=true; NON_INTERACTIVE_MODE=true ;;
        --configs-only)   SKIP_PACKAGES=true; NON_INTERACTIVE_MODE=true ;;
        --skip-configs)   SKIP_CONFIGS=true; NON_INTERACTIVE_MODE=true ;;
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

if ! $SKIP_PACKAGES && ! command -v pacman >/dev/null 2>&1; then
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

# ---------------------------------------------------------------------------
# Interactive TUI Menu
# ---------------------------------------------------------------------------
toggle_mark() {
    if $1; then
        printf "${C_GREEN}[x]${C_RESET}"
    else
        printf "${C_DIM}[ ]${C_RESET}"
    fi
}

custom_menu() {
    while true; do
        banner
        printf "  ${C_BOLD}Customize Installation${C_RESET} ${C_DIM}(type a number to toggle, Enter to continue)${C_RESET}\n\n"
        printf "    1) %b  Wayland / Hyprland, portals, screenshots & clipboard (%d pkgs)\n" "$(toggle_mark $USE_WAYLAND)" "${#PKGS_WAYLAND[@]}"
        printf "    2) %b  Audio, PipeWire & GStreamer (%d pkgs)\n" "$(toggle_mark $USE_MEDIA)" "${#PKGS_MEDIA[@]}"
        printf "    3) %b  XDG plumbing, auth, Bluetooth, power & filesystems (%d pkgs)\n" "$(toggle_mark $USE_SYSTEM)" "${#PKGS_SYSTEM[@]}"
        printf "    4) %b  Terminal, Fish, Starship, Neovim & CLI tools (%d pkgs)\n" "$(toggle_mark $USE_CLI)" "${#PKGS_CLI[@]}"
        printf "    5) %b  Nautilus, archives, GVFS & GTK look (%d pkgs)\n" "$(toggle_mark $USE_DESKTOP)" "${#PKGS_DESKTOP[@]}"
        printf "    6) %b  Fonts — JetBrainsMono Nerd, Noto, Emoji, FontAwesome (%d pkgs)\n" "$(toggle_mark $USE_FONTS)" "${#PKGS_FONTS[@]}"
        printf "\n"
        printf "    7) %b  Copy dexrice configs to ~/.config (excludes personal/)\n" "$(toggle_mark "$( $SKIP_CONFIGS && echo false || echo true )")"
        printf "    8) %b  Enable PipeWire & restart Hyprland portals\n" "$(toggle_mark "$( $SKIP_SERVICES && echo false || echo true )")"
        printf "\n"
        printf "    ${C_GREEN}Enter${C_RESET}) Continue    ${C_DIM}q) Quit${C_RESET}\n\n"
        printf "  ${C_CYAN}❯${C_RESET} "
        local choice
        read -r choice || exit 0
        case "$choice" in
            1) $USE_WAYLAND && USE_WAYLAND=false || USE_WAYLAND=true ;;
            2) $USE_MEDIA   && USE_MEDIA=false   || USE_MEDIA=true ;;
            3) $USE_SYSTEM  && USE_SYSTEM=false  || USE_SYSTEM=true ;;
            4) $USE_CLI     && USE_CLI=false     || USE_CLI=true ;;
            5) $USE_DESKTOP && USE_DESKTOP=false || USE_DESKTOP=true ;;
            6) $USE_FONTS   && USE_FONTS=false   || USE_FONTS=true ;;
            7) $SKIP_CONFIGS  && SKIP_CONFIGS=false  || SKIP_CONFIGS=true ;;
            8) $SKIP_SERVICES && SKIP_SERVICES=false || SKIP_SERVICES=true ;;
            "") break ;;
            q|Q) printf "\n"; info "Cancelled."; exit 0 ;;
        esac
    done
}

main_menu() {
    while true; do
        banner
        printf "  ${C_BOLD}Choose an option:${C_RESET}\n\n"
        printf "    ${C_CYAN}1)${C_RESET} ${C_BOLD}Full Setup${C_RESET} ${C_GREEN}(Recommended)${C_RESET}\n"
        printf "       ${C_DIM}Install all packages, copy configs (excl. personal/), & set up services${C_RESET}\n\n"
        printf "    ${C_CYAN}2)${C_RESET} ${C_BOLD}Custom Setup${C_RESET}\n"
        printf "       ${C_DIM}Pick which package groups, configs, and services to run${C_RESET}\n\n"
        printf "    ${C_CYAN}3)${C_RESET} ${C_BOLD}Configs Only${C_RESET}\n"
        printf "       ${C_DIM}Pure copy dotfiles into ~/.config with automatic backup (no pacman)${C_RESET}\n\n"
        printf "    ${C_CYAN}4)${C_RESET} ${C_BOLD}Packages Only${C_RESET}\n"
        printf "       ${C_DIM}Install essential Arch/Hyprland packages without touching ~/.config${C_RESET}\n\n"
        printf "    ${C_CYAN}5)${C_RESET} ${C_BOLD}Dry Run Preview${C_RESET}\n"
        printf "       ${C_DIM}See what would be installed and copied without changing anything${C_RESET}\n\n"
        printf "    ${C_DIM}q) Quit${C_RESET}\n\n"
        printf "  ${C_CYAN}❯${C_RESET} Select [1-5, default 1]: "

        local choice
        read -r choice || exit 0
        choice="${choice:-1}"
        case "$choice" in
            1) break ;;
            2) custom_menu; break ;;
            3) SKIP_PACKAGES=true; break ;;
            4) SKIP_CONFIGS=true; break ;;
            5) DRY_RUN=true; break ;;
            q|Q) printf "\n"; info "Cancelled."; exit 0 ;;
            *) warn "Invalid selection: $choice"; sleep 1 ;;
        esac
    done
}

if ! $NON_INTERACTIVE_MODE && [[ -t 0 && -t 1 ]]; then
    main_menu
else
    banner
fi

# Build selected package list
ALL_PKGS=()
$USE_WAYLAND && ALL_PKGS+=("${PKGS_WAYLAND[@]}")
$USE_MEDIA   && ALL_PKGS+=("${PKGS_MEDIA[@]}")
$USE_SYSTEM  && ALL_PKGS+=("${PKGS_SYSTEM[@]}")
$USE_CLI     && ALL_PKGS+=("${PKGS_CLI[@]}")
$USE_DESKTOP && ALL_PKGS+=("${PKGS_DESKTOP[@]}")
$USE_FONTS   && ALL_PKGS+=("${PKGS_FONTS[@]}")
if (( ${#ALL_PKGS[@]} == 0 )); then
    SKIP_PACKAGES=true
fi

# Tracking stats for final summary
ALREADY_INSTALLED=0
INSTALLED_COUNT=0
COPIED_COUNT=0
BACKUP_DIR=""
BACKUP_CREATED=false

# ---------------------------------------------------------------------------
# Step 1: Check & Install Packages
# ---------------------------------------------------------------------------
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

    if (( ${#AVAILABLE[@]} == 0 )) && ! $DRY_RUN; then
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

    if (( ${#UNAVAILABLE[@]} > 0 )); then
        warn "Not in enabled repos (skipping): ${UNAVAILABLE[*]}"
    fi

    if (( ${#TO_INSTALL[@]} == 0 )); then
        ok "All selected packages are already installed."
    else
        printf "\n"
        dim "Packages to install:"
        { printf '%s  ' "${TO_INSTALL[@]}"; printf '\n'; } | fold -s -w 58 | sed "s/^/    /" | while IFS= read -r line; do
            printf "${C_DIM}%s${C_RESET}\n" "$line"
        done
        printf "\n"

        if $DRY_RUN; then
            info "[dry-run] Would run system update and install ${#TO_INSTALL[@]} package(s)."
        elif ask_yes_no "Install these ${#TO_INSTALL[@]} package(s) now?" "y"; then
            PACMAN_ARGS=(-S --needed)
            if $NOCONFIRM; then
                PACMAN_ARGS+=(--noconfirm)
            fi

            info "Updating system packages first..."
            if $NOCONFIRM; then
                sudo pacman -Syu --noconfirm
            else
                sudo pacman -Syu
            fi

            sudo pacman "${PACMAN_ARGS[@]}" "${TO_INSTALL[@]}"
            INSTALLED_COUNT=${#TO_INSTALL[@]}
            ok "Installed ${INSTALLED_COUNT} package(s)."
        else
            warn "Skipped package installation."
        fi
    fi
fi

# ---------------------------------------------------------------------------
# Step 2: Copy dexrice configs to ~/.config (excluding personal/)
# ---------------------------------------------------------------------------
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
            fish
            hypr
            kitty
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

        if [[ -f "$SCRIPT_DIR/dms/dms-settings.tar.gz" ]]; then
            if command -v dms >/dev/null 2>&1; then
                if $DRY_RUN; then
                    info "[dry-run] restore DMS settings from dms/dms-settings.tar.gz"
                else
                    dms backup restore "$SCRIPT_DIR/dms/dms-settings.tar.gz" \
                        && ok "Restored DMS settings backup." \
                        || warn "Could not restore DMS settings automatically."
                fi
            else
                warn "dms not installed — skipping dms-settings.tar.gz restore."
            fi
        fi
    else
        warn "Skipped config deployment."
    fi
fi

# ---------------------------------------------------------------------------
# Step 3: Post-install services
# ---------------------------------------------------------------------------
step_header 3 3 "Services & Portals"

if $SKIP_SERVICES || $DRY_RUN; then
    dim "Skipped service setup."
else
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
                || warn "Could not restart portals (will start on next login)."
        fi
    else
        warn "No active systemd user session — skipping user service activation."
    fi
fi

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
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
