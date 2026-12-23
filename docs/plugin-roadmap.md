# プラグイン整理ロードマップ

最終更新: 2026-12-22

対象は `.vim/conf.d/dein.conf/` 以下のプラグイン定義・個別設定と、関連する
ドキュメント・テストです。設定は Vim / Neovim 共有の Vimscript を維持し、
プラグインマネージャは `dein.vim` を継続する前提で進めます。

## 進捗

- [x] Phase 0: 調査・ロードマップ作成
- [x] Phase 1: 読み込まれていない設定の整理
- [x] Phase 2: 明確に不要なプラグインの削除
- [x] Phase 3: ファイル管理・検索 UI の置換
- [x] Phase 4: 構文チェックの置換
- [x] Phase 5: 補完・スニペット・LSP の刷新
- [x] Phase 6: 言語別プラグインの整理
- [x] Phase 7: ドキュメント・テストの更新と最終確認

## 前提と決定事項

- プラグインマネージャは `dein.vim` を継続する。
- `ddu.vim` / `ddc.vim` は採用しない。どちらも開発終了済みで、後継の
  `goda-*` も現行の `dein.vim` + `fern.vim` + `fzf.vim` 構成とは別系統のため
  置き換えず、現行構成を維持する。
- プラグイン設定は `.vim/conf.d/dein.conf/plugins/` に置き、TOML の
  `hook_add` / `hook_source` から `g:myconf.source_plugin_conf()` で読み込む。
- 判断が必要な項目は実装前にユーザーへ確認する。

## Phase 1: 読み込まれていない設定の整理

`.vim/conf.d/dein.conf/plugins/` の設定のうち、どの TOML からも
`source_plugin_conf()` が呼ばれておらず、実質無効になっているものを整理します。

| 設定ファイル | 結果 |
| --- | --- |
| `plugins/emmet-vim.vim` | HTML/CSS を使うため維持。`emmet-vim` の TOML に `hook_source` を追加し、`on_ft` を `html` / `css` に拡張 |
| `plugins/vim-clang-format.vim` | C/C++ を使うため維持。TOML に `hook_source` を追加し、`cf` マッピングを有効化 |
| `plugins/vim-marching.vim` | 古い補完プラグイン依存のため削除。TOML の `vim-marching` 定義も削除（`clangd` へ移行予定） |
| `plugins/vim-go.vim` | `gocode` 前提の古い設定のため削除。Go を使うため `vim-go` 本体は残し、既定設定で利用（Phase 6 で `gopls` と整理） |
| `plugins/vim-rooter.vim` | 使うため `airblade/vim-rooter` の TOML に `hook_add` を追加して配線 |
| `plugins/vim-tags.vim` | 使うため `szw/vim-tags` の TOML に `hook_add` を追加して配線 |
| `plugins/vimtex.vim` | TeX を使うため `vimtex` を有効化して配線。`vim-latex` を削除し、uplatex + dvipdfmx 構成を `.latexmkrc` と VimTeX 設定へ移植 |
| `plugins/auto-ctags.vim` | プラグイン定義がないため削除 |

追加対応:

- `.latexmkrc` を追加し、`install.sh` / `install.bat` の既存のトップレベル dotfile リンク対象として
  `~/.latexmkrc` に配置されるようにした。
- プラグイン設定ファイルが TOML から参照されていることを検証するテストを追加。
- 追加理由・代替手段・管理方法を [`docs/external-tools.md`](external-tools.md) に記録する方針とした。

完了条件:

- [x] プラグイン個別設定と TOML の参照関係が一致している。
- [x] `docs/vim.md` のキー操作・コマンドの説明が実態と一致している。
- [x] `make test` が通る。

## Phase 2: 明確に不要なプラグインの削除

利用状況の判断を待たずに不要と判断できるものを削除します。

実施済み:

- `rbtnn/mario.vim`、`rbtnn/game_engine.vim`（ジョーク用途）を削除。
- `Shougo/vimshell.vim`、`ujihisa/vimshell-ssh`（`:terminal` で代替）を削除。
- `ConradIrwin/vim-bracketed-paste`（Vim 8.1+ / Neovim の組み込み機能で代替）を削除。
- `Shougo/neocomplcache.vim`、`Shougo/neocomplete.vim`、`Shougo/neoinclude.vim` を削除し、
  個別設定と `dein.conf.vim` の無効化呼び出しも削除。
- `osyo-manga/vim-marching`（Phase 1 で削除済み）。
- `vim-jp/cpp-vim`、`PProvost/vim-ps1`、`cespare/vim-toml`、`leafgarland/typescript-vim`
  （新しい Vim / Neovim のランタイム構文で代替）を削除。
