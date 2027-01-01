<div align="center">

<img src="docs/assets/venom.svg" alt="Venom" width="320">

**A fork of the [Blood](https://github.com/anomalyco/blood) compiler for [PsychoEngine](https://github.com/JackShort/PsychoEngine/tree/venom).**

[Get started](#get-started) · [Language guide](docs/guide/README.md) · [Examples](examples/README.md) · [Compiler extensions](compiler/pe_ext/)

</div>

<p align="center">
  <a href="README.md">English</a> |
  <a href="README.zh.md">简体中文</a> |
  <a href="README.zht.md">繁體中文</a>
</p>

Venom compiles `.blood` files to native code and WebAssembly. It adds [vector and matrix math](std/math/vec.blood), [strict floating-point arithmetic](compiler/pe_ext/fp_strict.blood) for repeatable simulations, and a [shader compiler](compiler/pe_ext/wgsl_shader.blood) that turns `@shader` functions into WGSL for WebGPU.

## Get started

You’ll need Git, Bash, `curl`, `jq`, and Clang 16 or newer (on a Mac, Apple Clang 17 or Clang 18; on Linux arm64, Clang 18). The build downloads and verifies the pinned version of Blood, so you can skip the [standalone Blood installer](https://blood-lang.org/install.sh).

These commands are for macOS 15+ on Apple Silicon. On Linux, replace `macos-arm64` with `linux-x86_64` or `linux-arm64`.

```sh
git clone --branch venom --single-branch https://github.com/JackShort/venom.git
cd venom

prefix="$HOME/.local/venom"
BLOOD_SEED_DIR="$prefix/seed" .github/release/seed.sh macos-arm64
BLOOD_SEED="$prefix/seed/blood" tools/bootstrap-venom.sh "$prefix"

export PATH="$prefix/bin:$PATH"
export BLOOD_STD_STORE="$prefix/std-store"
```

The build takes several minutes. At the end it builds the compiler once more with a profile of its own work, which makes `venom check` and `venom lint` about a fifth faster. Set `VENOM_PGO=0` to leave that out. It needs `llvm-profdata`, and without it you get the compiler as it is.

## Try a simulation step

```sh
cd ..
venom new flight && cd flight
```

Some prompts still say `blood`. Use `venom` for the same commands.

Append this to `main.blood` and run `venom test`. The [`@deterministic`](compiler/pe_ext/deterministic.blood) check rejects reads from the system clock, so the caller supplies the elapsed time in seconds.

```rust
@deterministic
pub fn advance(position: Vec3, velocity: Vec3, dt: f32) -> Vec3 {
    position + velocity * dt
}

test "a ship moves two meters in half a second" {
    let start = Vec3.new(0.0, 1.0, 0.0)
    let velocity = Vec3.new(4.0, 0.0, 0.0)
    assert advance(start, velocity, 0.5) == Vec3.new(2.0, 1.0, 0.0)
}
```

> [!WARNING]
> Venom is pre-alpha. Blood’s ownership checker has [known gaps](.github/SECURITY.md#what-blood-does-and-doesnt-protect). Its cryptography and TLS are unaudited. Do not use them in production.

[Build targets](docs/targets.md) · [Compiler workflow](docs/compiler-workflow.md) · [Report an issue](https://github.com/JackShort/venom/issues) · [MIT license](LICENSE)
