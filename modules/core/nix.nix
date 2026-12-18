{
  globals,
  lib,
  pkgs,
  ...
}: {
  nix = {
    optimise.automatic = true;
    settings = {
      trusted-users = [globals.username];
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      keep-outputs = true;
      keep-derivations = true;
      download-buffer-size = 524288000;
    };
  };

  programs = {
    direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
      settings.whitelist.prefix =
        if pkgs.stdenv.hostPlatform.isDarwin
        then ["/Users/${globals.username}/Developer/PROJECTS"]
        else ["/data/dev"];
    };

    nh = {
      enable = true;
      flake = lib.mkDefault "/etc/nixos";
      clean.enable = true;
      clean.extraArgs = "--keep-since 14d --keep 3";
    };

    nix-index-database.comma.enable = true;
  };
}
