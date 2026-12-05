---
title: Writing an OS
permalink: /en/os/
alt: /os/
lead: Zevic can compile with no runtime and no GC. This mode is for code that runs where there is nothing underneath, such as the kernel of an OS or firmware.
---
> This feature is available from 0.6.0. The example here is `examples/hello-os` in the [repository](https://github.com/zevic-lang/zevic/tree/main/examples/hello-os), where a RISC-V kernel is built to check it.

<div class="toc" markdown="1">
1. [What freestanding is](#o1)
2. [A kernel that prints Hello, World!](#o2)
3. [What you can and cannot write](#o3)
4. [Reading and writing registers](#o4)
5. [In zevic.toml](#o5)
6. [When something fails: zevic_panic](#o6)
</div>

## 1. What freestanding is {#o1}

An ordinary Zevic program is linked with the runtime, the GC (Boehm) and the C standard library. When you write an OS, none of them is there. With `--freestanding`:

- the runtime, the GC and the standard library are not linked
- code is made for a place with no execution environment (no red zone; RISC-V gets `-mcmodel=medany`)
- `.S` (assembly) and `.c` files can be inputs too. The startup code is written in assembly

It is the same set of tools as writing an OS in C; only the language is Zevic.

## 2. A kernel that prints Hello, World! {#o2}

A kernel that only writes characters to the UART (serial port) of QEMU's RISC-V `virt` machine.

```zevic
module Kernel

import Zevic.Unsafe

// The UART of QEMU's virt machine. A volatile write is a store the compiler must keep
let UartBase: U64 = 0x10000000

fn putc(c: U8) {
    unsafe {
        Unsafe.At<U8>(UartBase).WriteVolatile(0, c)
    }
}

// A string literal lives in the image, so it needs no heap
fn print(s: String) {
    mut i: I64 = 0
    while (i < s.Len()) {
        putc(s.ByteAt(i))
        i += 1
    }
}

export "C" fn zevic_panic(msg: *U8, len: CLongLong, file: *U8, line: CInt) {
    print("panic\n")
    while (true) {}
}

// Called from native/boot.S once the stack is set
export "C" fn kmain() {
    print("Hello, World!\n")
}
```

The first code that runs (`native/boot.S`) only sets the stack and calls `kmain`.

```asm
.section .text.boot
.global _start
_start:
    la sp, stack_top
    call kmain
1:  wfi
    j 1b

.section .bss
.balign 16
stack_bottom:
    .skip 16384
.global stack_top
stack_top:
```

Build and run (you need `qemu-system-riscv64`).

```sh
zevicc --freestanding --target riscv64-unknown-elf -T linker.ld --entry _start \
    src/Main.zev native/boot.S -o kernel.elf
qemu-system-riscv64 -machine virt -bios none -kernel kernel.elf -nographic -serial stdio
```

```text
Hello, World!
```

- `-T` (`--linker-script`) is the linker script and `--entry` is the entry symbol
- `--cflag` and `--ldflag` add arguments for the C compiler and the linker
- name a `.o` file, as in `-o kernel.o`, to make only an object and not link

## 3. What you can and cannot write {#o3}

Anything that needs the runtime is a **compile error**. You do not find out when it breaks at run time; you find out when you write it.

| You can write | You cannot write |
| --- | --- |
| numbers, `Bool`, `let` / `mut`, `struct`, generics | `Array`, `Map`, `class`, closures |
| pointers, `unsafe`, `Zevic.Unsafe` | the modules of the standard library (`Fs`, `Console` and so on) |
| string literals, and their `Len` and `ByteAt` | joining or interpolating strings (they need a heap) |

When you need memory, you handle a region you set aside yourself, such as one the linker script reserves, through pointers (`Read` and `Write` of [`Unsafe`](/en/unsafe/)).

## 4. Reading and writing registers {#o4}

For memory-mapped I/O, 0.6.0 adds:

- `Unsafe.At<T>(address)`: makes a `*T` from a numeric address
- `p.Address()`: the number of a pointer
- `p.ReadVolatile(i)` and `p.WriteVolatile(i, v)`: reads and writes the compiler will neither remove nor merge

Even reading a device register can have an effect, so use `ReadVolatile` and `WriteVolatile`, not `Read` and `Write`.

## 5. In zevic.toml {#o5}

It works in a `zevpm` package too. A `[freestanding]` section in `zevic.toml` makes the package freestanding. Only a package with `kind = "bin"` can have it.

```toml
[package]
name = "Kernel"
version = "0.1.0"
kind = "bin"

[freestanding]
target = "riscv64-unknown-elf"
linker_script = "linker.ld"
entry = "_start"
```

The keys are `target`, `linker_script`, `entry`, `cflags` and `ldflags`, and all of them are optional. `zevpm build` makes `build/Kernel.elf`. It is not for running on the host, so `zevpm run` and `zevpm test` refuse, and say why.

## 6. When something fails: zevic_panic {#o6}

Zevic code can fail a run-time check, such as a division by zero. Normally it prints a message and exits, but an OS has nowhere to exit to.

So when the code can fail, you must **write `export "C" fn zevic_panic(msg: *U8, len: CLongLong, file: *U8, line: CInt)` yourself**. Decide what is right for your system: print to the UART, halt, or reboot. If you do not write it, you find out at link time.

## 7. Booting on a PC: zevimg and Zevos {#o7}

`zevimg` of 0.7.0 turns an x86_64 kernel into an ISO that boots by BIOS and by UEFI.

```
zevimg setup      # fetch the boot loader Limine (once)
zevimg build      # build/<Name>.iso
zevimg run        # boot in QEMU
zevimg write /dev/sdX   # write it to a USB stick
```

The kernel gets the screen (framebuffer) and the memory map from Limine by requests. The first example is `examples/hello-os-x64`.

A bigger example is [Zevos](https://github.com/zevic-lang/zevos). It has a text console, interrupts (IDT, PIC, the timer and the keyboard), a shell with `peek` and `poke`, an ATA disk and a small file system, and it is written in Zevic alone (no C, and the assembly is a few dozen lines such as the entry of the interrupts). The ISO of a release runs with `zevimg run` or in QEMU. I have not checked that it boots on real hardware.

See [Tools](/en/tools/) for more.
