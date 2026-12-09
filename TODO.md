# TODO — Pistes macOS (`mbp-raphael`)

> [!NOTE]
> Tout ce qui suit est **entièrement optionnel** : aucune décision n'est prise, ce sont simplement des pistes à explorer (ou ignorer) progressivement.

## 1. `direnv` + `nix-direnv` (pour les devshells par projet)

- Activer `programs.direnv` (avec `nix-direnv` et intégration `zsh`) dans `nix-darwin` pour charger automatiquement les futurs `flake.nix` + `.envrc` de projets et garder leurs caches.
- Migrer ensuite progressivement les toolchains encore dans `hosts/mbp-raphael/homebrew.nix` (`go`, `node`, `pnpm`, `openjdk`, `meson`, `jadx`, `platformio`) vers des devshells par projet.

## 2. Réglages système macOS (`system.defaults`)

- Inspecter les préférences actuelles via `defaults read` (Dock, Finder, clavier, trackpad, captures d'écran…) et ne déclarer dans `modules/darwin/` que celles à conserver en cas de réinstallation.

## 3. Inventaire des apps GUI dans Homebrew

- Compléter `homebrew.casks` dans `hosts/mbp-raphael/homebrew.nix` avec les apps installées manuellement dans `/Applications` (`OrbStack`, `Zed`, `Visual Studio Code`, `Warp`, `Raycast`, `Tailscale`, `Google Chrome`, `Discord`, `Notion`, `BetterDisplay`, `CleanShot X`, `Yaak`, `Bitwarden`, `ProtonVPN`, `Moonlight`, `Transmission`, `JetBrains Toolbox`, `Prism Launcher`, etc.).
- Optionnel : déclarer les apps Mac App Store (`Xcode`, `Bear`, `Infuse`, `TestFlight`, `Windows App`, etc.) via `homebrew.masApps` (nécessite `mas`).
- Optionnel : si l'inventaire devient exhaustif, envisager de passer `homebrew.onActivation.cleanup` de `"none"` à `"check"` (ou `"uninstall"`).

## 4. Home Manager, dotfiles & secrets sur macOS

- **Home Manager sur macOS** : décider entre garder `stow-macos.sh` (édition live des dotfiles sans rebuild) ou activer `home-manager.darwinModules.home-manager` (en adaptant `home/raphaelgc.nix` pour `/Users/...` et `home/default.nix` pour séparer `linux` vs `macos`).
- **Secrets (`sops-nix`)** : envisager de brancher `secrets/home.yaml` sur macOS (ex. `rclone.conf`, `.zshenv`) via `~/.config/sops/age/keys.txt`.

## 5. Petit ménage local

- Nettoyer les anciens backups `/etc/*.before-nix-darwin` et `/etc/zshrc.backup-before-nix` une fois la config macOS bien rodée.
- Vérifier le vieux bloc `zerobrew` dans `~/.zshenv` et la ligne `brew shellenv` dans `dotfiles/macos/.zsh/macos.zsh` (désormais redondante avec `nix-darwin`).
