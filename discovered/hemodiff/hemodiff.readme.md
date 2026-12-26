# Hemodiff

A diff that understands syntax: a port of [difftastic](https://github.com/Wilfred/difftastic) 0.72.0 to [Blood](https://github.com/anomalyco/blood) 0.0.19. It has the same options, `DFT_*` environment variables, exit codes and output, and its version number follows upstream's.

```sh
nix run github:drobson03/hemodiff -- old.js new.js
```

To use it in git:

```sh
nix profile add github:drobson03/hemodiff
git -c diff.external=hemodiff diff
```

To work on it:

```sh
nix develop
blood test
blood build . -o hemodiff
```

Only x86_64 Linux is set up. The first time, Nix compiles all the grammars.

## What is Blood and what isn't

Everything difftastic itself does is in Blood, and so are the parts of its libraries that it needs, like the histogram diff and the glob matching. Directories and regular expressions use Blood's own `walk` and `regex` packages.

Tree-sitter and the grammars are the same C code that upstream compiles, in the same versions. `src/native/grammars.json` lists them, `src/native/build.py` turns them into one library, and `src/native/shim.c` is the small layer that `tree_sitter.blood` calls.

## How a diff is made

In `src`:

1. `main.blood`, `options.blood` and `files.blood` read the arguments and the files.
2. `guess_language.blood`, `grammar.blood` and `convert.blood` parse them into syntax trees (`syntax.blood`).
3. `unchanged.blood` skips what is obviously the same. `graph.blood` and `shortest_path.blood` find the cheapest way through the rest, and `sliders.blood` tidies the result.
4. `text_diff.blood` steps in for plain text, for files with parse errors, and when the graph gets too big.
5. `hunks.blood` and `context.blood` group and align the lines for `side_by_side.blood`, `inline.blood` and `json_output.blood`.

## Performance

The time and peak memory to compare two releases of the same file or directory, with difftastic 0.72.0 from nixpkgs next to Hemodiff. The output was identical in all of them. On average (geometric mean), Hemodiff is 1.4× faster and uses 1.7× less memory.

| Compared | difftastic | Hemodiff | Faster | difftastic memory | Hemodiff memory | Less memory |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| VS Code `package.json`, 1.80 → 1.90 | 0.63 s | 0.48 s | **1.31×** | 213 MiB | 161 MiB | **1.32×** |
| VS Code `editorOptions.ts`, 1.80 → 1.90 | 1.40 s | 0.78 s | **1.81×** | 284 MiB | 114 MiB | **2.49×** |
| nixpkgs `lib/lists.nix`, 23.11 → 24.05 | 2.09 s | 1.32 s | **1.59×** | 625 MiB | 425 MiB | **1.47×** |
| CPython `typing.py`, 3.12 → 3.13 | 1.87 s | 1.06 s | **1.76×** | 360 MiB | 179 MiB | **2.01×** |
| Go `net/http/server.go`, 1.21 → 1.23 ¹ | 2.78 s | 1.84 s | **1.51×** | 865 MiB | 553 MiB | **1.56×** |
| Rust `iterator.rs`, 1.70 → 1.80 ¹ | 3.98 s | 2.93 s | **1.36×** | 815 MiB | 559 MiB | **1.46×** |
| React `ReactFiberWorkLoop.js`, 18.2 → 19.0 ² | 0.17 s | 0.12 s | **1.46×** | 35 MiB | 14 MiB | **2.49×** |
| Redis `server.c`, 7.0 → 7.2 ² | 0.25 s | 0.18 s | **1.39×** | 48 MiB | 30 MiB | **1.58×** |
| Linux `kernel/sched/fair.c`, 6.6 → 6.12 ² | 0.33 s | 0.23 s | **1.42×** | 59 MiB | 34 MiB | **1.75×** |
| Redis `src/`, 7.0 → 7.2 | 27.1 s | 20.0 s | **1.35×** | 2803 MiB | 1778 MiB | **1.58×** |
| CPython `Lib/`, 3.12 → 3.13 | 184 s | 172 s | **1.07×** | 3861 MiB | 2200 MiB | **1.75×** |

¹ Too many changes for the syntax graph (`DFT_GRAPH_LIMIT`), so both fall back to a text diff after trying.<br>
² Parse errors, so both do a text diff right away.

These are medians from [hyperfine](https://github.com/sharkdp/hyperfine), of at least 12 runs for files and 3 for directories, on 4 cores of a Ryzen 5 5600 in a virtual machine. Directories vary more between runs: difftastic took between 23 and 34 seconds for Redis.

## Differences from upstream

- The command is `hemodiff` instead of `difft`, and `--version` says `Toolchain: Blood`.
- Upstream crashes on some inputs, such as very narrow widths. This prints a diff.
- A mistyped option gets no "a similar argument exists" tip, and the help has no bold text on a terminal.
- Upstream recognizes binary files with the system's MIME database. This has a list of signatures in `src/files.blood`, so an unusual format could be shown as text. For some formats, such as WebP and AVI, upstream's answer varies between runs. This always says binary.
- Side-by-side columns can be a little off next to unusual combinations of invisible joiners or variation selectors. All the standard emoji are fine.
- Without `--sort-paths`, the order of files in a directory diff varies. Upstream's varies between runs as well.

## License

MIT, like difftastic: see `LICENSE`. `src/histogram.blood` and `src/myers.blood` are ported from [imara-diff](https://github.com/pascalkuthe/imara-diff), which is under Apache 2.0: see `LICENSE-imara-diff`.
