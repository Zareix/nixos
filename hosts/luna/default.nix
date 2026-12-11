{...}: {
  imports = [
    ./hardware-configuration.nix
  ];

  zrx = {
    code.enable = true;
    docker.enable = true;
    tailscale.enable = true;
    dyndns.enable = true;
    crowdsec.enable = true;
  };

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    # Auto-reboot if kernel panics or the system hangs headlessly
    kernelParams = [
      "panic=10"
      "oops=panic"
    ];
  };
  systemd.settings.Manager = {
    RuntimeWatchdogSec = "30s";
    RebootWatchdogSec = "10s";
  };

  networking.networkmanager.enable = true;
  networking = {
    interfaces = {
      eno1.ipv4.addresses = [
        {
          address = "192.168.0.99";
          prefixLength = 24;
        }
      ];
    };
    defaultGateway = {
      interface = "eno1";
      address = "192.168.0.1";
    };
  };

  system.stateVersion = "24.05";
}
