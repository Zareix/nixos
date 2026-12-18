{lib, ...}: {
  imports =
    lib.filesystem.listFilesRecursive ./zrx
    ++ lib.filesystem.listFilesRecursive ./core;

  services.journald.settings.Journal = {
    SystemMaxUse = "500M";
    MaxRetentionSec = "14day";
  };

  services.fstrim.enable = true;

  zramSwap = {
    enable = true;
    memoryPercent = 25;
  };
}
