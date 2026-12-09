{...}: {
  homebrew = {
    taps = [
      "abue-ammar/tinycast"
      "anomalyco/tap"
      "xykong/tap"
    ];

    brews = [
      "bash"
      "curl"
      "go"
      "jadx"
      "libpq"
      "librsvg"
      "libusb"
      "meson"
      "mole"
      "node"
      "openjdk"
      "platformio"
      "pnpm"
      "swift-format"
      "swiftlint"
      "wimlib"
    ];

    casks = [
      "anomalyco/tap/hex"
      "dockdoor"
      "font-geist"
      "font-geist-mono"
      "font-geist-mono-nerd-font"
      "font-monaspace"
      "font-monaspace-nf"
      "homebrew-app"
      "markdown-preview"
      "swiftformat-for-xcode"
      "thaw"
      "tinycast"
    ];
  };
}