- `Shougo/neomru.vim`、`Shougo/tabpagebuffer.vim` は Phase 3 の `unite` 削除に合わせて削除予定。
- `vimproc.vim` は Phase 3 まで `vimfiler` / `unite` が必要とするため維持し、Phase 3 で削除する。

完了条件:

- [x] TOML と `plugins/` から対象の定義・設定を削除している。
- [x] 不要になった設定・無効化コードを整理している（`vimproc` は Phase 3 で対応）。
- [x] `make test` が通る。

## Phase 3: ファイル管理・検索 UI の置換

- `vimfiler` + `unite` + `denite` + `vimproc` を、
  `lambdalisue/fern.vim` + `junegunn/fzf.vim`（+ `junegunn/fzf`）に置換済み。
- キーマッピングを更新済み。
  - `sf`: Fern のドロワー表示切替（幅40・`-toggle`）
  - `sb` / `sB`: `fzf.vim` のバッファ一覧（`:Buffers`）
  - `sT`: 組み込み `:tabs`
- `vim-devicons`、`neomru`、`tabpagebuffer`、`vimproc` を削除。
- `vfiler` エイリアスを `vim +'Fern .'` に更新。
- `vim-quickrun` から `vimproc` runner 設定を削除。
- `fzf` バイナリを `docs/external-tools.md`（使用中）と `docs/install.md` に追記。
- `docs/vim.md` のキー説明と注意点を更新。

代替候補:

- Neovim 専用でよい場合は `nvim-telescope/telescope.nvim` + `nvim-tree/nvim-web-devicons`
  も候補だが、Vim を残すため `fern.vim` + `fzf.vim` を採用した。

完了条件:

- [x] `sf` / `sb` / `sB` / `sT` が新しいプラグインで動作する。
- [x] `vimfiler` / `unite` / `denite` / `vimproc` への参照が残っていない。
- [x] `docs/vim.md` のキー説明を更新している。
- [x] `make test` が通る。

## Phase 4: 構文チェックの置換

- `scrooloose/syntastic`（アーカイブ済み）を `dense-analysis/ale` に置換済み。
- 既存の C/C++ / Go / Python 向け設定を ALE の設定へ移植済み。
  - C/C++: `gcc` / `g++` と警告オプション（`-std=c++11` など）
  - Go: `govet` と `golangci-lint`（導入時のみ）
  - Python: `flake8`（導入時のみ）
  - 保存時チェック・署名・ロケーションリスト・ステータスライン表示を維持
- LSP 診断へ完全移行できる場合は、Phase 5 の完了後に ALE の役割を整理する。

完了条件:

- [x] syntastic の設定ファイルと TOML 定義を削除している。
- [x] ALE の設定が読み込まれ、既存のチェッカー方針が維持されている。
- [x] `docs/vim.md` の注意点を更新している。
- [x] `make test` が通る。

## Phase 5: 補完・スニペット・LSP の刷新

- Neovim: `Shougo/deoplete.nvim` を `hrsh7th/nvim-cmp` + `neovim/nvim-lspconfig` に置換済み。
  - 補完ソース: `cmp-nvim-lsp`、`cmp-buffer`、`cmp-path`、`cmp-vsnip`
  - 設定: `plugins/nvim-cmp.vim`、`plugins/nvim-lspconfig.vim`
- Vim: `prabirshrestha/vim-lsp` + `prabirshrestha/asyncomplete.vim` +
  `prabirshrestha/asyncomplete-lsp.vim` を採用済み（Vim 専用、`!has('nvim')`）。
  - 設定: `plugins/vim-lsp.vim`、`plugins/asyncomplete.vim`
- スニペット: `Shougo/neosnippet.vim` を `hrsh7th/vim-vsnip` +
  `hrsh7th/vim-vsnip-integ`（Vim / Neovim 共通）に置換済み。
  - 設定: `plugins/vsnip.vim`、`<C-k>` で展開・ジャンプ
- 旧補完関連の `deoplete`、`neosnippet`、`neosnippet-snippets`、`context_filetype.vim`、
  `vim-precious` と個別設定を削除。
- 対応言語の言語サーバーを設定済み。
  - C/C++: `clangd`
  - Go: `gopls`
  - JavaScript / TypeScript: `typescript-language-server`（`ts_ls`）
  - Python: `pyright-langserver`（`pyright`）
  - Rust: `rust-analyzer`（`rust_analyzer`）
  - Java: `jdtls`
  - C#: `csharp-ls`（`csharp_ls`）
- 言語サーバーの前提と管理方法を `docs/external-tools.md`、`docs/install.md`、
  `docs/vim.md` に追記済み。

完了条件:

- [x] 旧補完プラグイン（`deoplete` / `neocomplete` / `neocomplcache`）への参照が残っていない。
- [x] 補完・スニペットのキーマッピングが新構成で動作する。
- [x] `docs/vim.md` と `tests/run_tests.sh` を更新している。
- [x] `make test` が通る。

