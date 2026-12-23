# Vim / Neovim の主なキー操作とコマンド

キーマッピングは `.vim/conf.d/keymappings.conf.vim`、独自コマンドは
`.vim/conf.d/commands.conf.vim` で定義しています。`s` は単独では `<Nop>` で、
ウィンドウ・タブ・バッファ操作の前置キーです。

## 移動・編集

| キー | 動作 |
| --- | --- |
| `j` / `k` | 表示行単位で下 / 上へ移動（`gj` / `gk`。ノーマル・オペレータ待機・ビジュアルモード） |
| `H` | 行頭（最初の非空白文字）へ移動（`^`） |
| `J` | 次の段落へ移動（`}`） |
| `K` | 前の段落へ移動（`{`） |
| `L` | 行末へ移動（`$`） |
| `m` | 対応する括弧へ移動（`%`） |
| `jj` / `kk` / `hh` / `JJ` / `KK` / `HH` | 挿入モードで Escape |
| `<CR>`（ノーマルモード） | 行末で改行を挿入してノーマルモードへ戻る |
| `==` | ファイル全体をインデント整形（`gg=G`）し、元の位置へ戻る |

## ウィンドウ・タブ・バッファ

| キー | 動作 |
| --- | --- |
| `sf` | 左側に Fern のドロワーを開く（幅40）。もう一度 `sf` を押すとトグルで閉じる。Vim では `fern.vim`、バッファ一覧では `fzf` コマンドが必要 |
| `~`（Fern 内） | Fern の表示をホームディレクトリへ移動 |
| `o`（Fern 内） | ファイルなら開き、ディレクトリなら `l` と同様に開く / 展開する |
| `h`（Fern 内） | 一つ上のディレクトリへ移動（見かけ上のルートでもシステム上の親があれば移動） |
| `sj` / `sk` / `sl` / `sh` | 下 / 上 / 右 / 左のウィンドウへ移動 |
| `sw` | 次のウィンドウへ移動 |
| `sJ` / `sK` / `sL` / `sH` | 現在のウィンドウを下 / 上 / 右 / 左へ移動（レイアウト変更） |
| `sr` | ウィンドウをローテーション |
| `so` | 現在のウィンドウを最大化（高さ・幅とも） |
| `sO` / `s=` | ウィンドウサイズを均等化 |
| `s>` / `s<` / `s+` / `s-` | ウィンドウサイズ変更のサブモード開始（`>` / `<` / `+` / `-` で連続調整） |
| `ss` / `sv` | 水平分割 / 垂直分割 |
| `sq` / `sQ` | 現在のウィンドウを閉じる（`:q`） / 現在のバッファを閉じる（`:bd`） |
| `st` / `sn` / `sp` / `sT` | 新規タブ / 次のタブ / 前のタブ / タブ一覧（組み込み `:tabs`） |
| `sN` / `sP` | 次のバッファ / 前のバッファ |
| `sb` / `sB` | バッファ一覧（fzf.vim の `:Buffers`） |
| `s]` | Tagbar をトグル |
| `qq` | すべてのウィンドウを閉じて終了（`:qall`） |

## 独自コマンド

| コマンド | 動作 |
| --- | --- |
| `Rsp {file}` | 指定したファイルを右側に垂直分割で開く |
| `Ev` | `$MYVIMRC` を右側に垂直分割で開く |
| `Rv` | `$MYVIMRC` を再読み込みする |
| `E` | `:SudaRead` で現在のファイルを sudo 権限で開き直す（suda.vim） |
| `W` | `:SudaWrite` で現在のファイルを sudo 権限で保存する（suda.vim） |
| `WQ` | 現在のファイルを sudo 権限で保存して終了する（suda.vim） |

`E` / `W` / `WQ` は `lambdalisue/suda.vim` の `SudaRead` / `SudaWrite` を使うため、
Unix 系（`has('unix')`）でのみ定義されます。Windows では未定義です。
`sudo` が利用できない環境では sudo が必要な読み書きだけが失敗します。
また、`suda.vim` の `:SudaRead` / `:SudaWrite` を直接使うこともできます。

