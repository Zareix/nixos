{globals, ...}: {
  sops.secrets = {
    hashedPassword = {
      sopsFile = ../../secrets/common.yaml;
      neededForUsers = true;
    };

    zshenv = {
      sopsFile = ../../secrets/home.yaml;
      path = "/home/${globals.username}/.zshenv";
      owner = globals.username;
      mode = "0600";
    };

    rclone_conf = {
      sopsFile = ../../secrets/home.yaml;
      path = "/home/${globals.username}/.config/rclone/rclone.conf";
      owner = globals.username;
      mode = "0600";
    };
  };
}
