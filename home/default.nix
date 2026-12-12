{ pkgs, config, username, ... }:
let
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";
in
{
  imports = [
    ./packages.nix
    ./shell.nix # zsh / mise（他ユーザーにも配れるよう分離）
  ];

  home.username = username;
  home.homeDirectory = "/Users/${username}";
  home.stateVersion = "24.11";

  home.file = {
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
  };
}
