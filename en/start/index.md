---
title: Your first Zevic program
permalink: /en/start/
alt: /start/
lead: A one-page tour of the basics, for people new to programming. Every piece of code here was compiled and run to check it.
---
<div class="toc" markdown="1">
1. [Setup](#s1)
2. [Hello, World](#s2)
3. [Variables and types](#s3)
4. [Control flow](#s4)
5. [Functions and arrays](#s5)
6. [Strings and collections](#s6)
7. [Making your own types](#s7)
8. [Handling failure: Option and Result](#s8)
9. [Reading and writing files](#s9)
10. [Generics and formats](#s10)
11. [Passing functions around](#s11)
12. [Doing things at the same time](#s12)
13. [Writing tests](#s13)
14. [Next steps](#s14)
</div>

## 1. Setup {#s1}
[Install Zevic](/en/install/) and check that `zevicc --version` works. Programs go in files with the `.zev` extension. Any editor will do.

## 2. Hello, World {#s2}
Create `hello.zev`.

```zevic
module Main

import Zevic.Console

fn Main() {
    Console.Println("Hello, World!")
}
```

Compile and run it.

```sh
zevicc hello.zev -o hello
./hello
```

```text
Hello, World!
```
{: .out}

- `module Main` says this file is the entry module of the program
- `import Zevic.Console` makes the standard library for console input and output available
- `fn Main()` is where the program starts running
- `Console.Println(...)` prints a string on one line

## 3. Variables and types {#s3}
Declare a variable with `let` (cannot be changed later) or `mut` (can be changed). **You always write the type and the initial value.**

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

- Inside a string, `${ ... }` takes an expression, and its value is placed into the string
- The main types: integers are `I8` `I16` `I32` `I64` (unsigned: `U8` ... `U64`), decimals are `F32` `F64`, and there are `Bool` `Char` `String`
- The contents of a `let` variable cannot be changed either (you cannot `Push` onto an array). Make it `mut` if you need to change it

## 4. Control flow {#s4}
`if` is an expression that returns a value, so it can sit at the end of a function as it is. For repetition there are `while` (loops on a condition), `loop` (never ends by itself), and `for` (goes over a range or an array). `break` leaves the loop and `continue` goes on to the next round.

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

- The last expression of each block of `if (...) { ... } else { ... }` is the value of the whole `if`
- `loop { ... }` goes on until `break`. Use it when the condition is not known at the start
- `match` works on ranges of integers too (`90..=100`). `_` means "everything else"
- The `( )` around a condition are required. A condition is always a `Bool`: `0` or an empty string cannot be one

## 5. Functions and arrays {#s5}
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

- A function is `fn name(param: Type) -> ReturnType { ... }`. **The value of the last expression** is the result (`return` can be left out)
- `0..5` is the range from 0 to 4, and `0..=5` includes 5
- The `i` in `for (i in 0..5)` is an `I64`. To put it into an `Array<I32>`, **convert the type explicitly**, as in `i.ToI32()`

## 6. Strings and collections {#s6}
Functions for working with strings are in `Zevic.Text`. An array has methods such as `Map` (convert), `Filter` (narrow down), `Join` (concatenate) and `Sort`, and `Map<K, V>` is a dictionary.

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

- The `Map` method of an array and the type `Map<K, V>` are different things. The former converts each element of an array
- `Get` returns an `Option`. `UnwrapOr(0)` means "`0` if there is none"
- `Sort` changes the array itself, so declare the array `mut`. To keep the original, use `Sorted()`

## 7. Making your own types {#s7}
Bundles of data are made with `struct` (a value type) and `class` (a reference type), and shared promises are written as an `interface`. There is no inheritance: shared code lives in the default implementations of an `interface`.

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

- A `struct` is **copied** when assigned. After `a.X = 10`, `b.X` is still `1`
- A `class` is assigned **by reference**. `c` and `c2` are the same `Counter`, so the count goes on to `7`
- A method that changes fields is a `mut fn`, and the variable it is called on is `mut` too. A `class` is set up in `fn Init` and made with `Counter.New(5)`
- A method with a body inside an `interface` (`Intro` above) is the default implementation

## 8. Handling failure: Option and Result {#s8}
Zevic has no exceptions and no null. "There might be nothing" is an `Option`, and "this might fail" is a `Result`.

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

- An `enum` is a type that is one of several shapes. `match` handles each shape separately, and the compiler rejects a `match` that does not cover them all
- `expression?` takes `x` out of `Ok(x)`, and on `Err` returns from the function right there
- Reading outside an array with `xs[10]` is a bug, so it is a `Panic` (the program stops). When the index might be out of range, use `Get`, which gives an `Option`

## 9. Reading and writing files {#s9}
`Main` can return a `Result<Unit, Error>`. If a `?` returns a failure as it is, the program writes `error: message` to stderr and ends with exit code 1.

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

- The last `ReadAll` reads a file that does not exist, so it fails and the lines after it do not run
- `for (i, line in ...)` takes the index and the element together
- `Fs` also has `Append`, `List`, `Exists`, `CreateDir` and more
- Before 0.11.0 a `Main` could not return a `Result`, and had to wrap the work in a `match`

## 10. Generics and formats {#s10}
You can make functions and types that take a type as a parameter. `First<T>` works on an array of any type. In `${ ... }` inside a string, write the `Printf` format without the `%` after a `:` to set the width and the digits (from 0.11.0).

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

- `T` takes the type of the caller. `xs` in `First(xs)` is an `Array<I32>`, so `T` is `I32`
- `${price:10.2}` is "width 10, 2 digits after the point", `${42:05}` is "width 5, filled with 0", and `${"ab":-6}` is "width 6, left-aligned"
- Types can be generic the same way (`struct Pair<A, B>`)

## 11. Passing functions around {#s11}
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

`(x: I32) => x * 2` is an anonymous function (a lambda). It can capture `mut` variables of the surrounding function, and changes are visible outside.

## 12. Doing things at the same time {#s12}
`async { ... }` starts work right away and returns an `Async.Task<T>`. Use `await` where you need the result.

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

- The two jobs run at the same time, and `await` takes their results
- Jobs can pass values to each other through a channel (`Async.Channel`). There is an example in [11_async](https://github.com/zevic-lang/zevic/blob/main/examples/11_async/src/Main.zev)
- When you need an OS thread, use `Thread.Spawn`

## 13. Writing tests {#s13}
A `test "name" { ... }` block is run by `zevpm test`.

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

Create a project with `zevpm`.

```sh
zevpm new myapp
cd myapp
zevpm run        # build and run
zevpm test       # run the tests
zevfmt -w .      # format the code
```

## 14. Next steps {#s14}
- More on `interface`, `struct` and `class`: [05_shapes in the examples](https://github.com/zevic-lang/zevic/blob/main/examples/05_shapes/src/Main.zev)
- Files, external programs, and JSON: [examples](https://github.com/zevic-lang/zevic/tree/main/examples)
- Manual memory: [Manual memory and unsafe](/en/unsafe/) (from 0.5.0)
- C libraries: [Using C](/en/c/) (`import C`, from 0.6.0)
- Kernels: [Writing an OS](/en/os/) (from 0.6.0)
- Working with C: [06_c_interop](https://github.com/zevic-lang/zevic/tree/main/examples/06_c_interop)
- [The language specification](https://github.com/zevic-lang/zevic/blob/main/docs/spec/zevic-spec.md)
- If you know other languages, see [From other languages](/en/from-other-languages/) too.
