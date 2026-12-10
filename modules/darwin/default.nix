{
  inputs,
  globals,
  ...
}: {
  imports = [
    ../core/nix.nix
    ../core/cli-packages.nix
    ./homebrew.nix
    ./secrets.nix
  ];

  nixpkgs.config.allowUnfree = true;

  nix.settings.trusted-users = ["root"];

  programs.nh.flake = "/Users/${globals.username}/nixos";

  system.primaryUser = globals.username;
  users.users.${globals.username}.home = "/Users/${globals.username}";

  # Keeps Nix in PATH across macOS updates via /etc/zshrc & /etc/zprofile
  programs.zsh.enable = true;

  # Preserve Touch ID for sudo
  security.pam.services.sudo_local.touchIdAuth = true;

  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
}
