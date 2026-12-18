{...}: {
  imports = [
    ./hardware-configuration.nix
  ];

  zrx = {
    code.enable = true;
    docker.enable = true;
    tailscale.enable = true;
    shareServer = {
      enable = true;
      shareFolder = "/mnt/mass/share";
      ftp.enable = true;
    };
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
      eno1 = {
        ipv4.addresses = [
          {
            address = "192.168.31.205";
            prefixLength = 24;
          }
        ];
        wakeOnLan.enable = true;
      };
    };
    defaultGateway = {
      interface = "eno1";
      address = "192.168.31.1";
    };
  };

  hardware.graphics.enable = true;

  system.stateVersion = "26.05";
}
