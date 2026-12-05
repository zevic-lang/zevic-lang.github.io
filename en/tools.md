---
title: Tools
permalink: /en/tools/
alt: /tools/
lead: Zevic has small tools besides the compiler. They are all in the release, and they are written in Zevic.
---
> These tools are available from 0.7.0 (`zevpm` and `zevfmt` are older).

| Tool | What it does |
| --- | --- |
| `zevicc` | the compiler |
| `zevpm` | packages and builds (`build`, `run`, `test`, `check`, `get`) |
| `zevfmt` | the formatter |
| `zevup` | installs and switches versions of Zevic |
| `zevimg` | makes a bootable ISO from the kernel of an OS |
| `zevdoc` | makes documentation from comments |
| `zevpkg` | makes archives and a `.deb` to hand out |
| `zevls` | the language server (for editors) |

## zevup: switch versions

Zevic is before 1.0, so a release can break things. You can say "this project builds with 0.6.0" and try a new version on the side.

```
zevup install 0.7.0       # fetch the release, check its SHA256, install it
zevup install latest
zevup use 0.7.0           # from now on zevic is this version
zevup list                # the installed versions
zevup list-remote         # the versions that can be installed
zevup run 0.6.0 zevpm build   # run once with another version
zevup which               # the zevic that is used now
```

A version is installed in `~/.zevic/versions/<version>/`, and `~/.zevic/bin` points at the current one. Add `~/.zevic/bin` to your `PATH`. A file `.zevic-version` in the root of a project (one line, such as `0.6.0`) is the version that `zevup run` and `zevup show` use. The environment variables `ZEVUP_HOME` (where it keeps things) and `ZEVUP_MIRROR` (where it downloads from: a URL or a directory) change the places.

## zevimg: make a bootable image

It turns the `--freestanding` kernel of [Writing an OS](/en/os/) into an ISO that boots on a PC. The boot loader is [Limine](https://github.com/limine-bootloader/limine), and the image boots by BIOS and by UEFI. For now it is x86_64 only.

```
zevimg setup                      # fetch Limine (once)
zevimg doctor                     # are xorriso, qemu, OVMF and Limine there?
zevimg build                      # zevpm build, then build/<Name>.iso
zevimg run                        # boot in QEMU (the serial port is the terminal)
zevimg run --uefi --headless      # by UEFI, with no window
zevimg run --disk disk.img        # give the kernel a disk (a 4 MiB one is made if missing)
zevimg run --debug                # wait for gdb (localhost:1234)
zevimg write /dev/sdX             # write it to a USB stick (it asks first)
```

The kernel gets the screen (framebuffer) and the memory map from Limine by requests. In `[image]` of `zevic.toml` you can set the title, extra files for the ISO, the command line of the kernel and the memory of QEMU. `zevimg write` refuses what is not under `/dev/` and what is mounted, and makes you type the device name unless `--yes` is given.

The first example is `examples/hello-os-x64`. A bigger one is [Zevos](https://github.com/zevic-lang/zevos), with a screen, interrupts, a keyboard, a shell and a disk.

## zevdoc: make documentation

The `//` or `///` comment right above a public (capitalised) declaration is its description.

```
zevdoc                       # writes HTML to docs/
zevdoc --format md           # Markdown instead
zevdoc --check               # lists the public names with no comment; exit code 1 if there are any
zevdoc --source-url https://github.com/me/proj/blob/main
```

The HTML is one page with a filter box and a dark mode. `[doc]` in `zevic.toml` takes `title`, `source_url` and `intro`. On the standard library it gives 52 modules and 1146 items; the result is published as the [API documentation](/api/).

## zevpkg: files to hand out

It puts a built program in a form you can hand out. The releases of Zevic itself do the same.

```
zevpkg tar            # dist/<name>-<version>-<os>-<cpu>.tar.gz
zevpkg zip
zevpkg deb            # dist/<name>_<version>_<architecture>.deb
zevpkg all            # all three
zevpkg sums           # SHA256SUMS.txt in dist/
```

It calls `zevpm build --release` first (`--no-build` skips that), then packs. `[dist]` in `zevic.toml` takes `name`, `summary`, `description`, `maintainer`, `license`, `homepage`, `depends` and `files` (extra files to include). It makes the `.deb` with no outside tool, so it works on Windows and macOS too.

## zevls: the language server

An editor talks to it by LSP on standard input and output. You tell the editor to start `zevls` (`zevpm` and `zevfmt` must be next to it or on `PATH`).

- **Errors**: it runs `zevpm check` with the text of the open files and underlines the errors
- **Completion**: after `Console.` the public names of the module; elsewhere the declarations of the module, the names you imported, and the keywords
- **Hover**: the shape of the declaration, and the comment above it
- **Go to definition**: to a declaration in the standard library or another module
- **Outline**: the classes and functions
- **Formatting**: the whole file, with `zevfmt`

In Neovim, for example:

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

For now zevls reads the characters of the source to find declarations. It does not use the types of the compiler, so the completion after a value shows the names of the module, not the methods of its type. Rename and find-references are not there. The connection with the VS Code extension is still to do.

## zevpm check

It looks for errors without building.  `zevls` uses it too.

```
$ zevpm check
src/Main.zev:5:18: error: type mismatch in a variable declaration ...
1 error(s) found
```
