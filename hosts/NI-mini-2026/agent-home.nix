# agent ユーザー（Hermes Agent 用アカウント）の home-manager 設定。
# 人間が agent アカウントにログインして操作することもあるため、main ユーザーと同じシェル環境・パッケージを配る。
# 設定ファイルは main ユーザーの ~/.dotfiles へのリンクなので、編集は main 側で行えば即反映される。
{ ... }: {
  imports = [
    ../../home/packages.nix
    ../../home/shell.nix
  ];

  home.username = "agent";
  home.homeDirectory = "/Users/agent";
  home.stateVersion = "24.11";
}
