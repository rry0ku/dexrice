<div align="center">

# dexrice

**Personal Arch Linux dotfiles for Hyprland (Lua) + DMS (Dank Material Shell)**

![Desktop Screenshot](./ss.png)

</div>

---

## Overview

**dexrice** is my Wayland rice built around **Hyprland** (using its Lua configuration + scrolling layout) and **DMS (Dank Material Shell)** for the bar, launcher, notifications, lock screen, clipboard manager, and theming.

### What's Included

| Component | Details |
| :--- | :--- |
| **Window Manager** | `hypr/` — Hyprland Lua config (`hyprland.lua`, `keybind.lua`, `windowrules.lua`, `inputs.lua`, `startup.lua`, `monitors.lua`, animations & themes) |
| **Desktop Shell** | `dms/` — DMS settings backup (`dms-settings.tar.gz`) + restore instructions |
| **File Manager** | `luciole/` — Luciole Wayland file manager config + live wallpaper color sync via `matugen/` |
| **Terminals** | `kitty/` (JetBrainsMono Nerd Font, DMS theme) & `wezterm/` |
| **Shell & Prompt** | `fish/`, `.bashrc`, `starship.toml` |
| **Editors** | `nvim/`, `zed/` |
| **Apps & Audio** | `vesktop/`, `prismlauncher/` (Tokyo Night theme), `fastfetch/`, `pipewire/`, `icons/`, `backgrounds/` (40+ wallpapers) |
| **Setup Script** | `install.sh` — installs all essential Hyprland, Wayland, XDG portal, GStreamer, audio, CLI, and font packages on a fresh Arch install |

---

## Quick Start (Fresh Arch Install)

> **Note:** A fresh Arch Linux (or Arch-based) install is recommended to avoid package/config conflicts with existing desktop environments.

### One-line install

```bash
curl -fsSL https://raw.githubusercontent.com/rry0ku/dexrice/main/install.sh | bash
```

*(For completely unattended install, pass `-y`:)*
```bash
curl -fsSL https://raw.githubusercontent.com/rry0ku/dexrice/main/install.sh | bash -s -- -y
```

### Or clone manually

```bash
git clone https://github.com/rry0ku/dexrice.git ~/dexrice
cd ~/dexrice
./install.sh                  # Full setup (prompts before installing/copying)
./install.sh --dry-run        # Preview changes without modifying anything
./install.sh -y               # Unattended full setup (--noconfirm)
./install.sh --configs-only   # Copy dotfiles only (skip pacman)
./install.sh --packages-only  # Install packages only (skip copying dotfiles)
```

### CLI Flags

| Flag | Description |
| :--- | :--- |
| `-y`, `--noconfirm` | Non-interactive full setup (auto-accepts prompts and passes `--noconfirm` to `pacman`) |
| `-n`, `--dry-run` | Preview what would be installed and copied without making changes |
| `--configs-only` | Copy dotfiles only (skip package installation) |
| `--packages-only`, `--skip-configs` | Install packages only (skip copying dotfiles) |
| `--skip-services` | Do not enable/restart user systemd services |
| `--no-sddm` | Skip installing the bundled `sword` SDDM theme |
| `--no-wayland` | Skip Wayland / Hyprland, DMS (`dux-shell`), portals, screenshots & clipboard packages |
| `--no-media` | Skip Audio, PipeWire & GStreamer packages |
| `--no-system` | Skip XDG plumbing, SDDM, Qt6, auth, Bluetooth, power & filesystem packages |
| `--no-cli` | Skip Terminal, Fish, Starship, Neovim & CLI tool packages |
| `--no-desktop` | Skip Luciole, archives, GVFS, Firefox, LibreOffice & Wireshark packages |
| `--no-fonts` | Skip font packages |
| `-h`, `--help` | Show help message |

Existing configs are automatically backed up to `~/.config-backup-<timestamp>/` before copying.

> **Manual DMS restore:**
> ```bash
> dms backup restore ~/dexrice/dms/dms-settings.tar.gz
> ```

---

## Keybinds

> Main modifier: <kbd>SUPER</kbd> (Windows / Meta key)

### Applications

