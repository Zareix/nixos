{
  globals,
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.zrx.shareServer;
  ftpUser = "ftpuser";
  nfsOpts = "(rw,insecure,async,no_subtree_check,all_squash,anonuid=1000,anongid=1000,fsid=0)";
in {
  options.zrx.shareServer = {
    enable = lib.mkEnableOption "Share server (NFS + Samba).";
    shareFolder = lib.mkOption {
      type = lib.types.str;
      default = "/srv/share";
      description = "Folder to share.";
    };
    ftp.enable = lib.mkEnableOption "FTP server (vsftpd) on the share folder, e.g. for Reolink cameras.";
  };

  config = lib.mkIf cfg.enable {
    services = {
      nfs.server = {
        enable = true;
        statdPort = 4000;
        lockdPort = 4001;
        mountdPort = 4002;
        exports = ''
          ${cfg.shareFolder} 192.168.31.0/24${nfsOpts} 100.64.0.0/10${nfsOpts} fd7a:115c:a1e0::/48${nfsOpts}
        '';
      };

      # Run `sudo smbpasswd -a my_user` to add user
      samba = {
        enable = true;
        settings = {
          global = {
            "security" = "user";
            "server min protocol" = "SMB3";
            "smb encrypt" = "required";
            "bind interfaces only" = "yes";
            "interfaces" = "eno1 tailscale0 lo";
            "hosts allow" = "192.168.31. 100.64.0.0/255.192.0.0 127.0.0.1 localhost";
            "hosts deny" = "0.0.0.0/0";
          };
          share = {
            path = cfg.shareFolder;
            browseable = "yes";
            "read only" = "no";
            "guest ok" = "no";
            "create mask" = "0644";
            "directory mask" = "0755";
            "force user" = globals.username;
            "force group" = globals.username;
          };
        };
      };

      vsftpd = lib.mkIf cfg.ftp.enable {
        enable = true;
        localUsers = true;
        writeEnable = true;
        localRoot = cfg.shareFolder;
        chrootlocalUser = true;
        allowWriteableChroot = true;
        userlistEnable = true;
        userlist = [ftpUser];
        forceLocalLoginsSSL = true;
        forceLocalDataSSL = true;
        rsaCertFile = "/var/lib/vsftpd/cert.pem";
        rsaKeyFile = "/var/lib/vsftpd/key.pem";
        extraConfig = ''
          require_ssl_reuse=NO
          check_shell=NO
          local_umask=002
          pasv_min_port=50000
          pasv_max_port=50100
        '';
      };
    };

    users.users.${ftpUser} = lib.mkIf cfg.ftp.enable {
      isSystemUser = true;
      group = "users";
      home = cfg.shareFolder;
      createHome = false;
      hashedPasswordFile = config.sops.secrets.ftpHashedPassword.path;
    };

    sops.secrets.ftpHashedPassword = lib.mkIf cfg.ftp.enable {
      sopsFile = ../../secrets/common.yaml;
      neededForUsers = true;
    };

    systemd.services.vsftpd.preStart = lib.mkIf cfg.ftp.enable ''
      if [ ! -f /var/lib/vsftpd/cert.pem ] || [ ! -f /var/lib/vsftpd/key.pem ]; then
        ${pkgs.coreutils}/bin/install -d -m 0700 /var/lib/vsftpd
        ${pkgs.openssl}/bin/openssl req -x509 -nodes -newkey rsa:2048 -days 3650 \
          -keyout /var/lib/vsftpd/key.pem \
          -out /var/lib/vsftpd/cert.pem \
          -subj "/CN=${config.networking.hostName}"
        ${pkgs.coreutils}/bin/chmod 0600 /var/lib/vsftpd/key.pem /var/lib/vsftpd/cert.pem
      fi
    '';

    security.pam.services.vsftpd = lib.mkIf cfg.ftp.enable {};
  };
}
