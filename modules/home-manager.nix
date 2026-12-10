{
  globals,
  lib,
  pkgs,
  ...
}: {
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupFileExtension = "ha-bak";
  home-manager.users =
    {
      ${globals.username} = {
        imports = [
          ../home
          ../home/${globals.username}.nix
        ];
      };
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
      root = {
        imports = [
          ../home
          ../home/root.nix
        ];
      };
    };
}
