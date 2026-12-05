---
title: WebAssembly
permalink: /wasm/
alt: /en/wasm/
lead: Zevic のプログラムを、ブラウザや Node で動く .wasm にします。ここのコードは、すべてコンパイルして Node で動かして確かめました。
---
> WebAssembly は 0.8.0 から使えます。

## 作る

```
zevicc --target wasm32 prog.zev -o prog.wasm
zevpm build --target wasm32        # build/wasm32/<名前>.wasm
```

C のコンパイラ（clang）と `wasm-ld`（lld）が要ります。C ライブラリは要りません。ランタイムは Zevic に入っていて、自動でリンクされます。

## ホストから呼ぶ

`module Main` のないモジュールは、ホストが呼ぶライブラリになります。`export "C"` の関数が、その名前で書き出されます（メモリは `memory` で書き出されます）。

```zevic
module Sq

import Zevic.Text

export "C" fn describe(n: CInt) -> CInt {
    mut parts: Array<String> = []
    mut i: I32 = 1
    while (i <= n.ToI32Wrap()) {
        parts.Push("${i * i}")
        i += 1
    }
    let s: String = Text.Join(parts, ",")
    s.Len().ToI32Wrap().ToCInt()
}
```

文字列も配列も使えます。ホストは次のようにして呼びます。

```js
const imports = { math: Math, zevic: { write(fd, p, n) {}, exit(code) {}, time_ns: () => 0n } };
const { instance } = await WebAssembly.instantiate(bytes, imports);
console.log(instance.exports.describe(5));   // "1,4,9,16,25" の長さ
instance.exports.zevic_gc_collect();         // 呼び出しの合間に回収する
```

```text
11
```
{: .out}

`module Main` があるときは、`main` が書き出されます。Node のためのホストは、リポジトリの `tests/cross/wasm_host.js` にあります。

## ホストが渡すもの

| import | 役目 |
| --- | --- |
| `zevic.write(fd, ptr, len)` | 標準出力と標準エラー出力へ書く |
| `zevic.exit(code)` | プログラムの終了 |
| `zevic.time_ns()` | 時刻（ナノ秒、`i64`） |
| `math.*` | 数学関数（`Math` をそのまま渡せます） |

## メモリの回収

自前のコレクタ（保守的な mark and sweep）を使います。WebAssembly では、ローカル変数がコレクタから見えません。そのため、**ホストの関数呼び出しのあいだ**にだけ回収します。ホストが、Zevic の関数が動いていないときに `zevic_gc_collect()` を呼びます。ハンドル（`Handle`）で持っている値は、回収されても生き残ります。呼び出しの途中では回収しないので、1 回の呼び出しで大量に確保するプログラムは、メモリが増えます。呼び出しの途中でも回収できるようにするのは、これからの仕事です（[提案 0017](https://github.com/zevic-lang/zevic/blob/main/docs/proposals/0017-webassembly.md)、[0018](https://github.com/zevic-lang/zevic/blob/main/docs/proposals/0018-collector.md)）。

## できないこと

- OS が要ること（ファイル、ソケット、プロセス、スレッド）は、リンクのときにエラーになり、関数の名前が出ます
- `long` は 32 ビットです（`CLong`、`CULong`）。ポインタも 32 ビットです
- ランタイムのない最小のモジュールは、`--freestanding --target wasm32` で作ります
