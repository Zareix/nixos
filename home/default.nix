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

  home = {
    packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux (with pkgs; [
      docker-buildx
    ]);

    file = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      ".docker/cli-plugins/docker-buildx".source = "${pkgs.docker-buildx}/libexec/docker/cli-plugins/docker-buildx";
    };

    stateVersion = "23.11";
  };
}
