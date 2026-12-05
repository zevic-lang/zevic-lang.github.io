---
title: WebAssembly
permalink: /en/wasm/
alt: /wasm/
lead: Makes a Zevic program into a .wasm that runs in the browser or in Node. Every piece of code here was compiled and run under Node to check it.
---
> WebAssembly is available from 0.8.0.

## Building

```
zevicc --target wasm32 prog.zev -o prog.wasm
zevpm build --target wasm32        # build/wasm32/<Name>.wasm
```

You need a C compiler (clang) and `wasm-ld` (lld). No C library is needed. The runtime is part of Zevic and is linked in by itself.

## Calling it from the host

A module without `module Main` is a library that the host calls. The `export "C"` functions are exported with their names (and the memory as `memory`).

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

Strings and arrays work. The host calls it like this:

```js
const imports = { math: Math, zevic: { write(fd, p, n) {}, exit(code) {}, time_ns: () => 0n } };
const { instance } = await WebAssembly.instantiate(bytes, imports);
console.log(instance.exports.describe(5));   // the length of "1,4,9,16,25"
instance.exports.zevic_gc_collect();         // collect between two calls
```

```text
11
```
{: .out}

With a `module Main`, `main` is exported. A host for Node is in the repository, `tests/cross/wasm_host.js`.

## What the host gives

| import | what it is for |
| --- | --- |
| `zevic.write(fd, ptr, len)` | writes to the standard output and error |
| `zevic.exit(code)` | the end of the program |
| `zevic.time_ns()` | the time (nanoseconds, `i64`) |
| `math.*` | math functions (you can pass `Math` as it is) |

## Memory

The collector is our own (conservative mark and sweep). On WebAssembly a collector cannot see the local variables, so it collects only **between calls from the host**: the host calls `zevic_gc_collect()` when no Zevic function is running. What you keep through a `Handle` survives a collection. Nothing is collected inside a call, so a program that allocates a lot in one call makes the memory grow. Collecting inside a call is future work ([proposal 0017](https://github.com/zevic-lang/zevic/blob/main/docs/proposals/0017-webassembly.md), [0018](https://github.com/zevic-lang/zevic/blob/main/docs/proposals/0018-collector.md)).

## What does not work

- What needs an operating system (files, sockets, processes, threads) is a link error that names the function
- `long` has 32 bits (`CLong`, `CULong`), and so do pointers
- A bare module without the runtime is made with `--freestanding --target wasm32`
