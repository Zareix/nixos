{lib, ...}: {
  zrx = {
    docker.enable = true;
    tailscale.enable = false;
    nfsClient.enable = false;
  };

  # Placeholder defaults so `nix flake check` (and `deploy`) can evaluate this template host
  boot.loader.systemd-boot.enable = lib.mkDefault true;
  fileSystems."/" = {
    device = lib.mkDefault "/dev/null";
    fsType = lib.mkDefault "ext4";
  };
  system.stateVersion = lib.mkDefault "26.11";
}
