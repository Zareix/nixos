{
  lib,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
in {
  programs.git = {
    enable = true;

    ignores = [
      "Icon?"
      ".DS_Store"
      "**/.claude/settings.local.json"
    ];

    settings = {
      user =
        {
          name = "Raphaël C.";
          email = "raphcatarino@gmail.com";
        }
        // lib.optionalAttrs isDarwin {
          signingkey = "~/.ssh/ssh_key.pub";
        };

      core.ignorecase = false;
      init.defaultBranch = "main";
      pull.rebase = false;

      gpg = {
        program = "gpg";
        format =
          if isDarwin
          then "ssh"
          else "openpgp";
        ssh =
          {
            program = "ssh-keygen";
          }
          // lib.optionalAttrs isDarwin {
            allowedSignersFile = "~/.ssh/allowed_signers";
          };
      };

      commit.gpgSign = isDarwin;
      tag.forceSignAnnotated = false;

      credential =
        {
          "https://github.com".helper = ["" "!gh auth git-credential"];
          "https://gist.github.com".helper = ["" "!gh auth git-credential"];
        }
        // lib.optionalAttrs isDarwin {
          helper = "osxkeychain";
        };
    };
  };
}
