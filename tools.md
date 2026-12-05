---
title: ツール
permalink: /tools/
lead: Zevic には、コンパイラのほかに小さなツールがあります。どれもリリースに入っていて、Zevic で書かれています。
alt: /en/tools/
---
> これらのツールは 0.7.0 から使えます（`zevpm`、`zevfmt` はそれ以前から）。

| ツール | 役目 |
| --- | --- |
| `zevicc` | コンパイラ |
| `zevpm` | パッケージとビルド（`build`、`run`、`test`、`check`、`get`） |
| `zevfmt` | 整形 |
| `zevup` | Zevic のバージョンを入れて切り替える |
| `zevimg` | OS のカーネルから、起動できる ISO を作る |
| `zevdoc` | コメントからドキュメントを作る |
| `zevpkg` | 配るためのアーカイブと `.deb` を作る |
| `zevls` | 言語サーバー（エディタ向け） |

## zevup: バージョンを切り替える

Zevic は 1.0 より前なので、リリースごとに壊れることがあります。「このプロジェクトは 0.6.0 でビルドする」と決めておき、新しい版は別に試せるようにします。

```
zevup install 0.7.0       # リリースを取ってきて、SHA256 を確かめて入れる
zevup install latest
zevup use 0.7.0           # これからの zevic はこの版
zevup list                # 入っている版
zevup list-remote         # 入れられる版
zevup run 0.6.0 zevpm build   # 一度だけ別の版で動かす
zevup which               # いま使われる zevic
```

入れた版は `~/.zevic/versions/<版>/` に置かれ、`~/.zevic/bin` がいまの版を指します。`~/.zevic/bin` を `PATH` に足してください。プロジェクトの直下に `.zevic-version`（中身は `0.6.0` の1行）を置くと、`zevup run` と `zevup show` はその版を使います。環境変数 `ZEVUP_HOME` で置き場所を、`ZEVUP_MIRROR` でダウンロード元（URL かディレクトリ）を変えられます。

## zevimg: 起動できるイメージを作る

[OS を書く](/os/)で作った `--freestanding` のカーネルを、PC で起動できる ISO にします。ブートローダは [Limine](https://github.com/limine-bootloader/limine) で、BIOS と UEFI の両方で起動します。いまは x86_64 だけです。

```
zevimg setup                      # Limine を取ってくる（一度だけ）
zevimg doctor                     # xorriso、qemu、OVMF、Limine があるか
zevimg build                      # zevpm build して build/<名前>.iso を作る
zevimg run                        # QEMU で起動（シリアルポートが端末になる）
zevimg run --uefi --headless      # UEFI で、窓なしで
zevimg run --disk disk.img        # カーネルにディスクを1つ渡す（無ければ 4 MiB を作る）
zevimg run --debug                # gdb を待つ（localhost:1234）
zevimg write /dev/sdX             # USB メモリに書く（確認を求める）
```

カーネルは Limine のリクエストで、画面（フレームバッファ）やメモリマップを受け取ります。`zevic.toml` の `[image]` で、タイトル、ISO に入れる追加ファイル、カーネルのコマンドライン、QEMU のメモリを指定できます。`zevimg write` は、`/dev/` 以外、マウント中のデバイスを断り、`--yes` がなければデバイス名を打たせます。

最初の例は `examples/hello-os-x64` です。もっと大きな例が [Zevos](https://github.com/zevic-lang/zevos) で、画面、割り込み、キーボード、シェル、ディスクがあります。

## zevdoc: ドキュメントを作る

公開（大文字で始まる）宣言の直前の `//` か `///` のコメントが、その説明になります。

```
zevdoc                       # docs/ に HTML を書く
zevdoc --format md           # Markdown で
zevdoc --check               # コメントのない公開名を一覧にして、あれば終了コード 1
zevdoc --source-url https://github.com/me/proj/blob/main
```

HTML は、絞り込みの入力欄とダークモード付きの1つのページです。`zevic.toml` の `[doc]` に `title`、`source_url`、`intro` を書けます。標準ライブラリに使うと、52 のモジュール、1146 の項目になります。その結果は、[API ドキュメント](/api/)として公開しています。

## zevpkg: 配るためのファイルを作る

ビルドしたプログラムを、配れる形にします。Zevic 自身のリリースでも、同じことをしています。

```
zevpkg tar            # dist/<名前>-<版>-<OS>-<CPU>.tar.gz
zevpkg zip
zevpkg deb            # dist/<名前>_<版>_<アーキテクチャ>.deb
zevpkg all            # 3つとも
zevpkg sums           # dist/ の SHA256SUMS.txt
```

`zevpm build --release` を呼んでから包みます（`--no-build` で省けます）。`zevic.toml` の `[dist]` に `name`、`summary`、`description`、`maintainer`、`license`、`homepage`、`depends`、`files`（同梱する追加ファイル）を書きます。`.deb` は外部のツールを使わずに作るので、Windows や macOS でも作れます。

## zevls: 言語サーバー

エディタが、標準入出力の LSP で話しかけるサーバーです。エディタには `zevls` を起動する設定を書きます（`zevpm` と `zevfmt` が近くにあるか `PATH` に必要です）。

- **エラー**: 開いているファイルの内容で `zevpm check` を動かし、エラーを下線で示します
- **補完**: `Console.` の後にモジュールの公開名、そのほかでは同じモジュールの宣言、import した名前、キーワード
- **ホバー**: 宣言の形と、その上のコメント
- **定義へジャンプ**: 標準ライブラリやほかのモジュールの宣言へ
- **アウトライン**: クラスや関数の一覧
- **整形**: `zevfmt` で、ファイル全体を

たとえば Neovim なら、次のように書きます。

```lua
vim.api.nvim_create_autocmd("BufRead", {
  pattern = "*.zev",
  callback = function(ev)
    vim.lsp.start({
      name = "zevls",
      cmd = { "zevls" },
      root_dir = vim.fs.root(ev.buf, { "zevic.toml" }),
    })
  end,
})
```

いまの zevls は、ソースの文字を読んで宣言を見つけています。コンパイラの型情報は使っていないので、値のメソッドの補完は、その型ではなく同じモジュールの名前から出します。名前の変更や参照の検索はできません。VS Code の拡張との接続は、これからです。

## zevpm check

ビルドせずに、エラーだけを調べます。`zevls` もこれを使います。

```
$ zevpm check
src/Main.zev:5:18: error: type mismatch in a variable declaration ...
1 error(s) found
```
