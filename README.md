# dotfiles

Bash・Vim/Neovim・開発用ツールの設定をまとめた個人用 dotfiles です。
インストールスクリプトはリポジトリの場所を自動検出するため、任意のディレクトリに
clone して利用できます（例: `~/dotfiles`）。

## ドキュメント

| ドキュメント | 内容 |
| --- | --- |
| [docs/install.md](docs/install.md) | 必要なもの、インストール、プラグイン導入・更新、アンインストール |
| [docs/vim.md](docs/vim.md) | Vim / Neovim の主なキー操作とコマンド、注意点 |
| [docs/tools.md](docs/tools.md) | 補助ツール（`.tools/astow`、`iconvAll.sh`、Makefile テンプレート） |
| [docs/development.md](docs/development.md) | テスト、設定のカスタマイズ |
| [docs/plugin-roadmap.md](docs/plugin-roadmap.md) | プラグイン整理のロードマップと決定事項 |
| [docs/external-tools.md](docs/external-tools.md) | プラグインが使う外部ツールの管理方針・一覧 |

まずは [docs/install.md](docs/install.md) の手順でインストールしてください。
Vim 9.1 以降または Neovim 0.11.3 以降と dein.vim を使い、Vim / Neovim で共有する
Vimscript 設定を維持しています。

## 構成

| パス | 役割 |
| --- | --- |
| `.vimrc`, `.gvimrc` | Vim / GVim のエントリポイント。`.vim/vimrc`・`.vim/gvimrc` を読み込む |
| `.vim/` | Vim / Neovim 共通設定。`conf.d/` に機能別設定、`dein.conf/` にプラグイン管理設定、`ftplugin/`・`after/ftplugin/` にファイルタイプ別設定 |
| `.vim/conf.d/dein.conf/` | dein.vim の TOML 設定とプラグイン個別設定（`plugins/`） |
| `.latexmkrc` | latexmk の設定。VimTeX から uplatex / dvipdfmx を使うために参照 |
| `.config/nvim/init.vim` | Neovim のエントリポイント。共有設定の `.vim/vimrc` を読み込む |
| `.vim/conf.d/neovide.conf.vim` | Neovide 専用設定（フォント、マウス、クリップボード、ウィンドウ） |
| `.bashrc`, `.bash_profile`, `.bash_aliases` | Bash の設定。`.bash_profile` から `.bashrc`、`.bashrc` から `.bash_aliases` を読み込む |
| `.gitconfig`, `.ctags`, `.editorconfig` | Git・ctags・エディタ共通設定 |
| `.tools/` | 補助スクリプト（共通シェル関数、パッケージ導入、文字コード変換、Makefile テンプレート） |
| `install.sh`, `uninstall.sh` | Unix 系環境向けのインストール・アンインストール |
| `install.bat` | Windows 向けのインストール |
| `pushDotfiles.sh` | 変更を確認して commit・push する補助スクリプト |
| `neoupdate.sh` | dein.vim プラグインを更新するスクリプト（名称は旧プラグインマネージャ時代のまま） |
| `tests/run_tests.sh` | 設定とスクリプトのテスト |
| `Makefile` | `make test` / `make install` / `make uninstall` |
| `docs/` | インストール・Vim 操作・補助ツール・開発向けのドキュメント |
