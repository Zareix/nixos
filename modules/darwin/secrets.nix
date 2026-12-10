{globals, ...}: {
  sops = {
    age = {
      keyFile = "/Users/${globals.username}/.config/sops/age/keys.txt";
      sshKeyPaths = [];
    };
    gnupg.sshKeyPaths = [];

    secrets = {
      zshenv = {
        sopsFile = ../../secrets/home.yaml;
        path = "/Users/${globals.username}/.zshenv";
        owner = globals.username;
        group = "staff";
        mode = "0600";
      };
      rclone_conf = {
        sopsFile = ../../secrets/home.yaml;
        path = "/Users/${globals.username}/.config/rclone/rclone.conf";
        owner = globals.username;
        group = "staff";
        mode = "0600";
      };
    };
  };
}
