# leaner

A Lean 4 proof checker written in [Blood](https://blood-lang.org). It reads exports of [lean4export](https://github.com/leanprover/lean4export) in formats 3.1 and 3.2.

```sh
python3 scripts/build_optimized.py -o ./leaner            # Blood 0.0.28, Clang 23.1.8 or later, Linux x86-64
./leaner check export.ndjson --threads 8 --whole
```

`scripts/build_optimized.py` describes what the build needs and does. `blood build --release --opt 3 --lto thin -o ./leaner` builds the checker without the C parts.

Exit 0 means accepted, 1 rejected and 2 declined. Axioms other than `propext`, `Classical.choice` and `Quot.sound` are refused unless `--permit-axiom NAME` or `--allow-all-axioms` is given.

[arena-build.sh](arena-build.sh) is the build for the [Lean Kernel Arena](https://arena.lean-lang.org).

With `--whole`, a second engine in C (`scripts/hc2.c`) tries each declaration first, and a reader in C (`scripts/fast_parser.c`) parses the export. What it leaves goes to the engine in `src/hc.blood`. Both can only accept a declaration or pass it on: every rejection comes from the type checker in `src/tc.blood`. There is no formal proof that leaner is sound.

## Tuned for the Arena's instruction count

This version is tuned for the metric that the Lean Kernel Arena ranks by at the moment, the number of instructions on Mathlib. That is not the same as being fast or small:

- **Memory:** it takes about 15 GB for Mathlib.
- **Time:** `--whole` reads the export on one thread to save instructions. Without it, leaner reads in parallel and takes under 2 GB for Mathlib, with about seven times the instructions.
- **Build:** `scripts/build_optimized.py` rewrites the compiled code and trains a profile, which lowers the count more than the time.

## License

Copyright 2026 Carter Tran. Licensed under the [Apache License 2.0](LICENSE).
