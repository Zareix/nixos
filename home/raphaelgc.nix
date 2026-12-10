{
  config,
  globals,
  lib,
  pkgs,
  ...
}: let
  agentsMdLink =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.agents/AGENTS.md";
  skillsLink =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.agents/skills";
in {
  dotfiles.packages = ["agents"];

  home = {
    username = globals.username;
    homeDirectory =
      if pkgs.stdenv.hostPlatform.isDarwin
      then "/Users/${globals.username}"
      else "/home/${globals.username}";

    file = lib.mkMerge [
      {
        ".gemini/config/AGENTS.md".source = lib.mkDefault agentsMdLink;
        ".gemini/config/skills".source = skillsLink;
        ".claude/CLAUDE.md".source = lib.mkDefault agentsMdLink;
        ".claude/skills".source = skillsLink;
        ".codex/AGENTS.md".source = lib.mkDefault agentsMdLink;
      }
      (lib.mkIf (!config.programs.antigravity-cli.enable) {
        ".gemini/AGENTS.md".source = agentsMdLink;
      })
      (lib.mkIf (!config.programs.opencode.enable) {
        ".config/opencode/AGENTS.md".source = agentsMdLink;
      })
    ];
  };
}
