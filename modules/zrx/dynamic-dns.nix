{
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.zrx.dyndns;
in {
  options.zrx.dyndns = {
    enable = lib.mkEnableOption "Dynamic DNS updater service.";
  };

  config = lib.mkIf cfg.enable {
    sops.secrets.dynamic-dns-github-token = {
      sopsFile = ../../secrets/luna.yaml;
    };

    systemd.timers."dynamic-dns" = {
      wantedBy = ["timers.target"];
      timerConfig = {
        OnBootSec = "5m";
        OnUnitActiveSec = "5m";
        Unit = "dynamic-dns.service";
      };
    };

    systemd.services."dynamic-dns" = {
      wants = ["network-online.target"];
      after = ["network-online.target"];
      path = with pkgs; [coreutils curl git gnugrep gnused jq];
      script = ''
        set -euo pipefail

        GITHUB_TOKEN=$(tr -d '\r\n' < "$CREDENTIALS_DIRECTORY/github_token")
        if [ -z "$GITHUB_TOKEN" ]; then
          echo "GITHUB_TOKEN is not set" >&2
          exit 1
        fi
        export GITHUB_TOKEN
        export HOME="$STATE_DIRECTORY"

        WORK_DIR="$STATE_DIRECTORY/repo"
        REPO_URL="https://github.com/Zareix/terraform.git"
        GIT_CRED_HELPER='!f() { printf "username=Zareix\npassword=%s\n" "$GITHUB_TOKEN"; }; f'
        GIT_AUTH_ARGS=(
          -c "credential.https://github.com.helper="
          -c "credential.https://github.com.helper=$GIT_CRED_HELPER"
          -c "user.name=Raphaël C."
          -c "user.email=raphcatarino@gmail.com"
        )

        if [ -d "$WORK_DIR/.git" ]; then
          git -C "$WORK_DIR" remote set-url origin "$REPO_URL"
          git -C "$WORK_DIR" "''${GIT_AUTH_ARGS[@]}" pull --ff-only
        else
          git "''${GIT_AUTH_ARGS[@]}" clone "$REPO_URL" "$WORK_DIR"
        fi

        NEW_IP=$(curl -fsS --max-time 15 'https://api.ipify.org?format=json' | jq -r '.ip // empty')
        if ! [[ "$NEW_IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
          echo "Invalid IPv4 address received: '$NEW_IP'" >&2
          exit 1
        fi

        STORED_IP=$(grep -Po '^reverse_proxy_public_ip *= *"\K[^"]*' "$WORK_DIR/terraform.tfvars")

        if [ "$STORED_IP" != "$NEW_IP" ]; then
          echo "IP address changed from $STORED_IP to $NEW_IP. Updating..."
          sed -i -E "s/^(reverse_proxy_public_ip *= *\").*(\")/\1$NEW_IP\2/" "$WORK_DIR/terraform.tfvars"
          git -C "$WORK_DIR" add terraform.tfvars
          git -C "$WORK_DIR" "''${GIT_AUTH_ARGS[@]}" commit -m "chore: Update reverse proxy public IP"
          git -C "$WORK_DIR" "''${GIT_AUTH_ARGS[@]}" push
        else
          echo "IP address unchanged. No update needed."
        fi
      '';
      serviceConfig = {
        Type = "oneshot";
        DynamicUser = true;
        StateDirectory = "dynamic-dns";
        StateDirectoryMode = "0700";
        LoadCredential = "github_token:${config.sops.secrets.dynamic-dns-github-token.path}";
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        NoNewPrivileges = true;
      };
    };
  };
}
