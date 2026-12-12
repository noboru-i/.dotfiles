# シェル（zsh）と mise の設定。main ユーザーのほか、ホストによっては他ユーザー（例: NI-mini-2026 の agent）にも配る。
# - main ユーザー（specialArgs の username）: ~/.dotfiles への mkOutOfStoreSymlink（編集が即反映される）
# - それ以外のユーザー: Nix store にコピーしたものを配る（make switch 後に反映）。
#   他ユーザーは main の home を読めない（読ませない）ため。docs/adr/0002 参照。
{ pkgs, config, username, ... }:
let
  isMainUser = config.home.username == username;
  link = path:
    if isMainUser
    then config.lib.file.mkOutOfStoreSymlink "/Users/${username}/.dotfiles/${path}"
    else ../. + "/${path}";
in
{
  home.file = {
    # zsh プラグイン (Nix管理パスを動的生成)
    ".zsh/plugins.zsh".text = ''
      source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
      source ${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions/zsh-autosuggestions.zsh
      fpath+=${pkgs.zsh-completions}/share/zsh/site-functions
    '';

    # zsh 設定ファイル
    ".zshrc".source                            = link "config/zsh/zshrc";
    ".zshenv".source                           = link "config/zsh/zshenv";
    ".zsh/rm.zsh".source                       = link "config/zsh/rm.zsh";
    ".zprofile".source                         = link "config/zsh/zprofile";
    ".zsh/fzf-sources/ghq-list.zsh".source     = link "config/zsh/fzf-sources/ghq-list.zsh";
    ".zsh/fzf-sources/git.zsh".source          = link "config/zsh/fzf-sources/git.zsh";
  };

  xdg.configFile = {
    "mise/config.toml".source = link "config/mise/config.toml";
  };

  xdg.dataFile = {
    # mise の自作プラグイン (~/.local/share/mise/plugins/<name>)
    "mise/plugins/flutter".source = link "config/mise/plugins/flutter";
  };
}
