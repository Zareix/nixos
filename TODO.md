# TODO — Pistes macOS (`mbp-raphael`)

> [!NOTE]
> Tout ce qui suit est **entièrement optionnel** : aucune décision n'est prise, ce sont simplement des pistes à explorer (ou ignorer) progressivement.

## 1. Migration progressive vers des devshells par projet

- `programs.direnv` + `nix-direnv` (et intégration `zsh`) sont actifs : migrer progressivement les toolchains encore dans `hosts/mbp-raphael/homebrew.nix` (`go`, `node`, `pnpm`, `openjdk`, `meson`, `jadx`, `platformio`) vers des `flake.nix` + `.envrc` par projet quand pertinent.

## 2. Réglages système macOS (`system.defaults`)

- Inspecter les préférences actuelles via `defaults read` (Dock, Finder, clavier, trackpad, captures d'écran…) et ne déclarer dans `modules/darwin/` que celles à conserver en cas de réinstallation.
