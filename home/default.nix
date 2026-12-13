{
  lib,
  pkgs,
  ...
}: {
  imports = [
    ./git.nix
    ./zsh.nix
  ];

  programs.home-manager.enable = true;

  programs.fastfetch = {
    enable = true;
    settings = {
      "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";
      display = {
        separator = "  ";
        color = {
          title = "yellow";
          keys = "blue";
        };
      };
      modules = [
        "title"
        "separator"
        "host"
        "os"
        "cpu"
        "memory"
        {
          type = "disk";
          showReadOnly = false;
        }
        "uptime"
        {
          type = "localip";
          showPrefixLen = false;
        }
        {
          key = "Tailscale IP";
          type = "command";
          shell = lib.getExe pkgs.zsh;
          text = "tailscale ip -4";
        }
      ];
    };
  };

  home.file.".nanorc".text = ''
    set mouse
    set indicator
  '';

  home.stateVersion = "23.11";
}
