# 外部ツール管理

最終更新: 2026-12-21

Vim / Neovim のプラグインが利用する外部コマンド・言語サーバー・リンターを
一覧にします。プラグインを追加・置換するときは、ここに「追加理由」「代替手段」
「導入・更新・削除方法」を追記してください。

## 管理方針

- 外部ツールはリポジトリに同梱せず、OS のパッケージマネージャや言語ごとの
  ツールチェーンで管理する。
  - Windows の例: `winget`、`scoop`、`choco`
  - Unix 系の例: `apt`、`dnf`、`pacman`、`brew`
  - TeX: TeX Live のインストーラー / `tlmgr`
  - Rust: `rustup`、Go: 公式インストーラー / ツールチェーン
  - Node.js: `nvm` / `fnm` / `Volta` など
- Vim 設定では `executable()` やコマンドの有無で分岐し、未導入でも Vim の起動や
  他の機能が壊れないようにする。
- `./neoupdate.sh` は dein.vim のプラグインだけを更新する。外部ツールは更新されない
  ため、パッケージマネージャ側で別途更新する。
- ツールを削除するときは、パッケージマネージャでアンインストールし、この表と
  関連するプラグイン設定・ドキュメントを更新する。
- バージョンは固定しすぎず、最低限必要な機能や既知の非互換だけを記録する。

## プラグインの代替候補を選ぶときの記録項目

1. 追加理由（何の機能を代替するか）
2. 代替手段（組み込み機能、別プラグイン、別ツール）
3. 導入・更新・削除方法
4. 関連プラグインと設定ファイル
5. 未導入時やツールが古い場合の挙動

## 現在利用している外部ツール

| ツール | 用途・追加理由 | 関連プラグイン | 代替手段 | 導入・更新・削除 | 状態 |
| --- | --- | --- | --- | --- | --- |
| `git` | dein.vim のプラグイン取得、fugitive、dotfiles 管理 | dein.vim / vim-fugitive | なし（必須） | OS のパッケージマネージャまたは公式 Git for Windows | 必須 |
| `ctags` | tagbar のタグ生成、`.tags` の自動生成・更新 | tagbar / vim-gutentags | LSP のアウトライン、`:grep` | TeX Live 以外では Exuberant Ctags または Universal Ctags を OS のパッケージマネージャで導入 | 使用中 |
| `sudo` | `E` / `W` / `WQ` の sudo 読み書き（Unix 系のみ） | suda.vim | 管理者権限での起動、`:w !sudo tee %`、Windows は mattn/sudo や gsudo | OS のパッケージマネージャで `sudo` を導入 | 使用中（Unix 系のみ） |
| `python3` | Python の実行、ALE の `flake8` など Python ツールの基盤 | ALE / vim-quickrun | 各プロジェクトの Python 実行環境 | OS または `pyenv` / Miniconda など | 使用中 |
| `clang-format` | C/C++ の整形 | vim-clang-format | `clangd` のフォーマット機能 | LLVM の導入物に含まれる。OS のパッケージマネージャで LLVM を導入 | 使用中 |
| `g++` / `gcc` | C/C++ の構文チェック（ALE）、quickrun の実行 | ALE / vim-quickrun | `clang`、LSP 診断 | OS のパッケージマネージャまたは MinGW / MSVC 環境 | 使用中 |
| `go` | Go の実行、quickrun、vim-go | vim-go / vim-quickrun | なし（Go 開発に必須） | 公式インストーラーまたはツールチェーン管理 | 使用中 |
| `make` | quickrun の `make` / `makerun`、ビルド | vim-quickrun | 各プロジェクトのビルドコマンド | Unix は標準、Windows は MinGW / MSYS2 など | 使用中 |
| `latexmk` | TeX のビルド制御 | vimtex | 手動の `uplatex` + `dvipdfmx` | TeX Live に同梱 | 使用中 |
| `uplatex` | 日本語 LaTeX のコンパイル | vimtex | `lualatex` + `luatexja` | TeX Live に同梱 | 使用中 |
| `upbibtex` | 日本語文献の BibTeX | vimtex | `biber` | TeX Live に同梱 | 使用中 |
| `upmendex` | 日本語索引生成 | vimtex | `makeindex` | TeX Live に同梱 | 使用中 |
| `dvipdfmx` | DVI から PDF への変換 | vimtex | `dvipdf` など | TeX Live に同梱 | 使用中 |
| `sumatrapdf` | PDF プレビュー、SyncTeX | vimtex | 任意の PDF ビューア | SumatraPDF 公式または `winget` など | Windows で任意 |
| `sumatrapdf` の逆検索 | PDF から TeX ソースへジャンプ | vimtex | 手動で該当行へ移動 | SumatraPDF の設定に `VimtexInverseSearch` を登録 | 任意 |

