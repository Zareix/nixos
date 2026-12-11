{
  globals,
  lib,
  config,
  ...
}: let
  cfg = config.zrx.shareServer;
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
          ${cfg.shareFolder} *(rw,insecure,async,no_subtree_check,all_squash,anonuid=1000,anongid=1000,fsid=0)
        '';
      };

      # Run `sudo smbpasswd -a my_user` to add user
      samba = {
        enable = true;
        settings = {
          global = {
            "security" = "user";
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
        userlistEnable = true;
        userlist = [globals.username];
        extraConfig = ''
          local_umask=022
          pasv_min_port=50000
          pasv_max_port=50100
        '';
      };
    };
    security.pam.services.vsftpd = lib.mkIf cfg.ftp.enable {};
  };
}
