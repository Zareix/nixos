{...}: {
  homebrew = {
    enable = true;

    # Keep Homebrew declaratively in sync and up to date on switch
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "uninstall";
    };
  };

  # Ensure Homebrew tools stay available in non-interactive shells too
  environment.systemPath = [
    "/opt/homebrew/bin"
    "/opt/homebrew/sbin"
  ];
}
