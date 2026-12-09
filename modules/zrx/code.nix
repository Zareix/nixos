{
  pkgs,
  pkgs-unstable,
  inputs,
  globals,
  config,
  lib,
  ...
}: let
  cfg = config.zrx.code;
  commonAgentsMd = inputs.dotfiles + "/agents/.agents/AGENTS.md";
  hostAgentsMd = ../../home/agents/HOST.md;
  combinedAgentsMd = ''
    ${builtins.readFile commonAgentsMd}

    ${builtins.readFile hostAgentsMd}
  '';
in {
  options.zrx.code = {
    enable = lib.mkEnableOption "AI coding agents (OpenCode, Antigravity CLI) and T3 Code prerequisites.";
  };

  config = lib.mkIf cfg.enable {
    environment.localBinInPath = true;
    environment.variables.T3CODE_CLOUDFLARED_PATH = "${pkgs.cloudflared}/bin/cloudflared";
    environment.systemPackages = [
      pkgs.nodejs
      pkgs.cloudflared
    ];

    users.users.${globals.username}.linger = true;

    systemd.user.settings.Manager.DefaultEnvironment =
      ''"T3CODE_CLOUDFLARED_PATH=${pkgs.cloudflared}/bin/cloudflared"'';

    home-manager.users.${globals.username} = hm: {
      dotfiles.packages = ["agents"];

      home.file.".agents/HOST.md".source = hostAgentsMd;
      home.file.".gemini/config/skills".source =
        hm.config.lib.file.mkOutOfStoreSymlink "${hm.config.home.homeDirectory}/.agents/skills";

      programs.opencode = {
        enable = true;
        package = pkgs-unstable.opencode;
        settings = {
          autoupdate = false;
          instructions = [
            "~/.agents/AGENTS.md"
            "~/.agents/HOST.md"
          ];
        };
      };

      programs.antigravity-cli = {
        enable = true;
        package = pkgs-unstable.antigravity-cli;
        context.AGENTS = combinedAgentsMd;
      };
    };
  };
}
