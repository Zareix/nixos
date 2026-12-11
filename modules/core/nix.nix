{
  globals,
  lib,
  ...
}: {
  nix.settings = {
    trusted-users = [globals.username];
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    keep-outputs = true;
    keep-derivations = true;
    download-buffer-size = 524288000;
  };

  programs = {
    direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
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
