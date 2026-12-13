# AGENTS.md

Nix Flake managing NixOS Linux servers (`x86_64-linux`) and macOS Apple Silicon (`aarch64-darwin`) via `nix-darwin`, Home Manager, and `sops-nix`.

## Architecture

- `flake.nix` / `flake.lock`:
  - Inputs: `nixpkgs` (`nixos-26.11`), `nixpkgs-darwin` (`nixpkgs-26.11`), `nixpkgs-unstable`, `nix-darwin` (`nix-darwin-26.11`), `home-manager` (`release-26.11`), `sops-nix`, `nix-index-database`, `deploy-rs`, `ponytail`.
  - Outputs: `nixosConfigurations` (`default`, `luna`, `jupiter`), `darwinConfigurations` (`mbp-raphael`), `deploy` (`luna`, `jupiter` with `remoteBuild = true`), and `checks.<system>` (`alejandra`, `statix`, `deadnix`, plus `deploy-rs` checks on `x86_64-linux`).
- `vars.nix`: shared globals (`username = "raphaelgc"`).
- `modules/common.nix`: recursively auto-imports all `.nix` files in `modules/core/` and `modules/zrx/` on every NixOS host. Any new file placed in those directories is automatically loaded by all NixOS hosts.
- `modules/core/`:
  - Shared (NixOS + macOS): `nix.nix` (Nix settings, `direnv`/`nix-direnv`, `nh`, & `nix-index-database` + `comma` config), `cli-packages.nix` (cross-platform CLI tools).
  - NixOS-only: `packages.nix` (Linux tools, `nix-ld`, `tmux`, `zsh`), `user.nix`, `network.nix`, `locale.nix`, `secrets.nix`.
- `modules/zrx/`: opt-in NixOS feature modules (`zrx.code`, `zrx.crowdsec`, `zrx.docker`, `zrx.dyndns`, `zrx.shareServer`, `zrx.tailscale`).
- `modules/darwin/`: macOS `nix-darwin` base (`default.nix` imports `../core/nix.nix`, `../core/cli-packages.nix`, `./homebrew.nix`, `./secrets.nix`; sets `programs.nh.flake`, Touch ID for `sudo`, and `programs.zsh`).
- `hosts/<name>/`: host-specific configuration (`luna`, `jupiter`, `default`, `mbp-raphael` with `homebrew.nix`).
- `home/` & `modules/home-manager.nix`: Home Manager configuration shared between NixOS and macOS (`home/default.nix` configures `fastfetch`, `nano`, and imports `home/git.nix` + `home/zsh.nix` with Powerlevel10k assets in `home/zsh/`; `home/raphaelgc.nix` deploys `home/agents/` instructions, cross-platform + Darwin skills, and AI agent symlinks for Gemini, Claude, Codex, and OpenCode). On NixOS hosts with `zrx.code.enable = true`, `home/agents/HOST.md` is also deployed and combined into the agent instructions files.
- `secrets/` & `.sops.yaml`: `sops-nix` encrypted secrets (`common.yaml`, `home.yaml`), deployed on NixOS (`modules/core/secrets.nix`) and macOS (`modules/darwin/secrets.nix`, deploying `.zshenv` and `rclone.conf` via `~/.config/sops/age/keys.txt`).

## Commands

- **Format Nix files**: `alejandra .` (format modified `.nix` files before finishing).
- **Lint Nix files**: `statix check .` and `deadnix --fail .` (configured via `statix.toml`; also exposed as `nix build --no-link .#checks.aarch64-darwin.statix .#checks.aarch64-darwin.deadnix`).
- **Track new files for flakes**: `git add -N <file>` (Nix flakes ignore untracked files).
- **Dry-build macOS host**:
  ```sh
  nix build --no-link .#darwinConfigurations.mbp-raphael.system
  ```
- **Apply macOS host**:
  ```sh
  nh darwin switch
  ```
- **Verify Brewfile on macOS**:
  ```sh
  brew bundle check --no-upgrade --file <(nix eval --raw .#darwinConfigurations.mbp-raphael.config.homebrew.brewfile)
  ```
- **Verify NixOS host evaluation** (works from macOS):
  ```sh
  nix eval --raw .#nixosConfigurations.luna.config.system.build.toplevel.drvPath
  nix eval --raw .#nixosConfigurations.jupiter.config.system.build.toplevel.drvPath
  ```
  *(Note: `default` is a minimal template host using `lib.mkDefault` placeholders for root filesystem/bootloader so `nix flake check` succeeds.)*
- **Run all flake checks**: `nix flake check` (runs `statix`, `deadnix`, and evaluates all NixOS configurations).
- **Deploy NixOS hosts remotely** (from macOS or another host, builds on target):
  ```sh
  deploy              # all NixOS hosts (luna, jupiter)
  deploy .#luna       # single host
  ```
- **Apply NixOS host locally** (on the Linux host in `/etc/nixos`): `nh os switch .`
- **Update a single input** (e.g. `ponytail`): `nix flake update ponytail`

## Conventions & Guardrails

- **Package placement**:
  - Cross-platform CLI tools → `modules/core/cli-packages.nix`
  - Linux-only / NixOS server tools → `modules/core/packages.nix`
  - macOS-only Nix packages → `hosts/mbp-raphael/default.nix`
  - macOS GUI apps (casks), fonts, local C libs, Xcode/Swift tools → `hosts/mbp-raphael/homebrew.nix`
- **Homebrew activation**: `homebrew.onActivation` is set to `autoUpdate = true`, `upgrade = true`, and `cleanup = "uninstall"` (declarative sync without wiping app preferences in `~/Library`).
- **Darwin compatibility**: never import Linux-only modules (`modules/core/packages.nix`, `modules/zrx/*`, `modules/common.nix`) into `modules/darwin/`.
- **Secrets**: never commit plaintext secrets (CI runs `.github/workflows/gitleaks.yml`). Edit encrypted files with `sops secrets/<file>.yaml` (`SOPS_AGE_KEY_FILE=$HOME/.config/sops/age/keys.txt`).
- **Commits**: Conventional Commits in French (`feat(scope): ...`, `fix(scope): ...`, `refactor(scope): ...`, `chore(deps): ...`).
