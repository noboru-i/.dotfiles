{ pkgs, username, ... }: {
  imports = [ ../../modules/darwin ];

  # ホスト固有の設定があればここに追加
  # homebrew のリストは modules/darwin/homebrew.nix の共通リストに連結される
  homebrew.brews = [
    "hermes-agent" # CLI は原則 Nix 管理だが、nixpkgs に存在しないため例外的に Homebrew で管理する。
  ];
  homebrew.casks = [
    "bambu-studio"
    "blender" # /Applications に入るため agent からも使える
    "hermes-desktop"
  ];

  # lima: Apple Virtualization.framework 上で Linux VM を動かすため。
  # voicevox-engine: 音声合成の HTTP サーバー（GUI エディタは含まない）。
  # 他ユーザー（agent）や launchd の plist からも参照できるよう、home-manager ではなく
  # システムパッケージにして /run/current-system/sw/bin/ 以下の安定したパスで提供する。
  # （nix store の絶対パスを plist に書くと、更新や GC のたびに壊れるため）
  environment.systemPackages = with pkgs; [
    lima
    voicevox-engine
  ];

  # agent ユーザーにも home-manager でシェル設定・パッケージを配る（make switch 時に一緒に適用される）。
  # ユーザー自体は手動で作成済みのため knownUsers には入れず、nix-darwin にはユーザーを作成・変更させない。
  users.users.agent.home = "/Users/agent";
  home-manager.users.agent = import ./agent-home.nix;

  # Hermes Agent の gateway を常時稼働させるため、システムをスリープさせない（ディスプレイは対象外）
  power.sleep.computer = "never";
}