## Phase 6: 言語別プラグインの整理

言語ごとの採用プラグインを決定し、TOML・設定・ドキュメントを整理済みです。

- C/C++: `vim-clang-format` を維持し、`cf` で整形（`clang-format` が必要）。
  LSP は Phase 5 の `clangd` を併用。
- Go: `fatih/vim-go` を維持し、補完・診断は `gopls` も併用。
- TeX: `vimtex` + `.latexmkrc`（uplatex + dvipdfmx）を維持。
  SumatraPDF の逆検索は `VimtexInverseSearch` を設定して利用する旨を
  `docs/vim.md` / `docs/external-tools.md` に記載。
- JavaScript / TypeScript: `Quramy/tsuquyomi` を削除し、
  `typescript-language-server` へ移行。旧構文・インデント用の
  `othree/html5.vim`、`hail2u/vim-css3-syntax`、`jelera/vim-javascript-syntax`、
  `othree/javascript-libraries-syntax.vim`、`jason0x43/vim-js-indent` を削除。
- HTML / CSS / JS / TS と Rust / Java / C# の構文・インデントは、
  Vim 9.1+ / Neovim 0.11.3+ のランタイム構文と LSP を使う。
  Rust は `rust.syntax` / `rust.indent`、TypeScript は `typescript.vim` が
  同梱されていることを確認済み。
- `vim-tags` を `ludovicchabant/vim-gutentags` に置換し、`.tags` を自動生成・更新。
  プロジェクトルート検出は `vim-rooter` のパターンと合わせて `.tags` を含む。
  `tagbar` は `preservim/tagbar` に更新して維持。
- `vim-scripts/sudo.vim` を `lambdalisue/suda.vim` に置換。`E` / `W` / `WQ` は
  `has('unix')` のときだけ定義し、Windows では未定義にした。
- `tpope/vim-fugitive` のマッピングを `:Git` コマンドへ更新し、
  `g:fugitive_legacy_commands` を削除。

完了条件:

- [x] 言語ごとに採用プラグインと前提ツールが決まり、TOML・設定・ドキュメントが一致している。
- [x] `make test` が通る。

## Phase 7: ドキュメント・テストの更新と最終確認

- [x] `README.md`、`docs/install.md`、`docs/vim.md`、`docs/development.md` を更新した。
- [x] `tests/run_tests.sh` に新しい構成（Phase 1〜6）の検証を追加した。
- [x] 実際の Vim / Neovim で起動確認し、`:messages` にエラーがないことを確認する。
  - 2026-12-22 に Windows（Vim 9.2 / Neovim 0.13.0）と WSL Ubuntu（Vim 9.1.0016 / Neovim 0.13.0）で確認した。
  - デフォルト起動で `:messages` にエラーがなく、`v:errmsg` も空であることを確認した。
  - 12 言語のテストファイルを開いて遅延読み込みと主要コマンド・設定のロードを確認した。
  - TeX は `latexmk` 未導入環境で VimTeX の警告由来の E128 を避けるため、
    `latexmk` が無いときはコンパイラを無効化するガードを追加し、`v:errmsg` が空であることを確認した。
  - VimTeX は Vim 9.1 対応のため `v2.18` に固定し、`nvim-lspconfig` は
    `vim.lsp.config` / `vim.lsp.enable` を使う構成へ更新した。
  - 2026-12-23 に同種の不具合を再点検し、以下を修正した。
    - `.vim` / `.vim/after` が WSL Neovim の `runtimepath` に入っておらず、
      `filetype.vim`・`ftplugin/`・`after/ftplugin/` が読まれていなかったため、
      `init.conf.vim` の Windows 専用設定を廃止し、Vim/Neovim・Windows/Unix 共通で
      不足時に追加するよう統一した。
    - `fzf.vim` の `BufDelete` 自動コマンドが Fern の一時バッファ削除時に E716 を
      `v:errmsg` に残すため、未登録キーを削除しない安全な処理へ差し替えた。
    - `vim-gutentags` は `ctags` 未導入時にエラーを出さないよう
      `g:gutentags_enabled = 0` で無効化するガードを追加した
      （VimTeX の `latexmk` 未導入時ガードと同様）。
    - Fern の既定のバッファローカル `s` マッピング（選択項目を開く）が
      グローバルの `s` プレフィックスマッピングと衝突し、Fern 内で `sf` を
      押してもドロワーが閉じなかったため、`FileType fern` で `s` を解除し、
      Fern 内でも `sf` でトグルできるようにした（開く操作は `o` / `l` / Enter）。
    - `:LspInfo` は vim-lsp では提供されず（`:LspStatus`）、Neovim 0.13 では
      組み込み `:lsp` により `nvim-lspconfig` のエイリアスが定義されない仕様と確認した。
    - 4 環境（Windows Vim 9.2 / Neovim 0.13.0、WSL Vim 9.1.0016 / Neovim 0.13.0）で
      12 言語の filetype、主要マッピング・コマンド、`sf`、`Rsp` / `Ev` / `Rv`、
      遅延ロードを確認した。設定側の例外はなく、`v:errmsg` に残ったのは
      Windows Vim の `Rv` でランタイム `ftplugin/java.vim` の `silent!` が記録する
      E216 のみだった（Vim ランタイム側の挙動で、設定側のエラーではない）。
