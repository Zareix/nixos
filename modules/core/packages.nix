{
  pkgs,
  pkgs-unstable,
  ...
}: {
  environment.systemPackages = with pkgs; [
    curl
    git
    glib
    gnupg
    lm_sensors
    nano
    nettools
    nixos-generators
    nvme-cli
    openssh
    openssl
    rustup
    smartmontools
    unzip
    zsh

    pkgs-unstable.bun
    (pkgs.python3.withPackages (python-pkgs: [python-pkgs.requests]))
  ];

  programs = {
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        # Headless Chromium / Chrome (Playwright, T3 browser, etc.)
        alsa-lib
        at-spi2-atk
        at-spi2-core
        atk
        cairo
        cups
        dbus
        expat
        fontconfig
        freetype
        glib
        gtk3
        libGL
        libdrm
        libgbm
        libx11
        libxcb
        libxcomposite
        libxdamage
        libxext
        libxfixes
        libxkbcommon
        libxrandr
        mesa
        nspr
        nss
        pango
        stdenv.cc.cc.lib
        systemd
        zlib
      ];
    };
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
