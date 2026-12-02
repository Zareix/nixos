{
  pkgs,
  pkgs-unstable,
  ...
}: {
  environment.systemPackages = with pkgs; [
    alejandra
    age
    bat
    btop
    curl
    direnv
    eza
    fastfetch
    fzf
    gh
    git
    glib
    gnupg
    jq
    nano
    ncdu
    nettools
    nixd
    nixfmt
    nixos-generators
    openssh
    openssl
    rclone
    restic
    rustup
    sops
    stow
    unzip
    zoxide
    zsh

    pkgs-unstable.bun
    (pkgs.python3.withPackages (python-pkgs: [python-pkgs.requests]))
  ];

  programs.nix-ld = {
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
  programs.zsh.enable = true;
  programs.tmux = {
    enable = true;
    clock24 = true;
  };
}
