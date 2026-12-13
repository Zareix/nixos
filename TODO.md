# TODO — Pistes macOS (`mbp-raphael`)

> [!NOTE]
> Tout ce qui suit est **entièrement optionnel** : aucune décision n'est prise, ce sont simplement des pistes à explorer (ou ignorer) progressivement.

## 1. Migration progressive vers des devshells par projet

- `programs.direnv` + `nix-direnv` (et intégration `zsh`) sont actifs : `pnpm`, `openjdk`, `meson` et `jadx` ont été retirés de `hosts/mbp-raphael/homebrew.nix`, `node` (+ `bun`) reste en global. Il reste `go` (devshells prêts sur `dockstack`, `gitwatcher`, `gitsaver`) et `platformio` à sortir au fur et à mesure.

## 2. Réglages système macOS (`system.defaults`)

- Inspecter les préférences actuelles via `defaults read` (Dock, Finder, clavier, trackpad, captures d'écran…) et ne déclarer dans `modules/darwin/` que celles à conserver en cas de réinstallation.
