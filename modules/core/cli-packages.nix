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
    fastfetch
    ffmpeg
    fzf
    gh
    git-crypt
    git-filter-repo
    go-task
    golangci-lint
    hadolint
    jq
    just
    ncdu
    nixd
    nixfmt
    oha
    opentofu
    rclone
    restic
    ripgrep
    shellcheck
    shfmt
    sops
    sqlc
    statix
    uv
    wget
    zoxide

    pkgs-unstable.wrangler
  ];
}
