---
title: はじめての Zevic
permalink: /start/
lead: プログラミングが初めての方向けに、1 ページで Zevic の基本を一通り動かします。ここにあるコードはすべて、実際にコンパイルして動かして確かめたものです。
alt: /en/start/
---
<div class="toc" markdown="1">
1. [準備](#s1)
2. [Hello, World](#s2)
3. [変数と型](#s3)
4. [制御の流れ](#s4)
5. [関数と配列](#s5)
6. [文字列とコレクション](#s6)
7. [自分の型を作る](#s7)
8. [失敗を扱う: Option と Result](#s8)
9. [ファイルを読み書きする](#s9)
10. [ジェネリクスと書式](#s10)
11. [関数を値として渡す](#s11)
12. [並行処理](#s12)
13. [テストを書く](#s13)
14. [次のステップ](#s14)
</div>

## 1. 準備 {#s1}
[インストール](/install/)を済ませ、`zevicc --version` が動くことを確かめてください。プログラムは `.zev` という拡張子のファイルに書きます。エディターは何でも構いません。

## 2. Hello, World {#s2}
`hello.zev` を作ります。

```zevic
module Main

import Zevic.Console

fn Main() {
    Console.Println("Hello, World!")
}
```

コンパイルして実行します。

```sh
zevicc hello.zev -o hello
./hello
```

```text
Hello, World!
```
{: .out}

- `module Main` は、このファイルがプログラムの入口のモジュールであることを表します
- `import Zevic.Console` で、画面への入出力を行う標準ライブラリを使えるようにします
- `fn Main()` が、プログラムの実行が始まる場所です
- `Console.Println(...)` は、文字列を 1 行表示します

## 3. 変数と型 {#s3}
変数は `let`（あとから変えられない）か `mut`（変えられる）で宣言します。**型と初期値は必ず書きます。**

```zevic
module Main

import Zevic.Console

fn Main() {
    let name: String = "Zevic"
    let year: I32 = 2026
    mut count: I32 = 0
    count += 1
    let pi: F64 = 3.14
    let ok: Bool = true
    Console.Println("${name} ${year} ${count} ${pi} ${ok}")
}
```

```text
Zevic 2026 1 3.14 true
```
{: .out}

- 文字列の中の `${ ... }` には式を書け、その値が文字列に埋め込まれます
- 主な型: 整数は `I8` `I16` `I32` `I64`（符号なしは `U8` ... `U64`）、小数は `F32` `F64`、ほかに `Bool` `Char` `String`
- `let` の変数は、中身も変えられません（配列に `Push` することもできません）。変えたいものは `mut` にします

## 4. 制御の流れ {#s4}
`if` は値を返す式なので、そのまま関数の最後に置けます。繰り返しは、条件で回る `while`、終わりのない `loop`、範囲や配列を回る `for` があります。`break` で抜け、`continue` で次の回に進みます。

```zevic
module Main

import Zevic.Console

fn Classify(n: I32) -> String {
    if (n < 0) {
        "negative"
    } else if (n == 0) {
        "zero"
    } else {
        "positive"
    }
}

fn Main() {
    Console.Println(Classify(-3))
    mut i: I32 = 1
    while (i < 100) {
        i *= 2
    }
    Console.Println("${i}")
    mut n: I32 = 0
    loop {
        n += 1
        if (n % 2 == 0) { continue }
        if (n > 7) { break }
        Console.Println("odd ${n}")
    }
    let grade: String = match (82) {
        90..=100 => "A",
        70..=89 => "B",
        _ => "C",
    }
    Console.Println(grade)
}
```

```text
negative
128
odd 1
odd 3
odd 5
odd 7
B
```
{: .out}

- `if (...) { ... } else { ... }` の各ブロックの最後の式が、`if` 全体の値になります
- `loop { ... }` は `break` するまで続きます。条件が最初に決まらない繰り返しに使います
- `match` は整数の範囲（`90..=100`）にも使えます。`_` は「それ以外すべて」です
- 条件の `( )` は省略できません。条件は必ず `Bool` で、`0` や空の文字列を条件にすることはできません

## 5. 関数と配列 {#s5}
```zevic
module Main

import Zevic.Console

fn Square(n: I32) -> I32 {
    n * n
}

fn Sum(xs: Array<I32>) -> I32 {
    mut total: I32 = 0
    for (x in xs) {
        total += x
    }
    total
}

fn Main() {
    let nums: Array<I32> = [1, 2, 3, 4, 5]
    Console.Println("${Square(7)}")
    Console.Println("sum = ${Sum(nums)}")
    mut xs: Array<I64> = []
    for (i in 0..5) {
        xs.Push(i * i)
    }
    Console.Println("${xs.Len()} items, first ${xs[0]}, last ${xs[4]}")
}
```

```text
49
sum = 15
5 items, first 0, last 16
```
{: .out}

- 関数は `fn 名前(引数: 型) -> 戻り値の型 { ... }`。**最後の式の値**が戻り値になります（`return` は省略できます）
- `0..5` は 0 から 4 まで、`0..=5` は 5 までを含む範囲です
- `for (i in 0..5)` の `i` は `I64` です。`Array<I32>` に入れたいときは `i.ToI32()` のように、**明示的に型を変換**します

## 6. 文字列とコレクション {#s6}
文字列の加工は `Zevic.Text` に関数があります。配列は `Map`（変換）、`Filter`（絞り込み）、`Join`（連結）、`Sort`（並べ替え）といったメソッドを持ち、`Map<K, V>` は連想配列です。

```zevic
module Main

import Zevic.Console
import Zevic.Text

fn Main() {
    let line: String = "  apple, banana ,cherry  "
    let parts: Array<String> = Text.Split(Text.Trim(line), ",")
    let names: Array<String> = parts.Map((s: String) => Text.Trim(s))
    Console.Println(names.Join(" | "))
    Console.Println(Text.ToUpper(names[0]))
    Console.Println("${Text.Contains(line, "banana")} ${names.Len()}")
    Console.Println(Text.Replace("a-b-c", "-", "+"))
    let long: Array<String> = names.Filter((s: String) => s.Len() > 5)
    Console.Println(long.Join(","))
    mut sorted: Array<String> = ["pear", "fig", "apple"]
    sorted.Sort()
    Console.Println(sorted.Join(" "))
    mut counts: Map<String, I32> = Map.New()
    for (w in ["a", "b", "a", "c", "a"]) {
        let cur: I32 = counts.Get(w).UnwrapOr(0)
        counts.Set(w, cur + 1)
    }
    Console.Println("a=${counts.Get("a").UnwrapOr(0)} size=${counts.Len()}")
}
```

```text
apple | banana | cherry
APPLE
true 3
a+b+c
banana,cherry
apple fig pear
a=3 size=3
```
{: .out}

- 配列の `Map` と、連想配列の `Map<K, V>` は別のものです。前者は「配列の各要素を変換する」メソッドです
- `Get` は `Option` を返します。`UnwrapOr(0)` は「無ければ `0`」という意味です
- 並べ替え（`Sort`）は配列そのものを変えるので、配列を `mut` で宣言します。元の配列を残したいときは `Sorted()` を使います

## 7. 自分の型を作る {#s7}
データのまとまりは `struct`（値型）と `class`（参照型）で作り、共通の約束は `interface` で表します。継承はなく、共通の処理は `interface` の既定の実装で共有します。

```zevic
module Main

import Zevic.Console

struct Point {
    mut X: I32 = 0
    mut Y: I32 = 0

    fn Add(other: Point) -> Point {
        mut p: Point = Point.New()
        p.X = this.X + other.X
        p.Y = this.Y + other.Y
        p
    }
}

interface Animal {
    fn Name() -> String
    fn Speak() -> String

    fn Intro() -> String {
        "${this.Name()} says ${this.Speak()}"
    }
}

class Dog : Animal {
    fn Name() -> String { "Dog" }
    fn Speak() -> String { "woof" }
}

class Counter {
    mut n: I32
    fn Init(start: I32) { this.n = start }
    mut fn Next() -> I32 {
        this.n += 1
        this.n
    }
}

fn Main() {
    mut a: Point = Point.New()
    a.X = 1
    a.Y = 2
    let b: Point = a
    a.X = 10
    Console.Println("${a.X} ${b.X}")
    let d: Animal = Dog.New()
    Console.Println(d.Intro())
    mut c: Counter = Counter.New(5)
    mut c2: Counter = c
    c.Next()
    Console.Println("${c2.Next()}")
}
```

```text
10 1
Dog says woof
7
```
{: .out}

- `struct` は代入すると**コピー**されます。`a.X = 10` のあとでも `b.X` は `1` のままです
- `class` は代入すると**同じものを指します**。`c` と `c2` は同じ `Counter` なので、数が続いて `7` になります
- フィールドを書き換えるメソッドは `mut fn`、呼ぶ側の変数も `mut` にします。`class` の初期化は `fn Init` に書き、`Counter.New(5)` で作ります
- `interface` の中に本体のあるメソッド（上の `Intro`）を書くと、それが既定の実装になります

## 8. 失敗を扱う: Option と Result {#s8}
Zevic には例外も null もありません。「無いかもしれない」は `Option`、「失敗するかもしれない」は `Result` で表します。

```zevic
module Main

import Zevic.Console

enum Shape {
    Circle(F64),
    Rect(F64, F64),

    fn Area() -> F64 {
        match (this) {
            Shape.Circle(r) => 3.14 * r * r,
            Shape.Rect(w, h) => w * h,
        }
    }
}

fn Half(n: I32) -> Result<I32, Error> {
    if (n % 2 != 0) {
        return Err(Error.New(ErrorKind.Invalid, "${n} is odd"))
    }
    Ok(n / 2)
}

fn Quarter(n: I32) -> Result<I32, Error> {
    let h: I32 = Half(n)?
    Half(h)
}

fn Main() {
    Console.Println("${Shape.Rect(2.0, 3.0).Area()}")
    match (Quarter(12)) {
        Ok(v) => Console.Println("ok ${v}"),
        Err(e) => Console.Println("error: ${e.Message()}"),
    }
    match (Quarter(6)) {
        Ok(v) => Console.Println("ok ${v}"),
        Err(e) => Console.Println("error: ${e.Message()}"),
    }
    let words: Array<String> = ["a", "bb"]
    match (words.Get(5)) {
        Some(w) => Console.Println(w),
        None => Console.Println("no such item"),
    }
}
```

```text
6.0
ok 3
error: 3 is odd
no such item
```
{: .out}

- `enum` は、いくつかの形のどれかを表す型です。`match` で形ごとに処理を分けます。すべての形を網羅しないとコンパイルエラーになります
- `expression?` は、`Ok(x)` なら `x` を取り出し、`Err` ならその場で関数から返します
- 配列の範囲外を `xs[10]` と読むのはバグなので `Panic`（プログラムの停止）になります。範囲外かもしれないときは `Get` で `Option` として受け取ります

## 9. ファイルを読み書きする {#s9}
`Main` は `Result<Unit, Error>` を返せます。`?` で失敗をそのまま返すと、プログラムは標準エラーに `error: メッセージ` を出して、終了コード 1 で終わります。

```zevic
module Main

import Zevic.Console
import Zevic.Fs
import Zevic.Text

fn Main() -> Result<Unit, Error> {
    Fs.WriteAll("notes.txt", "first\nsecond\nthird\n")?
    let text: String = Fs.ReadAll("notes.txt")?
    for (i, line in Text.Lines(text)) {
        Console.Println("${i + 1}: ${line}")
    }
    Fs.Remove("notes.txt")?
    let missing: String = Fs.ReadAll("no-such-file.txt")?
    Console.Println(missing)
    Ok(())
}
```

```sh
zevicc files.zev -o files
./files
echo $?
```

```text
1: first
2: second
3: third
error: cannot read "no-such-file.txt": No such file or directory
1
```
{: .out}

- 最後の `ReadAll` は存在しないファイルを読むので失敗し、その後ろの行は実行されません
- `for (i, line in ...)` は、番号と要素を一緒に受け取る書き方です
- `Fs` にはほかに `Append`、`List`、`Exists`、`CreateDir` などがあります
- 0.11.0 より前は `Main` に `Result` を返させられず、`match` で包む必要がありました

## 10. ジェネリクスと書式 {#s10}
型を引数にした関数や型を作れます。`First<T>` は、どんな型の配列にも使えます。文字列の中の `${ ... }` には、`Printf` の書式から `%` を除いたものを `:` の後に書いて、幅や桁数を指定できます（0.11.0 から）。

```zevic
module Main

import Zevic.Console

fn First<T>(a: Array<T>) -> Option<T> {
    a.Get(0)
}

struct Pair<A, B> {
    mut First: A
    mut Second: B
}

fn Main() {
    let xs: Array<I32> = [7, 8]
    match (First(xs)) {
        Some(v) => Console.Println("first ${v}"),
        None => Console.Println("empty"),
    }
    let price: F64 = 1234.5
    Console.Println("[${price:10.2}]")
    Console.Println("[${42:05}]")
    Console.Println("[${"ab":-6}]")
}
```

```text
first 7
[   1234.50]
[00042]
[ab    ]
```
{: .out}

- `T` には呼び出し側の型が入ります。`First(xs)` の `xs` が `Array<I32>` なので、`T` は `I32` です
- `${price:10.2}` は「幅 10、小数点以下 2 桁」、`${42:05}` は「幅 5、0 で埋める」、`${"ab":-6}` は「幅 6、左寄せ」です
- 型を作る側（`struct Pair<A, B>` のように）にも同じ書き方が使えます

## 11. 関数を値として渡す {#s11}
```zevic
module Main

import Zevic.Console

fn Main() {
    let nums: Array<I32> = [1, 2, 3, 4, 5, 6]
    let double: fn(I32) -> I32 = (x: I32) => x * 2
    Console.Println("${double(21)}")
    mut total: I32 = 0
    nums.Each((x: I32) => { total += x })
    Console.Println("total ${total}")
    mut m: Map<String, I32> = Map.New()
    m.Set("a", 1)
    m.Set("b", 2)
    match (m.Get("b")) {
        Some(v) => Console.Println("b = ${v}"),
        None => Console.Println("none"),
    }
}
```

```text
42
total 21
b = 2
```
{: .out}

`(x: I32) => x * 2` は無名関数（ラムダ）です。外側の `mut` 変数を取り込め、変更は外側にも見えます。

## 12. 並行処理 {#s12}
`async { ... }` は、その場で動き出す処理で、`Async.Task<T>` を返します。結果が要るところで `await` します。

```zevic
module Main

import Zevic.Async
import Zevic.Console

fn Square(n: I64) -> Async.Task<I64> {
    async { n * n }
}

fn Main() {
    let a: Async.Task<I64> = Square(6)
    let b: Async.Task<I64> = Square(7)
    Console.Println("${await a + await b}")
}
```

```text
85
```
{: .out}

- 2 つの処理は同時に進み、`await` で結果を受け取ります
- チャネル（`Async.Channel`）で、処理同士が値をやり取りすることもできます。例は [11_async](https://github.com/zevic-lang/zevic/blob/main/examples/11_async/src/Main.zev) にあります
- OS のスレッドが要るときは `Thread.Spawn` を使います

## 13. テストを書く {#s13}
`test "名前" { ... }` ブロックを書くと、`zevpm test` で実行されます。

```zevic
module Main

import Zevic.Console

fn Add(a: I32, b: I32) -> I32 { a + b }

test "Add adds" {
    if (Add(2, 3) != 5) { Panic("bad") }
}

fn Main() {
    Console.Println("${Add(2, 3)}")
}
```

プロジェクトは `zevpm` で作ります。

```sh
zevpm new myapp
cd myapp
zevpm run        # ビルドして実行
zevpm test       # テストを実行
zevfmt -w .      # コードを整形
```

## 14. 次のステップ {#s14}
- `interface` と `struct` / `class` をもっと — [examples の 05_shapes](https://github.com/zevic-lang/zevic/blob/main/examples/05_shapes/src/Main.zev)
- ファイル・外部プログラム・JSON — [examples](https://github.com/zevic-lang/zevic/tree/main/examples)
- 手動メモリ — [手動メモリと unsafe](/unsafe/)（0.5.0 から）
- C のライブラリ — [C と一緒に使う](/c/)（`import C`、0.6.0 から）
- OS のカーネル — [OS を書く](/os/)（0.6.0 から）
- C との連携 — [06_c_interop](https://github.com/zevic-lang/zevic/tree/main/examples/06_c_interop)
- [言語仕様](https://github.com/zevic-lang/zevic/blob/main/docs/spec/zevic-spec.md)
- 他の言語を知っている方は[他言語からの入門](/from-other-languages/)も。
