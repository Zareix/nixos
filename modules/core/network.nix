{
  meta,
  globals,
  ...
}: {
  networking.firewall.enable = false;

  services.openssh = {
    enable = true;
    settings = {
      X11Forwarding = false;
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      AllowUsers = [globals.username];
    };
    openFirewall = true;
  };

  networking.hostName =
    if meta.hostname == "default"
    then "nixos"
    else meta.hostname;
}
