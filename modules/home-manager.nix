{
  globals,
  lib,
  pkgs,
  ...
}: {
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-bak";
    users =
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
  };
}
