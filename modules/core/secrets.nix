{
  config,
  globals,
  lib,
  pkgs,
  ...
}: let
  homeDir = "/home/${globals.username}";
  ghConfigDir = "${homeDir}/.config/gh";
  ghHostsPath = "${ghConfigDir}/hosts.yml";
in {
  sops.secrets = {
    hashedPassword = {
      sopsFile = ../../secrets/common.yaml;
      neededForUsers = true;
    };

    zshenv = {
      sopsFile = ../../secrets/home.yaml;
      path = "${homeDir}/.zshenv";
      owner = globals.username;
      mode = "0600";
    };

    rclone_conf = {
      sopsFile = ../../secrets/home.yaml;
      path = "${homeDir}/.config/rclone/rclone.conf";
      owner = globals.username;
      mode = "0600";
    };
  };

  # Derive ~/.config/gh/hosts.yml from the sops-decrypted ~/.zshenv GITHUB_TOKEN so
  # `gh` and `git` work everywhere (T3 Code, systemd user services, bash, zsh) without
  # exporting GITHUB_TOKEN globally or duplicating the token in secrets/home.yaml.
  system.activationScripts.ghHosts = lib.stringAfter ["setupSecrets" "users"] ''
    zshenv="${config.sops.secrets.zshenv.path}"
    if [ -r "$zshenv" ]; then
      token=$(${pkgs.gawk}/bin/awk -F= '/^(export[[:space:]]+)?GITHUB_TOKEN=/{
        sub(/^[^=]*=/, "")
        gsub(/^[[:space:]]+|[[:space:]]+$/, "")
        gsub(/^["\047]|["\047]$/, "")
        print
        exit
      }' "$zshenv")
      if [ -n "$token" ]; then
        ${pkgs.coreutils}/bin/install -d -m 0755 -o ${globals.username} -g users "${homeDir}/.config"
        ${pkgs.coreutils}/bin/install -d -m 0700 -o ${globals.username} -g users "${ghConfigDir}"
        tmp=$(${pkgs.coreutils}/bin/mktemp "${ghConfigDir}/.hosts.yml.XXXXXX")
        if printf 'github.com:\n    git_protocol: https\n    oauth_token: %s\n    user: Zareix\n' "$token" > "$tmp" \
          && ${pkgs.coreutils}/bin/chown ${globals.username}:users "$tmp" \
          && ${pkgs.coreutils}/bin/chmod 0600 "$tmp" \
          && ${pkgs.coreutils}/bin/rm -f "${ghHostsPath}" \
          && ${pkgs.coreutils}/bin/mv "$tmp" "${ghHostsPath}"; then
          :
        else
          ${pkgs.coreutils}/bin/rm -f "$tmp"
        fi
      fi
    fi
  '';
}
