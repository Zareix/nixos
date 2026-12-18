{
  pkgs,
  pkgs-unstable,
  ...
}: {
  environment.systemPackages = with pkgs; [
    curl
    git
    gnupg
    lm_sensors
    nano
    nettools
    nvme-cli
    openssh
    openssl
    smartmontools
    unzip
    zsh

    pkgs-unstable.bun
    (pkgs.python3.withPackages (python-pkgs: [python-pkgs.requests]))
  ];

  programs = {
    zsh.enable = true;
    tmux = {
      enable = true;
      clock24 = true;
      terminal = "tmux-256color";
      extraConfig = ''
        set -ga terminal-overrides ",*:Tc"
      '';
    };
  };
}
