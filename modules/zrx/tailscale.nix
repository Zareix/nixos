{
  pkgs-unstable,
  lib,
  config,
  ...
}
: let
  cfg = config.zrx.tailscale;
in {
  options.zrx.tailscale = {
    enable = lib.mkEnableOption "Tailscale client.";
  };

  config = lib.mkIf cfg.enable {
    services = {
      tailscale = {
        enable = true;
        package = pkgs-unstable.tailscale;
        extraUpFlags = ["--stateful-filtering=false"];
        openFirewall = true;
      };
      resolved.settings.Resolve.DNSStubListener = false;
    };
  };
}
