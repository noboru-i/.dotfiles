# ADR 0002: NI-mini-2026 の agent ユーザーに home-manager で同じ環境を配る

- Date: 2026-12-12
- Status: Accepted

## Context

NI-mini-2026（Mac mini）では、メインアカウント（`noboruishikura`）を人間用、`agent` アカウントを Hermes Agent 用に分けている。
メインアカウントで Nix 経由でインストールしたツールのほとんどが、agent からは見えなかった。

原因：

- `home-manager.useUserPackages = true` のため、`home/packages.nix` のパッケージは `/etc/profiles/per-user/noboruishikura/bin` に入る。
- nix-darwin が組み立てる PATH は `/etc/profiles/per-user/$USER/bin` なので、agent では空の `/etc/profiles/per-user/agent/bin` になる。
- Homebrew の CLI（mise, hermes-agent 等）は `/opt/homebrew/bin` にあるが、nix-darwin 環境では `path_helper` が動かず `/etc/paths.d/homebrew` が読まれない。
  メインアカウントで見えているのは `config/zsh/zprofile` の `brew shellenv` によるもので、agent にはこのシェル設定が無かった。

また、人間が agent アカウントにログインして操作することもある。

検討した候補：

1. **システムパッケージ化**: `environment.systemPackages` に入れ、`/run/current-system/sw/bin` で全ユーザーに見せる。
   実体は `/nix/store` で共有され、リンクが増えるだけで容量はほぼ増えない。全ユーザーに同じものが見える。
2. **agent 用の home-manager を追加**: `home-manager.users.agent` でパッケージとシェル設定を agent にも配る。
3. **agent の PATH にメインのプロファイルを足す**: `/etc/profiles/per-user/noboruishikura/bin` を足す。手軽だが宣言的でなくユーザー分離にも反する。
4. **agent が自分で `nix profile install` 等で入れる**: 再現性が無い。
5. **Homebrew で入れる**: CLI は原則 Nix 管理という方針に反する。

Homebrew 管理の mise を agent に見せる方法としては、以下も試した。

- `/opt/homebrew/bin/mise` へのリンクだけを持つ Nix パッケージを `systemPackages` に入れる。
- `environment.systemPath = lib.mkAfter [ "/opt/homebrew/bin" ];` で全ユーザーの PATH 末尾に足す。
  `mkAfter` を付けないと PATH の先頭に入り、Nix 優先の方針が崩れる。

## Decision

案 2 を採用し、agent にもメインと同じシェル設定・mise 設定・パッケージを home-manager で配る。

- zsh と mise のリンク定義を `home/shell.nix` に分離し、メイン（`home/default.nix`）と agent（`hosts/NI-mini-2026/agent-home.nix`）の両方から読み込む。
- パッケージは `home/packages.nix` を丸ごと agent にも読み込む。
- メインユーザーには従来どおり `~/.dotfiles` への `mkOutOfStoreSymlink` で配り、agent には Nix store にコピーしたものを配る（`home/shell.nix` でユーザーにより切り替える）。
- `users.users.agent.home` だけ宣言し、`knownUsers` には入れない（ユーザーの作成・変更は nix-darwin にさせない）。
- `environment.systemPath` への `/opt/homebrew/bin` 追加はしない。

## Reasons

- 人間が agent にログインして操作することもあり、メインと同じ操作感（エイリアス、プロンプト、fzf 等）が欲しい。
  zshrc の人間向け部分は eza・fzf・bat・zsh プラグイン等に依存するため、シェル設定だけでなくパッケージも配る必要がある。
- `config/zsh/zshenv` の `is_human` 判定により、同じ設定でも AI 実行時は素のシェルになる。
- agent の `.zprofile` で `brew shellenv` が実行されるので、通常のログインシェルでは `systemPath` が無くても Homebrew の CLI が見える。
  必要になってから足せばよい。
- 当初は agent もメインの `~/.dotfiles` を直接指す形にした（編集が即反映されるため）。
  しかし mini で適用したところ、agent は `staff` グループに属しているにもかかわらず `.zshrc` が `Permission denied` で読めなかった。
  メインの home の権限を緩めて読ませる案もあったが、AI が動く agent からメインのファイルを読めるようにするのは避けたいため、agent 側だけ store コピーにした。
  これならメインの home の権限に依存せず、agent からメインのファイルも読めないままにできる。
- パッケージの実体は `/nix/store` で共有されるため、agent 分の容量はほぼ増えない。

## Consequences

- メインユーザー側の生成物（home-files, パッケージ一覧）は全ホストで変更前と同一。
- `config/zsh/` や `config/mise/` を編集しても、agent に反映されるのは `make switch` の後になる（メインには即反映）。
  また、flake は git 管理下のファイルしか参照しないため、新規ファイルは `git add` しておく必要がある。
- agent に配られる設定ファイルは store 内の読み取り専用ファイルになる（mise の Flutter プラグインのディレクトリも同様）。
- mise のランタイムはユーザーごとに入るため、agent 側でも `mise install` が必要。
  未導入の間は zprofile の `CLOUDSDK_PYTHON` が存在しないパスを指し、gcloud が動かない。
- agent の既存の `.zshrc` 等は、初回の `make switch` で `.before-home-manager` を付けた名前に退避される。
- `.zprofile` が読まれない起動経路では `/opt/homebrew/bin` も mise も見えない。
  - `ssh agent@mini 'コマンド'` のような非ログイン・非対話シェル
  - launchd / cron（シェル設定を使わないため、plist に PATH を書く必要がある）
  - hermes が非ログインの `zsh -c` でコマンドを実行し、hermes 自身の PATH に Homebrew が無い場合

  困った場合は `hosts/NI-mini-2026/default.nix` に `environment.systemPath = lib.mkAfter [ "/opt/homebrew/bin" ];` を足す（launchd は除く）。
- hermes が PTY 上でコマンドを実行し、`CLAUDECODE` 等の環境変数を設定しない場合、`is_human` で人間扱いになる。
  `EDITOR=vim` / `PAGER=less` で入力待ちになる恐れがあるため、hermes の起動環境に `AI_AGENT=1` を渡すことを検討する。
- agent に渡すツールを絞りたくなった場合は、`home/packages.nix` の丸ごと読み込みをやめ、agent 用のリストに切り替える。
