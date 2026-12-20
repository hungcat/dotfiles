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
| `sf` | 左側に vimfiler を開く（幅30・`explorer`）。vimfiler 内でもう一度 `sf` を押すと閉じる |
| `sj` / `sk` / `sl` / `sh` | 下 / 上 / 右 / 左のウィンドウへ移動 |
| `sw` | 次のウィンドウへ移動 |
| `sJ` / `sK` / `sL` / `sH` | 現在のウィンドウを下 / 上 / 右 / 左へ移動（レイアウト変更） |
| `sr` | ウィンドウをローテーション |
| `so` | 現在のウィンドウを最大化（高さ・幅とも） |
| `sO` / `s=` | ウィンドウサイズを均等化 |
| `s>` / `s<` / `s+` / `s-` | ウィンドウサイズ変更のサブモード開始（`>` / `<` / `+` / `-` で連続調整） |
| `ss` / `sv` | 水平分割 / 垂直分割 |
| `sq` / `sQ` | 現在のウィンドウを閉じる（`:q`） / 現在のバッファを閉じる（`:bd`） |
| `st` / `sn` / `sp` / `sT` | 新規タブ / 次のタブ / 前のタブ / タブ一覧（Unite） |
| `sN` / `sP` | 次のバッファ / 前のバッファ |
| `sb` / `sB` | 現在のタブのバッファ一覧 / 全バッファ一覧（Unite） |
| `s]` | Tagbar をトグル |
| `qq` | すべてのウィンドウを閉じて終了（`:qall`） |

## 独自コマンド

| コマンド | 動作 |
| --- | --- |
| `Rsp {file}` | 指定したファイルを右側に垂直分割で開く |
| `Ev` | `$MYVIMRC` を右側に垂直分割で開く |
| `Rv` | `$MYVIMRC` を再読み込みする |
| `E` | `sudo:%` で現在のファイルを開く（sudo.vim） |
| `W` | `sudo:%` で現在のファイルを保存する（sudo.vim） |
| `WQ` | `sudo:%` で保存して終了する（sudo.vim） |

`E` / `W` / `WQ` は `vim-scripts/sudo.vim` の `sudo:` URL を使うため、Unix 系の
`sudo` が利用できる環境向けです。Windows では Windows の Sudo が無効な場合があり、
そのままでは動作しません。

## プラグイン由来の主なキー

プラグインが読み込まれている場合に利用できます。

| キー | 動作 |
| --- | --- |
| `\t`（`<leader>t`） | Tagbar をトグル |
| `<Space>gs` | Fugitive: Git status を新しいタブで開く |
| `<Space>ga` | Fugitive: 現在のファイルをステージ（`Gwrite`） |
| `<Space>gc` | Fugitive: コミット（`Gcommit -v`） |
| `<Space>gb` | Fugitive: blame（`Gblame`） |
| `<Space>gd` | Fugitive: diff（`Gdiff`） |
| `<Space>gm` | Fugitive: merge（`Gmerge`） |
| `cf` | ClangFormat（ノーマル・ビジュアルモード。`clang-format` が必要） |
| `<C-c>` | quickrun 実行中ならセッションを停止。実行していなければ通常の Ctrl-C |

## 注意点

- `s]` と `\t` の Tagbar は `ctags` が必要です。`ctags` がないと
  「Exuberant ctags not found」と表示され、タグ一覧は生成されません。
- Vim（Neovim 以外）で `sf` など vimfiler を使うと、`vimproc_win64.dll` が
  未ビルドの場合に `:messages` へ vimproc の警告が出ます。vimfiler 自体は動作しますが、
  警告を消すには `make` と C コンパイラを用意して vimproc をビルドしてください。

[README に戻る](../README.md)
