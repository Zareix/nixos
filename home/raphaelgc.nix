{
  config,
  globals,
  inputs,
  lib,
  pkgs,
  ...
}: let
  commonAgentsMd = inputs.dotfiles + "/agents/.agents/AGENTS.md";
  ponytailLiteMd = import ./agents/ponytail-lite.nix {
    inherit lib;
    inherit (inputs) ponytail;
  };
  ponytailFile = pkgs.writeText "PONYTAIL.md" "${ponytailLiteMd}\n";
  baseAgentsFile = pkgs.writeText "AGENTS.md" ''
    ${builtins.readFile commonAgentsMd}

    ${ponytailLiteMd}
  '';
  skillsLink =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.agents/skills";
in {
  dotfiles.packages = ["agents"];

  home = {
    inherit (globals) username;
    homeDirectory =
      if pkgs.stdenv.hostPlatform.isDarwin
      then "/Users/${globals.username}"
      else "/home/${globals.username}";

    file = lib.mkMerge [
      {
        ".agents/PONYTAIL.md".source = ponytailFile;
        ".gemini/config/AGENTS.md".source = lib.mkDefault baseAgentsFile;
        ".gemini/config/skills".source = skillsLink;
        ".claude/CLAUDE.md".source = lib.mkDefault baseAgentsFile;
        ".claude/skills".source = skillsLink;
        ".codex/AGENTS.md".source = lib.mkDefault baseAgentsFile;
      }
      (lib.mkIf (!config.programs.antigravity-cli.enable) {
        ".gemini/AGENTS.md".source = baseAgentsFile;
      })
      (lib.mkIf (!config.programs.opencode.enable) {
        ".config/opencode/AGENTS.md".source = baseAgentsFile;
      })
    ];
  };
}