| Keybind | Action |
| :--- | :--- |
| <kbd>SUPER</kbd> + <kbd>Return</kbd> | Open Terminal (`kitty`) |
| <kbd>SUPER</kbd> + <kbd>E</kbd> | Open File Manager (`luciole`) |
| <kbd>SUPER</kbd> + <kbd>C</kbd> | Open Code Editor (`zed`) |
| <kbd>SUPER</kbd> + <kbd>B</kbd> | Open Browser |
| <kbd>SUPER</kbd> + <kbd>SHIFT</kbd> + <kbd>B</kbd> | Open Private Browser |
| <kbd>SUPER</kbd> + <kbd>S</kbd> | Open Steam |
| <kbd>SUPER</kbd> + <kbd>SHIFT</kbd> + <kbd>V</kbd> | Open Video Player (`mpv`) |
| <kbd>SUPER</kbd> + <kbd>P</kbd> | Open Prism Launcher |
| <kbd>SUPER</kbd> + <kbd>D</kbd> | Open Discord (`vesktop` / Discord clients) |

### DMS Shell Controls

| Keybind | Action |
| :--- | :--- |
| <kbd>SUPER</kbd> + <kbd>Space</kbd> | Toggle App Launcher (Spotlight) |
| <kbd>ALT</kbd> + <kbd>Space</kbd> | Toggle Spotlight Bar |
| <kbd>SUPER</kbd> + <kbd>Tab</kbd> | Toggle Workspace Overview |
| <kbd>SUPER</kbd> + <kbd>L</kbd> / <kbd>SUPER</kbd> + <kbd>ALT</kbd> + <kbd>L</kbd> | Lock Screen |
| <kbd>SUPER</kbd> + <kbd>Esc</kbd> | Toggle Power Menu |
| <kbd>SUPER</kbd> + <kbd>T</kbd> / <kbd>SUPER</kbd> + <kbd>,</kbd> | Open / Focus DMS Settings |
| <kbd>SUPER</kbd> + <kbd>SHIFT</kbd> + <kbd>T</kbd> | Toggle Light / Dark Theme |
| <kbd>SUPER</kbd> + <kbd>Y</kbd> | Browse Wallpapers |
| <kbd>SUPER</kbd> + <kbd>N</kbd> | Toggle Notifications |
| <kbd>SUPER</kbd> + <kbd>SHIFT</kbd> + <kbd>N</kbd> | Toggle Control Center |
| <kbd>SUPER</kbd> + <kbd>V</kbd> | Toggle Clipboard Manager |
| <kbd>SUPER</kbd> + <kbd>M</kbd> / <kbd>SUPER</kbd> + <kbd>SHIFT</kbd> + <kbd>Esc</kbd> | Toggle Process List |
| <kbd>SUPER</kbd> + <kbd>H</kbd> / <kbd>SUPER</kbd> + <kbd>K</kbd> | Toggle Keybinds Cheatsheet |

### Window Management & Navigation

| Keybind | Action |
| :--- | :--- |
| <kbd>SUPER</kbd> + <kbd>Q</kbd> | Close Active Window |
| <kbd>SUPER</kbd> + <kbd>W</kbd> | Toggle Floating |
| <kbd>SUPER</kbd> + <kbd>F</kbd> | Toggle Fullscreen |
| <kbd>ALT</kbd> + <kbd>Tab</kbd> | Cycle Windows |
| <kbd>SUPER</kbd> + <kbd>←</kbd> <kbd>→</kbd> <kbd>↑</kbd> <kbd>↓</kbd> | Move Focus |
| <kbd>SUPER</kbd> + <kbd>SHIFT</kbd> + <kbd>←</kbd> <kbd>→</kbd> <kbd>↑</kbd> <kbd>↓</kbd> | Resize Active Window |
| <kbd>SUPER</kbd> + <kbd>SHIFT</kbd> + <kbd>CTRL</kbd> + <kbd>←</kbd> <kbd>→</kbd> <kbd>↑</kbd> <kbd>↓</kbd> | Move / Swap Window |
| <kbd>SUPER</kbd> + <kbd>Left Click</kbd> | Drag Window |
| <kbd>SUPER</kbd> + <kbd>Right Click</kbd> / <kbd>SUPER</kbd> + <kbd>X</kbd> | Resize Window |

### Workspaces & Monitors