## プラグイン由来の主なキー

プラグインが読み込まれている場合に利用できます。

| キー | 動作 |
| --- | --- |
| `\t`（`<leader>t`） | Tagbar をトグル |
| `<Space>gs` | Fugitive: Git status を新しいタブで開く（`:Git`） |
| `<Space>ga` | Fugitive: 現在のファイルをステージ（`:Git add %`） |
| `<Space>gc` | Fugitive: コミット（`:Git commit -v`） |
| `<Space>gb` | Fugitive: blame（`:Git blame`） |
| `<Space>gd` | Fugitive: diff（`:Git diff`） |
| `<Space>gm` | Fugitive: merge（`:Git merge`） |
| `cf` | ClangFormat（ノーマル・ビジュアルモード。`clang-format` が必要） |
| `<C-k>` | スニペットの展開・プレースホルダのジャンプ（`vim-vsnip`。挿入・選択モード） |
| `<Tab>` / `<S-Tab>` | 補完候補の選択、候補がなければスニペットの次 / 前のプレースホルダへ移動 |
| `<C-Space>` / `<C-e>` | 補完メニューの表示 / キャンセル（Neovim の `nvim-cmp`） |
| `<C-c>` | quickrun 実行中ならセッションを停止。実行していなければ通常の Ctrl-C |

## 注意点

- `s]` と `\t` の Tagbar は `ctags`（Exuberant Ctags または Universal Ctags）が必要です。
  `ctags` がないと「Exuberant ctags not found」と表示され、タグ一覧は生成されません。
  タグファイル `.tags` は `vim-gutentags` がプロジェクトルートで自動生成・更新します
  （未導入の場合は自動生成されません）。
- TeX は `vimtex` と `latexmk` を使います。`.latexmkrc` に `uplatex` + `dvipdfmx` の
  設定があり、Windows で SumatraPDF が `PATH` にあればプレビューに使われます。
  SumatraPDF の逆検索を使う場合は SumatraPDF の詳細設定に
  `VimtexInverseSearch` を含むコマンドを登録してください
  （[外部ツール管理](external-tools.md)）。
- HTML/CSS/JavaScript/TypeScript と Rust/Java/C# の構文・インデントは
  Vim 9.1+ / Neovim 0.11.3+ のランタイム構文と LSP を使います。旧構文プラグインは
  削除済みです。C/C++ の整形は `vim-clang-format`（`cf`）、Go は `vim-go` を
  維持し、どちらも LSP（`clangd` / `gopls`）と併用します。
- `sb` / `sB` の `:Buffers`（fzf.vim）は外部コマンド `fzf` が必要です。
  未導入の場合はエラーになるため、パッケージマネージャなどで導入してください
  （詳細は [外部ツール管理](external-tools.md)）。
- C/C++ / Go / Python の構文チェックは ALE が行います。チェックは保存時のみ実行され、
  C/C++ は `gcc` / `g++`、Go は `go vet`（と導入時は `golangci-lint`）、
  Python は `flake8`（導入時）を使います。未導入のチェッカーは実行されません。
- 補完と LSP は、Neovim では `nvim-cmp` + `nvim-lspconfig`、Vim では
  `asyncomplete.vim` + `vim-lsp` を使います。LSP サーバーは下表のとおりで、
  PATH 上に実行ファイルがないサーバーは登録・起動されません。
  - C/C++: `clangd`
  - Go: `gopls`
  - JavaScript / TypeScript: `typescript-language-server`
  - Python: `pyright-langserver`
  - Rust: `rust-analyzer`
  - Java: `jdtls`
  - C#: `csharp-ls`
  - 言語サーバーの導入・更新・削除は [外部ツール管理](external-tools.md) を参照してください。
  - 状態確認は Vim が `:LspStatus`、Neovim が `:checkhealth vim.lsp` を使います。
    Neovim 0.13 以降は組み込みの `:lsp` コマンドがあるため、`nvim-lspconfig` は
    `:LspInfo` を定義しません。

[README に戻る](../README.md)
