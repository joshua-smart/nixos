# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Single flake (`flake.nix`, nixpkgs/nix-darwin/home-manager `26.05`) that declares three machines:

| Host | Platform | System config | Home config |
|------|----------|---------------|-------------|
| `desktop` | x86_64-linux (NixOS, Nvidia) | `nixosConfigurations.desktop` | `js@desktop` |
| `laptop` | x86_64-linux (NixOS) | `nixosConfigurations.laptop` | `js@laptop` |
| `work` | aarch64-darwin (nix-darwin) | `darwinConfigurations.work` | `js@work` |

Home-manager is **standalone** (not a NixOS/darwin module), so system and home configs are built and switched separately.

## Commands

`nh` is installed and `NH_FLAKE` points at this checkout on every host (`nix.flake` option on NixOS, `hosts/work/darwin.nix` on darwin).

```sh
nh os switch            # NixOS host (desktop/laptop)
nh darwin switch        # work
nh home switch          # home-manager config for the current user@host

nix flake check                                              # evaluate all outputs
nix build .#nixosConfigurations.desktop.config.system.build.toplevel
nix build .#homeConfigurations."js@work".activationPackage   # build without activating
```

There is no test suite. Validate changes by building the affected config. **Flakes only see git-tracked files**: `git add` new files before building.

`nix develop` (or direnv via `.envrc`) gives `sops`, `age` and `ssh-to-age`.

## Architecture

- `flake.nix` builds two `pkgs` sets (`pkgs-linux`, `pkgs-darwin`) with `allowUnfree` and an overlay adding:
  - `pkgs.unstable` — nixos-unstable, for packages newer than 26.05.
  - `pkgs.myPackages.*` — every file under `pkgs/` auto-loaded via `packagesFromDirectoryRecursive`; the attribute name is the file name (`pkgs/cue-view.nix` → `pkgs.myPackages.cue-view`). Adding a package is just dropping a file in `pkgs/`.
  - `pkgs.orca-slicer` (Linux overlay only) — taken from a pinned nixpkgs fork (`nixpkgs-orca-slicer` input).
  - The two overlays are duplicated, not shared; change both when touching common overlay logic.
- `myNixosSystem` / `myHomeManagerConfiguration` are the only host constructors. They pass `host` and `inputs` (and `user` for home) as module args, so modules can take `{ host, user, inputs, ... }`.
- NixOS hosts: `hosts/<host>/configuration.nix` imports `hardware-configuration.nix` plus `configuration-common.nix` (shared boot, locale, pipewire, Hyprland + greetd, `js` user, sops password hashes, Steam). `configuration-common.nix` also defines the custom `nix.flake` option (host's checkout path, used for `NH_FLAKE`) — each host sets it.
- Home configs: `hosts/<host>/home.nix` for Linux hosts imports `homeManagerModules/` (`default.nix` → `shell.nix`, `desktop-apps.nix`, `display/`). `default.nix` hardcodes `/home/${user}` and is Linux/Hyprland-oriented, so the **work** host does *not* import it; it imports only `shell.nix` and `alacritty.nix` and overrides settings with `lib.mkForce`.
- `homeManagerModules/display/` (Hyprland, waybar, tofi, hyprpaper) defines custom options that hosts set, e.g. `wayland.windowManager.hyprland.nvidia`, `wayland.windowManager.hyprland.keybinds.volume-step`, `programs.waybar.monitors|workspaces|modules`. Check the module before assuming an option is a stock home-manager one.
- Secrets use sops-nix. Per-host `hosts/{desktop,laptop}/secrets.yaml` are encrypted to the `admin` key plus that host's age key (`.sops.yaml`); they hold the `users/{js,root}/password_hash` values consumed by `configuration-common.nix`. `users.mutableUsers = false`, so passwords only change through these files. `work` has no sops secrets.

## Work host notes

- `hosts/work/CLAUDE.md` is **not** repository guidance: `hosts/work/home.nix` installs it as the global `~/.claude/CLAUDE.md` (via `programs.claude-code.context`). Edit it there, not in `~/.claude`.
- Claude Code settings, hooks, and MCP servers for the work machine are declared under `programs.claude-code` in `hosts/work/home.nix`; `~/.claude` files managed by home-manager are read-only store symlinks.
- Home-manager activation on macOS needs App Management permission for the terminal; if it fails with "permission denied when trying to update apps", the user must run the switch themselves.

## Pull requests

- Branch from up-to-date `master`; never commit or push to `master`.
- Title uses conventional commits with a host/area scope, e.g. `feat(work): ...`, `fix(desktop): ...`.
- Body is a short `## Summary` of bullet points only; no test plan section.
- Open a PR only when the user asks; merge only when the user asks to merge that PR.

## Misc

- `todo.md` is a personal backlog of issues.