| Keybind | Action |
| :--- | :--- |
| <kbd>SUPER</kbd> + <kbd>1</kbd>–<kbd>9</kbd>, <kbd>0</kbd> | Switch to Workspace 1–10 |
| <kbd>SUPER</kbd> + <kbd>SHIFT</kbd> + <kbd>1</kbd>–<kbd>9</kbd>, <kbd>0</kbd> | Move Window to Workspace 1–10 |
| <kbd>SUPER</kbd> + <kbd>CTRL</kbd> + <kbd>←</kbd> / <kbd>→</kbd> | Previous / Next Workspace |
| <kbd>SUPER</kbd> + <kbd>CTRL</kbd> + <kbd>↓</kbd> | Open Empty Workspace |
| <kbd>SUPER</kbd> + <kbd>CTRL</kbd> + <kbd>ALT</kbd> + <kbd>←</kbd> / <kbd>→</kbd> | Move Window to Previous / Next Workspace |
| <kbd>SUPER</kbd> + <kbd>`</kbd> / <kbd>SUPER</kbd> + <kbd>SHIFT</kbd> + <kbd>`</kbd> | Next / Previous Workspace on Monitor |

### Screenshots

| Keybind | Action |
| :--- | :--- |
| <kbd>SUPER</kbd> + <kbd>Print</kbd> | Screenshot Active Window (`hyprshot`) |
| <kbd>ALT</kbd> + <kbd>Print</kbd> | Screenshot Monitor (`hyprshot`) |
| <kbd>SHIFT</kbd> + <kbd>Print</kbd> | Screenshot Region (`hyprshot`) |
| <kbd>SUPER</kbd> + <kbd>A</kbd> | Capture Region & Annotate (`grim` + `slurp` + `satty`) |

### Live Screen Zoom

| Keybind | Action |
| :--- | :--- |
| <kbd>SUPER</kbd> + <kbd>Scroll Up</kbd> / <kbd>SUPER</kbd> + <kbd>=</kbd> | Zoom In |
| <kbd>SUPER</kbd> + <kbd>Scroll Down</kbd> / <kbd>SUPER</kbd> + <kbd>-</kbd> | Zoom Out |
| <kbd>SUPER</kbd> + <kbd>Middle Click</kbd> / <kbd>SUPER</kbd> + <kbd>CTRL</kbd> + <kbd>0</kbd> | Reset Zoom |

### Media, Brightness & Touchpad Gestures

| Input | Action |
| :--- | :--- |
| <kbd>Play/Pause</kbd>, <kbd>Next</kbd>, <kbd>Prev</kbd> | MPRIS Media Controls |
| <kbd>Volume Up</kbd> / <kbd>Down</kbd> / <kbd>Mute</kbd> / <kbd>Mic Mute</kbd> | Audio Volume & Mute (`dms` / `wpctl`) |
| <kbd>Brightness Up</kbd> / <kbd>Down</kbd> | Screen Brightness (`brightnessctl`) |
| **3-finger / 4-finger Horizontal Swipe** | Switch Workspaces |
| **3-finger Pinch In / Out** | Toggle Float / Tile |

---

## Repo Structure

```text
dexrice/
├── ss.png              # Desktop screenshot
├── install.sh          # Install script
├── hypr/               # Hyprland Lua configs, keybinds, window rules & scripts
├── dms/                # DMS settings backup & restore notes
├── kitty/              # Kitty terminal config & DMS theme
├── wezterm/            # WezTerm config
├── fish/               # Fish shell config & aliases
├── .bashrc             # Bash shell config & aliases
├── starship.toml       # Starship prompt config
├── btop/               # btop config & DMS transparent theme
├── cava/               # cava config & DMS transparent theme
├── luciole/            # Luciole file manager config & DMS wallpaper theme
├── matugen/            # Matugen templates for live wallpaper sync
├── nvim/               # Neovim config
├── vscodium/           # VSCodium config
├── vesktop/            # Vesktop theme/config
├── prismlauncher/      # Prism Launcher Tokyo Night theme
├── firefox/            # Firefox minimal frosted-glass theme (userChrome/userContent)
├── fastfetch/          # Fastfetch config
├── pipewire/           # PipeWire audio config
├── icons/              # Custom icons
├── sddm/               # SDDM 'sword' login theme
├── backgrounds/        # Wallpapers
└── personal/           # Personal helper scripts & configs
```
