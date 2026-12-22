# インストールと更新

## 必要なもの

- Git、Bash（`.bashrc` やシェルスクリプトの利用時）
- Vim 9.1 以降または Neovim 0.11.3 以降（dein.vim と各プラグインの要件）
- プラグイン導入時のネットワーク接続
- `fzf`（`sb` / `sB` のバッファ一覧で使用。未導入でも起動は可能）
- `ctags`（Tagbar とタグの自動更新で使用。Exuberant Ctags または Universal Ctags）
- `clang-format`（C/C++ の `cf` 整形で使用）
- Unix 系で `sudo`（`E` / `W` / `WQ` で使用。未導入でも起動は可能）
- 言語サーバー（LSP 補完・診断。未導入でもエディタは起動する。導入先は下表）
  - `clangd`（C/C++）、`gopls`（Go）、`typescript-language-server` と Node.js（JS/TS）、
    `pyright-langserver` と Node.js（Python）、`rust-analyzer`（Rust）、
    `jdtls`（Java）、`csharp-ls`（C#）
- `.tools/iconvAll.sh` を使う場合は `iconv`
- GUI でフォント設定を活かす場合は PlemolJP Console NF（未設定時は Noto Sans JP / Consolas などにフォールバック）
- テスト実行時は Bash・Git・標準的な Unix コマンド（`iconv` と Python 3.11 以降は任意）
- 外部ツールの導入・更新・削除は [外部ツール管理](external-tools.md) を参照

## インストール

### Unix 系（Linux / macOS / WSL / Git Bash など）

```sh
git clone <repository-url> ~/dotfiles
cd ~/dotfiles
sh ./install.sh
```

- リポジトリ直下のドットファイル（`.vimrc`、`.bashrc` など）と `.vim`・`.tools` を
  `$HOME` 配下にシンボリックリンクします。`.git` などの Git 管理ファイルは対象外です。
- `~/.config` 全体は置き換えず、既存の `~/.config` を残したまま `.config` 配下の
  エントリ（`~/.config/nvim`）を個別にリンクします。
- 既存のファイルやディレクトリがある場合は確認されるので、置き換えてよければ `Y` を入力します。
  既存のシンボリックリンクは再実行時に更新されます。
- リポジトリを移動した場合は、新しい場所から `install.sh` を再実行してください。

### Windows

```bat
git clone <repository-url> %USERPROFILE%\dotfiles
cd /d %USERPROFILE%\dotfiles
install.bat
```

- ディレクトリ（`.vim`、`.tools`、`.config\nvim`）はジャンクション（`mklink /J`）でリンクします。
- ファイルはまずシンボリックリンクを作成し、権限不足で作成できない場合は
  ハードリンク（`mklink /H`）にフォールバックします。シンボリックリンクを使いたい場合は
  Windows の開発者モードを有効にするか、管理者権限のターミナルで実行してください。
- ハードリンクにフォールバックしたファイルは、`git pull` などでリポジトリ側のファイルが
  置き換わるとリンクが切れることがあります。その場合は `install.bat` を再実行し、
  既存ファイルを置き換える確認に `y` と答えてください。
- Neovim は `XDG_CONFIG_HOME` が未設定だと `%LOCALAPPDATA%\nvim` を参照します。
  `install.bat` は `%USERPROFILE%\.config\nvim` に加えて `%LOCALAPPDATA%\nvim` も
  リポジトリの `.config\nvim` へジャンクションでリンクするため、環境変数を追加しなくても
  Neovim / Neovide が設定を読み込みます。
- `install.bat` は対象外の Git 管理ファイルと `.config` 自体を除外し、`.config` 配下の
  エントリを個別にリンクします。

### 初回起動とプラグイン導入

Vim または Neovim を起動すると、`.vim/conf.d/dein_setup.conf.vim` が dein.vim を
`${XDG_CACHE_HOME:-$HOME/.cache}/dein/repos/github.com/Shougo/dein.vim` に導入します
（Unix 系では確認あり、Windows では自動）。その後、不足しているプラグインを
dein.vim がインストールします。

初回起動時に自動で終わらない場合は、手動で実行できます。

```sh
# Vim の場合
vim +'call dein#install()' +qall

# Neovim の場合
nvim --headless -c 'call dein#install()' -c 'qa!'
```

インストール後にもう一度 Vim / Neovim を起動して動作を確認してください。
`dein.toml` に定義されたプラグインは常時読み込み、`deinlazy.toml` と
`nvim_deinlazy.toml` のプラグインは遅延読み込みされます。

### プラグインの更新

```sh
cd ~/dotfiles
./neoupdate.sh
```

`neoupdate.sh` は `PATH` にある `vim`（なければ `nvim`）を使い、ヘッドレスで
`dein#update()` を実行します。事前に Vim の設定が読み込める状態にしてください。
VimTeX は Vim 9.1 対応のため `deinlazy.toml` で `v2.18` に固定しています
（最新版は Vim 9.2 / Neovim 0.12.4 以降が必要です）。

### 使わなくなったプラグインのキャッシュ削除

TOML から削除したプラグインのリポジトリは、dein.vim のキャッシュに残ります。
不要であれば `~/.cache/dein/repos/github.com/<owner>/<repo>` を手動で削除してください
（`XDG_CACHE_HOME` を設定している場合は `$XDG_CACHE_HOME/dein/repos/github.com/...`）。

```sh
# Unix 系の例: 削除したプラグインのキャッシュを消す
rm -rf ~/.cache/dein/repos/github.com/<owner>/<repo>
```

```powershell
# Windows (PowerShell) の例
Remove-Item -Recurse -Force "$HOME\.cache\dein\repos\github.com\<owner>\<repo>"
```

削除前に Vim / Neovim を終了し、TOML にそのプラグインの定義が残っていないことを
確認してください。

### dotfiles の更新と push

```sh
cd ~/dotfiles
git pull
```

設定はシンボリックリンク経由で即時反映されます（Windows のハードリンクフォールバックを
使っている場合は `install.bat` を再実行してください）。

変更を commit・push する場合は次を実行します。

```sh
./pushDotfiles.sh
```

変更内容を `git status` で表示し、確認後にコミットメッセージを入力すると、すべての変更を
ステージして現在のブランチを `origin` に push します。認証情報や秘密鍵を誤って
コミットしないよう確認してください。

### アンインストール

```sh
cd ~/dotfiles
sh ./uninstall.sh
```

`uninstall.sh` は `$HOME` 配下のシンボリックリンクのうち、このリポジトリ内を指しているものだけを
削除します。通常のファイルやディレクトリ、ほかの場所を指すシンボリックリンク、`~/.config`
ディレクトリ自体は削除しません。プラグインのキャッシュ（`~/.cache/dein` など）を消す場合は
手動で削除してください。Windows の `install.bat` で作成したリンクは手動で削除してください。

[README に戻る](../README.md)
