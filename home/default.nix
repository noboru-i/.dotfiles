{ pkgs, config, username, ... }:
let
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";
in
{
  imports = [
    ./packages.nix
  ];

  home.username = username;
  home.homeDirectory = "/Users/${username}";
  home.stateVersion = "24.11";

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

    # git
    ".gitconfig".source                        = link "config/git/config";
    ".gitconfig-noboru-i".source               = link "config/git/config-noboru-i";
    ".gitattributes".source                    = link "config/git/attributes";
    ".gitignore-global".source                 = link "config/git/ignore";

    # vim
    ".vimrc".source                            = link "config/vim/vimrc";

    # claude
    ".claude/commands/create-pr.md".source     = link "config/claude/commands/create-pr.md";
    ".claude/settings.json".source             = link "config/claude/settings.json";
    ".claude/statusline-command.sh".source     = link "config/claude/statusline-command.sh";
    ".claude/skills".source                     = link "config/claude/skills";
  };

  xdg.configFile = {
    "ghostty/config".source  = link "config/ghostty/config";
    "gh/config.yml".source   = link "config/gh/config.yml";
    "mise/config.toml".source = link "config/mise/config.toml";
  };

  xdg.dataFile = {
    # mise の自作プラグイン (~/.local/share/mise/plugins/<name>)
    "mise/plugins/flutter".source = link "config/mise/plugins/flutter";
  };
}
