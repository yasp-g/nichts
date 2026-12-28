# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Personal Nix configuration for two machines:
- **MacBook Pro 2015** — NixOS with Hyprland (x86_64-linux)
- **Mac Mini** — macOS with nix-darwin (aarch64-darwin, in progress — see `docs/mini-transition/`)

**Repository location:** `~/.config/nix-config/`

## Build Commands

```bash
# Apply configuration changes
sudo nixos-rebuild switch --flake .#mbp2015

# Clean up old generations manually (automatic weekly GC is configured)
nix-collect-garbage -d

# Update flake inputs
nix flake update
```

## Architecture

```
flake.nix                    # Entry point defining all hosts
├── hosts/                   # Machine-specific configs
│   └── mbp2015/            # MacBook Pro 2015
│       ├── default.nix     # Host config (boot, drivers, hostname)
│       └── hardware.nix    # Generated hardware config
├── modules/                 # Reusable NixOS modules
│   ├── core/               # Shared: timezone, users, base packages, GC
│   ├── desktop/            # Hyprland, greetd, PipeWire, fonts
│   ├── shared/             # Cross-platform app switches (apps.<name>.enable)
│   └── nixpkgs.nix         # Mergeable unfree/insecure package options
└── users/                   # Home Manager configs
    └── jasper/
        ├── home.nix        # User packages, programs, dotfile mappings
        ├── hyprland/       # Hyprland (hyprland.lua), hypridle, hyprlock, waybar, wlogout
        ├── ghostty/        # Terminal config
        └── waybar/         # Status bar config & styling
```

## Key Configuration Details

- **Desktop:** Hyprland (Wayland) with greetd/tuigreet, Waybar, Wofi
- **Terminal:** Ghostty
- **Audio:** PipeWire with ALSA and PulseAudio bridges
- **Hardware:** Intel GPU, Broadcom WiFi (unfree drivers)
- **User:** `jasper` with wheel, networkmanager, video groups
- **Dotfiles:** Managed via Home Manager's `xdg.configFile`
- **Where an app goes:**
  - Same Nix package on both machines, user-level only → `users/jasper/common.nix`
  - Installed differently per platform (e.g. Nix on NixOS, Homebrew cask on darwin) or needs a system service → `modules/shared/<app>.nix` exposing `apps.<app>.enable`, then enable it per host (currently: Claude Desktop, TeamViewer)
  - One machine only → that host's config

## Nix-Specific Gotchas

- **Unadded files invisible to flakes:** Always `git add` new files before rebuild
- **Unfree packages:** Use `allowedUnfreePackages` list in the relevant module (merges automatically)
- **Insecure packages:** Use `allowedInsecurePackages` list (same pattern)
- **FHS binaries fail:** Standard Linux binaries won't work; use `nix-ld` or find Nix packages
- **Never change `system.stateVersion`:** This is NOT the NixOS version; keep at initial install value
- **Waybar:** runs as Home Manager's `waybar.service` (started via `graphical-session.target`, which Hyprland 0.57+ activates), so don't also launch it from `hyprland.lua`. A rebuild reloads it when its config changes; to restart by hand use `systemctl --user restart waybar` (not `pkill` + relaunch, which leaves an unmanaged copy)
- **Hyprland config is Lua (0.57+):** `users/jasper/hyprland/hyprland.lua`; the old `hyprland.conf` format is no longer read. `hyprctl dispatch` also takes Lua (`hyprctl dispatch 'hl.dsp.exit()'`), so scripts and other app configs need that form too. Use the wiki for the exact version (`hyprctl version`), e.g. https://wiki.hypr.land/0.57.0/

## Deliberate Impurities (review periodically)

Goal: keep the setup as pure-Nix as possible. Every exception below is intentional and must say why it exists and when to drop it. Don't add new ones without recording them here.

- **`programs.nix-ld` on NixOS** (enabled in `modules/shared/claude-desktop.nix`, added 2026-12)
  - **Why:** Claude Desktop (Linux) downloads its own Claude Code binary to `~/.config/Claude/claude-code/<version>/claude`, a generic dynamically linked executable that NixOS's stub-ld refuses to run (exit 127).
  - **Why not use the Nix `claude-code`:** the app has no setting for this. It only runs a binary from its own download folder (or its bundled copy), checks it against a pinned version and sha256 checksum, and re-downloads on mismatch. So it can't be pointed at the store copy.
  - **Cost:** nix-ld is system-wide, so *any* downloaded FHS binary now runs outside Nix (not pinned, not rolled back with generations).
  - **Remove when:** Claude Desktop lets you choose the Claude Code binary, the Claude Desktop flake patches/bundles it, or we drop Claude Desktop on Linux. Alternative if it becomes a problem: an FHS-wrapped Claude Desktop (e.g. aaddrick's `claude-desktop-fhs`) to scope the impurity to one app.
- **Homebrew casks on darwin** (`hosts/mini/default.nix`): only for apps with no working Nix darwin package (e.g. `claude`, `ghostty`).

## Secrets

Secrets are gitignored (`secrets/`, `*.key`, `*.pem`). Never commit credentials.

## Future: Unstable Package Candidates

Currently using the 26.11 stable release for everything (`nixos-26.11` on NixOS, `nixpkgs-26.11` on darwin; the `-darwin` channels were dropped in 26.11). These fast-moving packages are candidates for pulling from `nixpkgs-unstable` via overlay (like `aerospace` on darwin):

**High priority:**
- `claude-code`, `opencode` — AI tools with frequent updates
- `neovim`, `zed-editor`, `ghostty` — actively developed editors/terminal
- `uv` — Astral's Python manager, very active
- `yazi` — file manager with frequent features
- `nil`, `statix` — Nix LSP/linter, track latest Nix features
- `tenv` — needs to track latest Terraform releases

**Medium priority:**
- `vscode` — monthly releases, extension compatibility
- `ripgrep`, `fzf` — regular optimizations
- `ffmpeg` — new codecs
- `gtt` — translation API updates

**Leave on stable:** Desktop/Hyprland stack, system utilities, fonts, large GUI apps (firefox, libreoffice), hardware-related packages.
