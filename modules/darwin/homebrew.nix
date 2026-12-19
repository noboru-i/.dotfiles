{ ... }: {
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      cleanup = "zap";
    };
    taps = [
    ];
    brews = [
      "cocoapods"
      "mise" # CLI は原則 Nix 管理だが、nixpkgs 版はバイナリキャッシュが無いとソースビルドになり make switch が遅いため例外的に Homebrew で管理する。
      "python@3.14" # gcloud-cli cask の依存。明示しないと cleanup が依存 formula を消そうとして失敗する。
    ];
    casks = [
      "1password"
      "android-studio"
      "chatgpt"
      "claude"
      "codex" # CLI は原則 Nix 管理だが、nixpkgs の追従が遅いため例外的に Homebrew cask で管理する。
      "dropbox"
      "font-hack-nerd-font"
      "font-hackgen"
      "gcloud-cli"
      "ghostty"
      "google-chrome"
      "google-japanese-ime"
      "imageoptim"
      "obsidian"
      "rancher"
      "raspberry-pi-imager"
      "raycast"
      "slack"
      "visual-studio-code"
      "zoom"
    ];
    # masApps は nix-darwin の mas get バグにより無効化中 (mas install が正しいコマンド)
    # 以下は App Store から手動インストール:
    #   Keynote (409183694), LINE (539883307), Numbers (409203825)
    #   Transporter (1450874784), Xcode (497799835)
    masApps = {};
  };
}
