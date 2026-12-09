{...}: {
  homebrew = {
    enable = true;

    # Keep switches fast and non-destructive while migrating progressively
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "none";
    };
  };

  # Ensure Homebrew tools stay available in non-interactive shells too
  environment.systemPath = [
    "/opt/homebrew/bin"
    "/opt/homebrew/sbin"
  ];
}
