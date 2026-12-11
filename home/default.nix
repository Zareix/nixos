{
  lib,
  pkgs,
  inputs,
  ...
}: {
  programs.home-manager.enable = true;

  imports = [inputs.dotfiles.homeManagerModules.default];

  dotfiles = {
    enable = true;
    packages =
      ["git" "nano" "fastfetch" "powerlevel10k" "zsh"]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux ["linux"]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin ["macos"];
  };

  home.stateVersion = "23.11";
}