## ロードマップで追加した外部ツール

以下は `docs/plugin-roadmap.md` の Phase 3〜6 で判断・導入したツールです。
導入理由・代替・管理方法をまとめています。

| ツール | 用途・追加理由 | 関連プラグイン | 代替手段 | 導入・更新・削除 | 状態 |
| --- | --- | --- | --- | --- | --- |
| `fzf` | Fern と組み合わせたファイル・バッファ検索（Unite/Denite の代替） | fern.vim / fzf.vim | 組み込み `:ls` / `:browse`、`telescope.nvim`（Neovim） | `winget` / `scoop` / `brew` / `apt` など。更新も同手段 | 使用中 |
| ALE 用リンター | `syntastic` の代替。C/C++ / Go / Python のチェック | ALE | LSP 診断、`:make` | C/C++ は `gcc` / `g++`（コンパイラ）、Go は `go vet` と必要なら `golangci-lint`、Python は `flake8` | 使用中 |
| `node` / npm | `typescript-language-server` と `pyright` の実行基盤 | typescript-language-server / pyright | なし（どちらも Node.js 製） | Node.js 公式または `nvm` / `fnm` / `Volta` など | 使用中（JS/TS・Python の LSP 利用時） |
| `clangd` | C/C++ の LSP 補完・診断（`vim-marching` の代替） | nvim-cmp / vim-lsp | `coc.nvim`、ALE のコンパイラ診断 | LLVM に同梱。OS のパッケージマネージャで導入・更新 | 使用中 |
| `gopls` | Go の LSP 補完・診断（`vim-go` と併用） | nvim-cmp / vim-lsp / vim-go | `vim-go` の独自補完、`govet` | `go install golang.org/x/tools/gopls@latest` など | 使用中 |
| `typescript-language-server` | TypeScript / JavaScript の LSP 補完・診断 | nvim-cmp / vim-lsp | `coc-tsserver`、組み込み補完 | `npm install -g typescript-language-server typescript` など | 使用中 |
| `pyright-langserver` | Python の LSP 補完・診断 | nvim-cmp / vim-lsp | ALE の `flake8`、組み込み補完 | `npm install -g pyright` など | 使用中 |
| `rust-analyzer` | Rust の LSP 補完・診断 | nvim-cmp / vim-lsp | なし（Rust 開発の推奨） | `rustup component add rust-analyzer` など | 使用中 |
| `jdtls` | Java の LSP 補完・診断 | nvim-cmp / vim-lsp | `vim-javacomplete2` など | OS のパッケージマネージャ、Mason、公式アーカイブなど | 使用中 |
| `csharp-ls` | C# の LSP 補完・診断 | nvim-cmp / vim-lsp | `omnisharp-vim` | `dotnet tool install --global csharp-ls` など | 使用中 |
| `upbibtex` / `upmendex` 以外の TeX 補助 | プロジェクトに応じた BibTeX / 索引 | vimtex | TeX Live 同梱ツール | TeX Live の `tlmgr` | 必要時 |

## 追加しない方針のもの

| ツール | 方針 | 理由 |
| --- | --- | --- |
| Deno | 原則追加しない | `ddu.vim` / `ddc.vim` は開発終了済みで、後継も新しいランタイム要件があるため。現在の構成では不要 |

## 関連ファイル

- `.vim/conf.d/dein.conf/plugins/`：プラグイン個別設定
- `.latexmkrc`：VimTeX が使う latexmk 設定
- `docs/plugin-roadmap.md`：プラグイン整理の進行状況
- `docs/install.md`：インストール手順
