# テストとカスタマイズ

## テスト

```sh
make test
# または
bash tests/run_tests.sh
```

テストは Vim / Neovim を起動せず、以下を確認します。

- シェルスクリプトの構文と改行コード（`.sh` は LF、`install.bat` は CRLF）
- Vim / Neovim の設定ファイル構成と読み込み経路
- dein.vim の TOML 構文・プラグイン定義・`source_plugin_conf` の参照先
- エイリアスや補助スクリプトの内容
- `install.sh`・`uninstall.sh`・`gitRemain`・`confirm` の動作
- `iconvAll.sh` による文字コード変換（`iconv` がある環境のみ）
- TOML のパース（`python3` に `tomllib` がある環境のみ。ない場合はスキップ）

## 設定のカスタマイズ

- Neovide は `g:neovide` が存在する場合に限り `.vim/conf.d/neovide.conf.vim` を読み込みます。
  フォントは `PlemolJP Console NF`（Noto Sans JP・Consolas にフォールバック）、
  ウィンドウサイズの記憶、入力中のマウス非表示、クリップボード連携を設定しています。
  好みに合わせてこのファイルを編集してください。
- Vim / Neovim の設定は `.vim/conf.d/` に機能ごとに分割されています。
- 常時読み込むプラグインは `.vim/conf.d/dein.conf/dein.toml`、遅延読み込みは
  `deinlazy.toml`、Neovim 専用は `nvim_deinlazy.toml` に追加します。
- プラグイン個別の設定は `.vim/conf.d/dein.conf/plugins/` に置き、TOML の
  `hook_add` または `hook_source` から `g:myconf.source_plugin_conf('ファイル名')` で読み込みます。
  TOML に参照のない設定ファイルはテストで検出されます。
- 外部ツール（LSP サーバーやリンターなど）を追加・変更したときは、
  [`docs/external-tools.md`](external-tools.md) に理由・代替手段・管理方法を記録します。
- Bash のエイリアスは `.bash_aliases`、環境変数などは `.bash_profile` に記述します。
- `.gitattributes` でシェルスクリプトを LF、`.bat` を CRLF に固定しています。
- `.gitignore` は `.vim/dein`・`.vim/bundle`・`.config/*`（`.config/nvim` を除く）などを無視します。
  `.config` 配下に新しい設定を追加する場合は `.gitignore` の除外設定も確認してください。

[README に戻る](../README.md)
