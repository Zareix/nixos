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
  commonAgentsMd = ../../home/agents/AGENTS.md;
  ponytailLiteMd = import ../../home/agents/ponytail-lite.nix {
    inherit lib;
    inherit (inputs) ponytail;
  };
  hostAgentsMd = ../../home/agents/HOST.md;
  combinedAgentsMd = ''
    ${builtins.readFile commonAgentsMd}

    ${ponytailLiteMd}

    ${builtins.readFile hostAgentsMd}
  '';
  combinedAgentsFile = pkgs.writeText "AGENTS.md" combinedAgentsMd;
in {
  options.zrx.code = {
    enable = lib.mkEnableOption "AI coding agents (OpenCode, Antigravity CLI) and T3 Code prerequisites.";
  };

  config = lib.mkIf cfg.enable {
    environment = {
      localBinInPath = true;
      variables.T3CODE_CLOUDFLARED_PATH = "${pkgs.cloudflared}/bin/cloudflared";
      systemPackages = [
        pkgs.nodejs
        pkgs.cloudflared
      ];
    };

    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        # Headless Chromium / Chrome (Playwright, T3 browser, etc.)
        alsa-lib
        at-spi2-atk
        at-spi2-core
        atk
        cairo
        cups
        dbus
        expat
        fontconfig
        freetype
        glib
        gtk3
        libGL
        libdrm
        libgbm
        libx11
        libxcb
        libxcomposite
        libxdamage
        libxext
        libxfixes
        libxkbcommon
        libxrandr
        mesa
        nspr
        nss
        pango
        stdenv.cc.cc.lib
        systemd
        zlib
      ];
    };

    users.users.${globals.username}.linger = true;

    systemd.user.settings.Manager.DefaultEnvironment = ''"T3CODE_CLOUDFLARED_PATH=${pkgs.cloudflared}/bin/cloudflared"'';

    home-manager.users.${globals.username} = {
      home.file = {
        ".agents/HOST.md".source = hostAgentsMd;
        ".gemini/config/AGENTS.md".source = combinedAgentsFile;
        ".claude/CLAUDE.md".source = combinedAgentsFile;
        ".codex/AGENTS.md".source = combinedAgentsFile;
      };

      programs.opencode = {
        enable = true;
        package = pkgs-unstable.opencode;
        settings = {
          autoupdate = false;
          instructions = [
            "~/.agents/AGENTS.md"
            "~/.agents/PONYTAIL.md"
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