- [x] 使わなくなったプラグインのキャッシュ削除手順を `docs/install.md` に追記した。

## 決定ログ

| 日付 | 項目 | 決定 |
| --- | --- | --- |
| 2026-12-20 | プラグインマネージャ | `dein.vim` を継続 |
| 2026-12-20 | `ddu.vim` / `ddc.vim` | 採用しない（開発終了・後継の要件が高いため） |
| 2026-12-20 | 対応バージョン | Vim 8.2 以降 / Neovim 0.8 以降を維持（変更する場合は要判断） |
| 2026-12-20 | 主に使うエディタ | Vim / Neovim 両方を維持し、共有 Vimscript を継続 |
| 2026-12-20 | 利用言語 | C/C++、Go、TeX/LaTeX、HTML/CSS/JS/TS、Python、Rust、Java、C# |
| 2026-12-20 | 外部ツール | 追加可。追加理由・代替手段・管理方法を `docs/external-tools.md` に記録する |
| 2026-12-20 | 死んでいる設定 | 使うものは配線し、不要なものは削除する |
| 2026-12-20 | TeX | `vimtex` へ移行し、`.latexmkrc` と VimTeX 設定で uplatex + dvipdfmx + SumatraPDF を維持する |
| 2026-12-20 | UI 構成（ファイル管理・検索） | `fern.vim` + `fzf.vim` を採用（Vim / Neovim 共通） |
| 2026-12-20 | 構文チェック | `dense-analysis/ale` を採用し、syntastic を置換 |
| 2026-12-20 | Neovim 補完 | `nvim-cmp` + `nvim-lspconfig` を採用 |
| 2026-12-20 | Vim 補完・LSP | `vim-lsp` + `asyncomplete.vim` を採用 |
| 2026-12-20 | スニペット | `hrsh7th/vim-vsnip` を採用（Vim / Neovim 共通） |
| 2026-12-20 | Python LSP | `pyright` を採用 |
| 2026-12-20 | C# LSP | `csharp-ls` を採用 |
| 2026-12-21 | C/C++ 整形 | `vim-clang-format` を維持（`clang-format` + `cf`） |
| 2026-12-21 | Go | `vim-go` を維持し、`gopls` を併用 |
| 2026-12-21 | 構文・インデント | 旧構文プラグインを削除し、ランタイム構文 + LSP を使う |
| 2026-12-21 | タグ生成 | `vim-gutentags` へ移行し、`tagbar`（`preservim/tagbar`）は継続 |
| 2026-12-21 | sudo 保存 | `suda.vim` へ移行し、`E` / `W` / `WQ` は Unix 系のみ有効化 |
| 2026-12-21 | Fugitive | `:Git` コマンドのマッピングへ更新し legacy 設定を削除 |
| 2026-12-22 | 対応バージョン | Vim 9.1.16 以降 / Neovim 0.11.3 以降へ引き上げ |
| 2026-12-22 | VimTeX | Vim 9.1 対応のため `v2.18` に固定（最新版は Vim 9.2 / Neovim 0.12.4 以降が必要） |
| 2026-12-22 | Neovim LSP | `vim.lsp.config` / `vim.lsp.enable` を使用し、legacy `require('lspconfig')` を廃止 |
| 2026-12-23 | 共通 runtimepath | `.vim` と `.vim/after` を Vim/Neovim・Windows/Unix 共通で runtimepath に含める |
| 2026-12-23 | fzf.vim のバッファ削除 | `BufDelete` 自動コマンドを `has_key` ガード付きの安全な処理に差し替え |
| 2026-12-23 | 未導入ツール時のガード | `ctags` 未導入時は `vim-gutentags` を無効化（`latexmk` の VimTeX ガードと同様） |
| 2026-12-23 | Fern 内の `s` マッピング | Fern のバッファローカル `s` を解除し、`sf` を Fern 内でもトグル可能にする |

## 関連ドキュメント

- [外部ツール管理](external-tools.md)
- [Vim / Neovim の操作と注意点](vim.md)
- [インストールと更新](install.md)
