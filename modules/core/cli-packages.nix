{
  pkgs,
  pkgs-unstable,
  ...
}: {
  # Cross-platform CLI tools shared between NixOS and macOS
  environment.systemPackages = with pkgs; [
    _7zz
    act
    age
    alejandra
    bat
    bitwarden-cli
    btop
    deadnix
    deploy-rs
    eza
    ffmpeg
    fzf
    gh
    git-crypt
    git-filter-repo
    go-task
    jq
    just
    ncdu
    nixd
    oha
    rclone
    restic
    ripgrep
    shellcheck
    shfmt
    sops
    statix
    uv
    wget

    pkgs-unstable.wrangler
  ];
}
