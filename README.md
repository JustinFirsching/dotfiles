# dotfiles

My personal configuration files for Linux and macOS.

## What's in here?

This repo has evolved over time as I've switched between different setups. Here's what's actively maintained:

### Wayland / Hyprland
- **hyprland** - Tiling compositor config, migrated from i3-gaps
- **waybar** - Status bar with Gruvbox Dark Hard theme and Nerd Font icons
- **foot** - Minimal terminal emulator
- **wofi** - Application launcher
- **mako** - Notification daemon
- **hyprlock** - Lock screen
- **hypridle** - Idle management

### X11 / i3 (legacy, but still there)
- **i3** / **i3-gaps** - Tiling window manager configs
- **polybar** - Status bar
- **picom** - Compositor for transparency and effects
- **X11** - Xresources and other X11 bits

### macOS
- **spaceman** - Spaceman workspace shortcuts

### Shell & Terminal
- **zsh** - Shell configuration
- **bash** - Bash configs (mostly unused now)
- **tmux** - Terminal multiplexer with project switcher scripts
- **rex** - Rex terminal multiplexer configuration and Gruvbox Dark palette
- **neovim** - Text editor config

### Other stuff
- **git** - Git configuration with SSH commit signing
- **gnupg** - GPG agent config with graphical pinentry
- **fonts** - Custom fonts
- **opencode** - OpenCode AI assistant config
- **omp** - Oh My Pi agent configuration
- **pi** - Pi coding-agent settings, keybindings, and personal extensions
- **aoe** - Agent of Empires config and tmux session picker integration

## Installation

I use [GNU Stow](https://www.gnu.org/software/stow/) to manage symlinks for configurations I need.

```bash
# Install Hyprland configs
stow -t ~ hyprland

# Install waybar
stow -t ~ waybar

# Install OMP agent config
stow -t ~ omp

# Install Pi coding-agent config without folding ~/.pi into a repo symlink
stow --no-folding -t ~ pi

# Install Rex configuration
stow -t ~ rex

# Install Spaceman config without folding its Application Support directory
stow --no-folding -t ~ spaceman

# Install AoE config and tmux session picker integration
stow -t ~ tmux aoe

# Install multiple at once
stow -t ~ zsh tmux neovim foot
```

### Unstow (remove symlinks)

```bash
stow -t ~ -D hyprland
```

## Notes

### Rex configuration and theme

The `rex` package stows `~/.config/rex/init.lua` and the `Gruvbox Dark.ghostty`
palette. Rex's `init.lua` configures server-side bindings and actions; it cannot
import or select the Rex.app theme while the file loads because no client is in
scope. Rex event handlers (`rex.on`) only run in standalone `rex do` scripts,
not in `init.lua`.

Import the palette once in Rex.app under **Settings → Themes → Import Theme**,
then select **Gruvbox Dark** for dark mode if it was not selected automatically.
Rex stores the imported custom theme and selection in the app, so the `.ghostty`
source file is not needed on that Mac after import. Keep the file in the repo if
you want to import the palette on another Mac.

### Pi coding-agent configuration

The `pi` package manages `~/.pi/agent/settings.json`, keybindings, and a
`~/.local/bin/pi` launcher. The launcher stores sessions in
`<git-common-dir>/pi-sessions`, so linked worktrees share a session directory;
outside a Git repository it leaves Pi's normal session behavior unchanged.
Personal extensions load from the separate
`github.com/JustinFirsching/pi-extensions` repository. The stash uses fixed
`Ctrl+S` to toggle,
`Ctrl+Shift+S` to open its manager, and `x` to delete a draft. The queue manager
opens with fixed `Ctrl+Shift+Q` (delete/send-now/undo are `x`/`s`/`u`). Use
`--no-folding` so `~/.pi` remains a real directory for
credentials, sessions, model caches, and installed packages.
Runtime state stays in `~/.pi` and is not stored in this repository. To remove
only the config links later, run `stow --no-folding -t ~ -D pi`.

### Hyprland setup

My Hyprland config is split into multiple files for organization:
- `hyprland.conf` - Main config, monitor settings, input devices
- `theme.conf` - Colors, gaps, borders, visual stuff
- `keybinds.conf` - All keyboard shortcuts (uses Alt as mod key, like i3)
- `rules.conf` - Window rules
- `autostart.conf` - Programs to launch on startup

### Touchpad vs Mouse scrolling

I use per-device input config to handle natural scroll differently:
- Touchpad: natural scroll ON (swipe down = scroll down)
- External mouse: natural scroll OFF (wheel down = scroll down)

Uses wildcard matching (`*touchpad*`, `*mouse*`) so it works across different hardware.

### Font setup

I use Symbols Nerd Font Mono for icons across waybar and other UI elements, with Liberation Mono and Noto Color Emoji as fallbacks.

### Project workflow with tmux

I have a couple of scripts that make working with tmux and projects way easier:

#### `proj` - Project switcher
Fuzzy-finds projects in `~/src` and opens them in tmux sessions. Each project gets its own named tmux session.

```bash
# Launch fzf to pick a project
proj

# Jump directly to a project (if there's only one match)
proj dotfiles

# Search with a query
proj hypr
```

In tmux, use `Ctrl-b Ctrl-p` to open the project switcher in a new window.

It's smart about session names - if you have multiple projects with the same name in different directories, it'll use abbreviated paths to keep them unique.

#### `tmux-loop` - Auto-attach to tmux
Put this in your shell config (zsh/bash) to automatically attach to a "main" tmux session when you open a terminal:

```bash
source tmux-loop
```

When you close the tmux session (kill the shell), it closes the terminal too. But if you detach manually with `Ctrl+b d`, you drop back to a normal shell. Basically makes tmux feel more integrated.

## Requirements

### Core Hyprland setup

```bash
sudo pacman -S hyprland waybar foot bemenu bemenu-wayland \
               j4-dmenu-desktop mako hyprlock hypridle swww polkit-gnome \
               wlogout
```

### Fonts

```bash
sudo pacman -S noto-fonts-emoji ttf-liberation-mono ttf-dejavu \
               ttf-nerd-fonts-symbols-mono
```

### System utilities

```bash
sudo pacman -S brightnessctl wireplumber pipewire pipewire-pulse \
               grim slurp wl-clipboard pavucontrol jq
```

### Shell and terminal

```bash
sudo pacman -S tmux zsh neovim fzf
```

### Git commit signing

Git automatically signs commits with the SSH key at `~/.ssh/id_ed25519_signing`.
Make that key available before committing with this config. For GitHub to verify
the signature, add its public key to your account as a signing key.

### GnuPG

The pinentry config uses terminal-based prompts on Linux and native GUI on macOS.

```bash
# Linux - terminal-based passphrase entry
sudo pacman -S pinentry

# macOS - graphical passphrase entry
brew install pinentry-mac
```

After installing, stow the gnupg config:
```bash
stow -t ~ gnupg
```

The gpg-agent caches passphrases for 1 hour by default (2 hours max).

### Optional

```bash
# Network manager applet
sudo pacman -S network-manager-applet
```

## Platform support

- **Arch Linux** - Primary platform, everything works
- **macOS** - Spaceman workspace shortcuts; terminal setup works
- **Other distros** - Should work but might need package name adjustments
