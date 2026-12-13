{
  config,
  globals,
  inputs,
  lib,
  pkgs,
  ...
}: let
  commonAgentsMd = ./agents/AGENTS.md;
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
  mkSkillFiles = dir:
    lib.mapAttrs' (name: _: {
      name = ".agents/skills/${name}";
      value = {
        source = dir + "/${name}";
        recursive = true;
      };
    }) (lib.filterAttrs (_: type: type == "directory") (builtins.readDir dir));
in {
  home = {
    inherit (globals) username;
    homeDirectory =
      if pkgs.stdenv.hostPlatform.isDarwin
      then "/Users/${globals.username}"
      else "/home/${globals.username}";

    file = lib.mkMerge [
      (mkSkillFiles ./agents/skills)
      (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (mkSkillFiles ./agents/skills-darwin))
      {
        ".agents/AGENTS.md".source = commonAgentsMd;
        ".agents/PONYTAIL.md".source = ponytailFile;
        ".gemini/config/AGENTS.md".source = lib.mkDefault baseAgentsFile;
        ".gemini/config/skills".source = skillsLink;
        ".gemini/config/skills.json".text = builtins.toJSON {
          entries = [
            {path = "~/.agents/skills";}
          ];
        };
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
