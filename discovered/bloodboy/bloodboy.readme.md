# bloodboy

A Game Boy (DMG) emulator written in [Blood](https://github.com/blood-lang/blood) 0.0.22 — LR35902 CPU, PPU, APU, MBC1/2/3/5 mappers, timer, joypad and serial — with a native CLI, a WebAssembly build and a browser canvas frontend.

Part of the Blood series: library + CLI + tests + benchmarks + WASM demo.

## Features

- **CPU** — full LR35902 instruction set (all 256 base opcodes and all 256 CB-prefixed opcodes), interrupts (VBlank, STAT, Timer, Serial, Joypad) with EI delay and HALT/HALT bug, DAA, STOP.
- **PPU** — scanline renderer: background, window, 8×8 and 8×16 sprites, sprite priority, DMG palettes (BGP/OBP0/OBP1), STAT/LYC interrupts, VBlank, LCD on/off, LY/SCX/SCY/WX/WY.
- **APU** — 4 channels (2 square with duty/envelope/sweep, wave with 32-sample wave RAM, noise with 15/7-bit LFSR), frame sequencer, NR50/NR51 mixing, 44.1 kHz stereo 16-bit output.
- **Timer** — DIV/TIMA/TMA/TAC with falling-edge increments, TAC write glitches, 4 T-cycle overflow delay and the reload-cycle write rules (passes all 13 Mooneye timer tests).
- **Cartridges** — ROM-only, MBC1 (incl. mode/banking), MBC2, MBC3 (incl. RTC registers), MBC5; battery save RAM load/save.
- **Memory** — VRAM, WRAM, echo RAM, OAM, HRAM, I/O, IE/IF, OAM DMA, serial link capture.
- **Frontends** — headless CLI (PPM screenshots, WAV audio, `.sav` saves), WebAssembly module + HTML5 canvas page with keyboard input and WebAudio.

## Repository layout

| Path | Contents |
| --- | --- |
| `lib.blood` | shared helpers (`zeros`, `Error`) |
| `cpu.blood` | LR35902 CPU |
| `ppu.blood` | PPU / scanline renderer |
| `apu.blood` | audio processing unit |
| `timer.blood` | DIV/TIMA/TMA/TAC |
| `joypad.blood` | joypad matrix + IRQ |
| `cart.blood` | cartridge header parsing and MBC1/2/3/5 mappers |
| `gb.blood` | GameBoy system: memory map, I/O, DMA, serial, frame loop, WAV writer |
| `main.blood` | CLI (`run`, `info`, `test`) |
| `bloodboy_tests.blood` | 32 unit tests (`blood test`) |
| `bench/bench.blood` | benchmark entry (`bloodboy.bench.main`) |
| `bench/run_all.py` | benchmark driver, writes `bench/results.json` |
| `wasm/wasm.blood` | WASM exports (`bb_*`) |
| `wasm/smoke.mjs` | Node smoke test for the WASM module |
| `web/index.html` | browser frontend (canvas + WebAudio) |
| `workspace.blood` | workspace manifest (`members: [".", "wasm"]`, toolchain pin) |
| `package.blood` | root package manifest |
| `wasm/package.blood` | WASM package manifest (FFI symbols, wasm ld flags) |

## Build

Requires the Blood 0.0.22 toolchain (`blood` on `PATH`). The toolchain pin lives in `workspace.blood` because Blood 0.0.22 rejects `toolchain` in `package.blood` when a workspace manifest is present.

```sh
# CLI
blood build bloodboy.main --release --lto full -o bloodboy.exe

# unit tests
blood test

# benchmark binary
blood build bloodboy.bench.main --release --lto full -o bench/bloodboy_bench.exe

# WebAssembly module (68 KB)
blood build bloodboy_wasm.main --release --emit cdylib --target wasm32-unknown-unknown -o web/bloodboy.wasm
```

## CLI usage

```
bloodboy run <rom.gb> [--frames N] [--headless] [--scale N] [--save <file>] [--screenshot <file>] [--wav <file>]
bloodboy info <rom.gb>
bloodboy test <rom.gb> [--frames N]
bloodboy --version
bloodboy --help
```

- `run` executes the ROM for `--frames N` frames (default 600). `--headless` skips the terminal renderer and prints a one-line summary (frames, elapsed ms, fps, audio sample count). `--screenshot out.ppm` writes the final 160×144 framebuffer as a P6 PPM (scaled by `--scale`, default 3). `--wav out.wav` writes the captured stereo 44.1 kHz audio. `--save file.sav` loads save RAM at start and writes it back at exit.
- `info` prints the cartridge header: title, mapper, ROM size, RAM size, battery, RTC.
- `test` runs a test ROM for up to `--frames N` frames (default 3000), prints serial output, and reports PASS/FAIL. It recognises Blargg's serial `Passed`/`Failed` strings and the Mooneye magic register convention (`B=3 C=5 D=8 E=13 H=21 L=34`); on failure it prints the CPU registers.

Exit codes: `0` success, `1` runtime/test failure, `2` usage error.

## Web frontend

Serve `web/` over HTTP (the page fetches `bloodboy.wasm`):

```sh
python -m http.server 8000 --directory web
# open http://127.0.0.1:8000/index.html
```

Drop a `.gb` ROM onto the page or click **Load ROM**. Keys: arrows = D-pad, `Z` = A, `X` = B, `Enter` = Start, `Shift` = Select. **Enable audio** starts WebAudio playback; **Download .sav** exports save RAM. `?rom=<url>` auto-loads a ROM from a URL.

The page instantiates the WASM module with a single `js_log` import, allocates buffers with `blood_alloc`/`blood_free`, and drives the emulator through these exports:

| Export | Signature | Purpose |
| --- | --- | --- |
| `bb_init` | `(rom_ptr, rom_len) -> u64` | create instance, returns handle (0 on failure) |
| `bb_run_frame` | `(handle) -> i32` | run one frame |
| `bb_copy_fb` | `(handle, out_ptr, out_len) -> i32` | copy RGBA framebuffer (160×144×4) |
| `bb_set_button` | `(handle, button, pressed)` | joypad input (0→7: right, left, up, down, A, B, Select, Start) |
| `bb_audio_len` / `bb_copy_audio` / `bb_audio_clear` | | drain stereo 16-bit PCM samples |
| `bb_serial_len` / `bb_copy_serial` | | read serial output |
| `bb_save_len` / `bb_copy_save` / `bb_load_save` | | save RAM |
| `bb_frame_count` | `(handle) -> u32` | frames emulated |
| `bb_destroy` | `(handle)` | free instance |

Smoke test (Node 22+):

```sh
node wasm/smoke.mjs web/bloodboy.wasm path/to/rom.gb 120
```

## Verification

All results below were measured on the build machine (Windows 11, AMD64) with the ROMs listed; test ROMs and homebrew ROMs are not committed to the repository.

### Blargg's test ROMs

| Suite | Result |
| --- | --- |
| `cpu_instrs` (11 individual ROMs + combined) | **11/11 + combined PASS** (serial `Passed`) |
| `instr_timing` | **PASS** |
| `mem_timing` (combined + 3 individual) | **PASS** |
| `mem_timing-2` (3 individual) | **PASS** (screen `Passed`) |
| `halt_bug` | **PASS** (screen `Passed`) |

### Mooneye test suite (prebuilt 2026-07-14)

**48 / 115 PASS**, 63 FAIL, 4 TIMEOUT.

Passing suites and tests:

- `acceptance/timer` — **13/13**: `div_write`, `rapid_toggle`, `tim00`, `tim00_div_trigger`, `tim01`, `tim01_div_trigger`, `tim10`, `tim10_div_trigger`, `tim11`, `tim11_div_trigger`, `tima_reload`, `tima_write_reloading`, `tma_write_reloading`
- `acceptance/bits` — **3/3**: `mem_oam`, `reg_f`, `unused_hwio-GS`
- `acceptance/instr/daa`
- `acceptance/oam_dma/basic`, `acceptance/oam_dma/reg_read`
- `acceptance/ppu` — **5/12**: `intr_1_2_timing-GS`, `intr_2_0_timing`, `intr_2_mode0_timing`, `intr_2_mode3_timing`, `stat_irq_blocking`
- `acceptance` — `boot_regs-dmgABC`, `di_timing-GS`, `div_timing`, `ei_sequence`, `ei_timing`, `halt_ime0_ei`, `halt_ime0_nointr_timing`, `halt_ime1_timing`, `halt_ime1_timing2-GS`, `if_ie_registers`, `intr_timing`, `pop_timing`, `rapid_di_ei`, `reti_intr_timing`
- `emulator-only` — `mbc1/bits_bank1`, `mbc1/bits_ramg`, `mbc1/rom_16Mb`, `mbc2/bits_ramg`, `mbc2/bits_romb`, `mbc2/bits_unused`, `mbc2/rom_2Mb`, `mbc5/rom_32Mb`, `mbc5/rom_64Mb`
- `utils/dump_boot_hwio`

Known failing areas (documented, not hidden):

- **Instruction M-cycle timing** (`call_timing`, `jp_timing`, `ret_timing`, `push_timing`, `rst_timing`, `ld_hl_sp_e_timing`, `add_sp_e_timing`, `ret_cc_timing`, `call_cc_timing`, `jp_cc_timing`, …): the CPU performs each memory access at the start of its M-cycle and then ticks, which is one M-cycle off for some internal-delay instructions.
- **Boot ROM** (`boot_div-*`, `boot_hwio-*`, `boot_regs-*` except `dmgABC`): the emulator starts in the post-boot state and does not emulate the DMG boot ROM.
- **OAM DMA timing** (`oam_dma_timing`, `oam_dma_start`, `oam_dma_restart`, `oam_dma/sources-GS`): DMA copies 160 bytes instantly instead of over 640 T-cycles.
- **PPU timing details** (`hblank_ly_scx_timing-GS`, `intr_2_mode0_timing_sprites`, `intr_2_oam_ok_timing`, `lcdon_timing-GS`, `lcdon_write_timing-GS`, `stat_lyc_onoff`, `vblank_stat_intr-GS`): mid-scanline raster effects and STAT timing are approximate.
- **MBC1/2/5 ROM/RAM size tests** (`rom_512kb`, `rom_1Mb`, `rom_2Mb`, `rom_4Mb`, `rom_8Mb`, `ram_64kb`, `ram_256kb`, `multicart_rom_8Mb`, `mbc2/ram`, `mbc2/rom_512kb`, `mbc2/rom_1Mb`, `mbc5/rom_512kb`…`rom_16Mb`): banking edge cases for specific sizes are incomplete.
- `interrupts/ie_push`, `serial/boot_sclk_align-dmgABCmgb`, `madness/mgb_oam_dma_halt_sprites`, `manual-only/sprite_priority`, CGB-only `misc/*`.

### dmg_sound (Blargg)

**1 / 12 PASS** (`02-len ctr`). Results are read from the tests' SRAM output at `$A000`:

| Test | Result |
| --- | --- |
| `02-len ctr` | Passed |
| `01-registers` | Failed #2 (NR10–NR51 and wave RAM write/read) |
| `03-trigger` | Failed #3 (enabling in first half of length period should clock length) |
| `06-overflow on trigger` | Failed |
| `08-len ctr during power` | Failed |
| `09-wave read while on` | Failed |
| `10-wave trigger while on` | Failed |
| `11-regs after power` | Failed #4 (powering off shouldn't affect NR41) |
| `12-wave write while on` | Failed |
| `04-sweep`, `05-sweep details`, `07-len sweep period sync` | did not finish within 4000 frames (hang) |

The APU produces correct-sounding audio for games, but register-level quirks (length counter edge cases, sweep details, wave RAM access while the channel is on, power-off register state) are incomplete.

### dmg-acid2

Renders the expected face (eyes, nose, smile, "HELLO WORLD!" banner) — verified visually against the reference image.

### Homebrew games

| ROM | Result |
| --- | --- |
| `2048.gb` (Sanqui port) | Title screen renders; pressing Start via WASM input starts a game (4×4 grid with two `2` tiles, score line) |
| `tobu.gb` (tobu tobu girl) | Title screen renders ("SOUND BY potato-tan") |

Both produce non-silent stereo audio: 400 frames captured 602,102 (`2048.gb`) and 589,368 (`tobu.gb`) non-zero 16-bit samples at 44.1 kHz.

### WASM

- `web/bloodboy.wasm` — **68,322 bytes**.
- Node smoke test: `2048.gb` 120 frames in 87.8 ms (1,366 fps); `01-special.gb` 300 frames in 148.1 ms (2,026 fps) with serial `01-special\n\n\nPassed\n`.
- Headless Chrome loaded `web/index.html?rom=2048.gb` over HTTP, instantiated the WASM module, and rendered the 2048 title screen on the canvas.

## Benchmarks

`bench/results.json` (Windows 11, AMD64, Python 3.14, 600 frames, 5 runs, `2048.gb`):

| Metric | Value |
| --- | --- |
| Binary size (`bloodboy.exe`, release + LTO) | 273,408 bytes |
| WASM size (`web/bloodboy.wasm`) | 68,322 bytes |
| CLI startup (`--version`, median of 7) | 12.86 ms (min 11.75 ms) |
| Emulation, `2048.gb`, no audio | 166.67 µs/frame median → **5,999.9 fps** (max 6,044.8) |
| Emulation, `2048.gb`, with audio | 177.7–186.5 µs/frame → 5,360–5,626 fps |
| Emulation, `tobu.gb`, no audio | 230.2 µs/frame → 4,343 fps |

That is roughly 100× real-time (59.7 fps) on a single core without audio, and ~90× with audio capture enabled.

Reproduce:

```sh
blood build bloodboy.main --release --lto full -o bloodboy.exe
blood build bloodboy.bench.main --release --lto full -o bench/bloodboy_bench.exe
blood build bloodboy_wasm.main --release --emit cdylib --target wasm32-unknown-unknown -o web/bloodboy.wasm
python bench/run_all.py --rom path/to/2048.gb --frames 600 --runs 5
```

## Design notes

- **Timing model** — every memory access ticks 4 T-cycles after the access; the timer, PPU, APU and RTC advance inside `GameBoy.tick`. The timer uses a 4 T-cycle overflow delay with a deferred reload at the tick boundary so that TMA writes on the reload cycle are picked up and TIMA writes on the reload cycle are ignored.
- **PPU** — renders one scanline at a time at the start of each line (mode 2/3/0 timing is modelled for STAT interrupts; mid-line register changes are approximated).
- **APU** — sample generation is decoupled from the frame loop: `record_audio` accumulates 44.1 kHz stereo samples into a `Vec<u16>` that the CLI writes as WAV and the WASM frontend drains.
- **WASM state** — Blood has no mutable globals, so each emulator instance lives in a `std.hot` box addressed by an opaque `u64` handle passed from JavaScript.
- **Clean room** — implemented from public hardware documentation (Pan Docs, Mooneye test documentation, Blargg test sources) only; no emulator source code was copied.

## Known limitations

- DMG only (no CGB/SGB features, no CGB double-speed or palettes).
- No boot ROM: starts from the standard post-boot register/IO state.
- OAM DMA is an instant 160-byte copy (no 640 T-cycle transfer, no bus conflict timing).
- Mid-scanline raster effects (SCX/LCDC/window changes during a line) are approximate.
- MBC3 RTC advances by emulated cycles, not wall-clock time.
- APU register-level accuracy is partial (see dmg_sound above).
- No native windowed frontend: the CLI is headless (PPM/WAV output) and the interactive frontend is the browser canvas page. Blood's `pkg/ui` on Windows is experimental (Win32/D3D12/DirectWrite) and was not wired up.

## License

MIT — see [LICENSE](LICENSE).
