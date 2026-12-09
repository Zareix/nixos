{pkgs-unstable, ...}: {
  imports = [
    ./homebrew.nix
  ];

  environment.systemPackages = [
    pkgs-unstable.opencode
  ];

  system.stateVersion = 6;
}
