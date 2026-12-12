# agent ユーザー（Hermes Agent 用アカウント）の home-manager 設定。
# 人間が agent アカウントにログインして操作することもあるため、main ユーザーと同じシェル環境・パッケージを配る。
# agent は main の home を読めないため、設定ファイルは Nix store にコピーして配る（編集は make switch 後に反映）。
{ ... }: {
  imports = [
    ../../home/packages.nix
    ../../home/shell.nix
  ];

  home.username = "agent";
  home.homeDirectory = "/Users/agent";
  home.stateVersion = "24.11";
}
