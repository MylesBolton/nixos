# Project Overview

This repository is a NixOS and Home Manager configuration for multiple systems and users, structured as a Nix Flake using `snowfall-lib`.

## Repository Structure

- `/systems/<arch>/<host>/`: Machine-specific NixOS configurations (hardware, networking, enabled system roles).
- `/homes/<arch>/<user>@<host>/`: User-specific Home Manager configurations (user roles, apps, dotfiles).
- `/modules/nixos/`: Reusable system-level NixOS modules, organized into roles (e.g., `desktop`, `server`, `gaming`).
- `/modules/home/`: Reusable user-level Home Manager modules, organized into roles.
- `/packages/`: Custom and overridden Nix packages.
- `/lib/`: Custom helper functions exposed via `snowfall-lib`.

## Key Tooling

- `snowfall-lib`: Auto-discovers systems, homes, modules, packages, and library functions based on directory structure.
- `disko`: Declarative disk partitioning and formatting.
- `stylix`: System-wide theming and styling.
- `agenix`: Declarative secret management (`modules/nixos/services/agenix`).
- `comin`: GitOps-style automatic deployment (`modules/nixos/services/comin`).

# Verification & Build Commands

**Do not run `sudo nixos-rebuild switch` or `home-manager switch` to test changes.** Use `build` and `check` commands instead so you do not mutate the live host.

## 1. Stage New Files First

Nix Flakes ignore untracked files. Whenever you create a new `.nix` file, stage it before building or checking:

```sh
git add -N <path/to/new-file.nix>
```

## 2. Format & Validate

```sh
# Format all Nix files (uses nixfmt)
nix fmt
# Run flake checks
nix flake check
```

## 3. Dry-Build Specific Targets

- **NixOS host** (replace `laptop-02` with a host from `/systems/x86_64-linux/`):
  ```sh
  nixos-rebuild build --flake .#laptop-02
  ```
- **Home Manager profile** (replace `jj@laptop-02` with a profile from `/homes/x86_64-linux/`):
  ```sh
  home-manager build --flake .#jj@laptop-02
  ```

## Applying Changes (For Human Reference Only)

```sh
sudo nixos-rebuild switch --flake .#laptop-02
home-manager switch --flake .#jj@laptop-02
```

# Coding Conventions & Rules

- **Prefer Modules Over Inline Config:** Add new functionality as a reusable module under `/modules/nixos` or `/modules/home` rather than hardcoding it in `/systems` or `/homes`.
- **Group by Roles:** Compose related modules into roles (e.g., `roles.dev`, `roles.gaming`) so hosts and users can toggle them cleanly.
- **Respect the System vs. User Boundary:**
  - Kernel, boot, hardware, networking, and system services belong in `/modules/nixos`.
  - Dotfiles, user applications, and user-level themes belong in `/modules/home`.
- **Check Existing Options First:** Common defaults (such as boot settings and `stateVersion`) are already defined in shared modules. Inspect existing module `options` before setting values in host or home files.
- **Always Format:** Run `nix fmt` before finishing any task.

# Strict Boundaries (Do Not Violate)

- **Secrets:** Never write plaintext secrets to the repository, and do not manually edit encrypted `.age` files. Follow the pattern in `modules/nixos/services/agenix`.
- **Lockfile:** Do not run `nix flake update` or modify `flake.lock` unless explicitly requested.
- **State Versions:** Never change `system.stateVersion` or `home.stateVersion` on existing hosts/users.
- **Disko Configs:** Do not modify `disko` partitioning layouts unless explicitly asked.
