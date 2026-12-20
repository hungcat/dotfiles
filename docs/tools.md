# 補助ツール

## `.tools/astow`

`./configure` を使うソースパッケージを `$HOME/.local/stow/<PACKAGENAME>` にインストールし、
GNU Stow で `$HOME/.local` 配下に展開します。

```sh
cd /path/to/package
~/dotfiles/.tools/astow [PACKAGENAME] [configure options...]
```

`PACKAGENAME` を省略するとカレントディレクトリ名を使い、確認を求めます。
`./configure`・`make`・`stow` が必要です。

## `.tools/iconvAll.sh`

指定したパターンに一致するファイルを文字コード変換します。デフォルトは SJIS から UTF8 です。

```sh
~/dotfiles/.tools/iconvAll.sh '*.txt'
~/dotfiles/.tools/iconvAll.sh -f SJIS -t UTF8 '*.txt' '*.csv'
~/dotfiles/.tools/iconvAll.sh --help
```

変換は一時ファイル経由で行われ、失敗したファイルは変更しません。複数のパターンを指定できます。

## `.tools/makefile`

C++11 向けの Makefile テンプレートです。プロジェクトにコピーして使います。
`$HOME/.local/include` と `$HOME/.local/lib` を参照し、`make run` なども利用できます。

[README に戻る](../README.md)
