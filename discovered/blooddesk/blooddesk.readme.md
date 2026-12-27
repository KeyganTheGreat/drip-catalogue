<p align="center">
  <img src="assets/hero-banner.png" alt="BloodDesk — Zero-Install Remote Desktop in Blood" width="100%" />
</p>

<p align="center">
  <img src="assets/logo.png" alt="BloodDesk Logo" width="84" />
</p>

<h1 align="center">BloodDesk</h1>

<p align="center">
  <strong>Ultra-fast, post-quantum secured, memory-safe portable remote desktop engine for Windows &amp; Linux CLI, vertical <code>36.5 KB</code> Android APK with QR pairing &amp; RustDesk-style key combos, unified Rendezvous/Relay server, and zero-install browser viewer written in <a href="https://blood-lang.org">Blood</a>.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/language-Blood_v0.0.24-e11d48?style=for-the-badge" alt="Blood v0.0.24" />
  <img src="https://img.shields.io/badge/1080p_delta-5,405_FPS-ff1e42?style=for-the-badge" alt="5405 FPS 1080p Delta" />
  <img src="https://img.shields.io/badge/post--quantum-ML--KEM--768-d9143a?style=for-the-badge" alt="NIST FIPS 203 ML-KEM-768" />
  <img src="https://img.shields.io/badge/portable_cli-1.37_MB-10b981?style=for-the-badge" alt="1.37 MB Portable CLI" />
  <img src="https://img.shields.io/badge/android_apk-48.5_KB-0ea5e9?style=for-the-badge" alt="48.5 KB Vertical Android APK" />
  <img src="https://img.shields.io/badge/verify-27/27_Proved-f59e0b?style=for-the-badge" alt="27/27 Proved" />
</p>

---

**BloodDesk** reimagines **AnyDesk** and **RustDesk** from first principles in **Blood** — no Electron, no Flutter runtime, no Garbage Collector, no lifetimes, and **zero `unsafe` in Blood core**.

A single **`1.36 MB`** portable native executable (Windows & Linux CLI) plus a **`36.5 KB`** signed vertical Android APK includes:
- **Live Desktop Host (Windows & Linux CLI)** with DXGI Desktop Duplication GPU capture (GDI DIB fallback) + `SendInput` on Windows, runtime-loaded X11 + XTest (`dlopen`, zero compile-time X11 dev headers) on Linux, and UTF-8 Terminal QR + CRC-16 short Pairing Codes.
- **Vertical Portrait Native Android APK (`36.5 KB`)** with QR / short Pairing Code onboarding (no IP/port typing), 1-tap Saved Devices, pinch-to-zoom (`1×–4×`), and RustDesk-style sticky `Ctrl`/`Alt`/`Shift`/`Win` + `Ctrl+C`, `Ctrl+V`, `Alt+Tab`, `Win+D`, `Ctrl+Alt+Del` combos.
- **Zero-Install Browser Viewer** embedded straight into the binary: open `http://<host>:21118` on any device with parallel `Promise.all` + `DecompressionStream('deflate-raw')` decoding and hardened CSP headers.
- **Post-Quantum Hybrid Cryptography:** pure 0-unsafe NIST FIPS 203 **ML-KEM-768** + X25519 hybrid key exchange, hardware-accelerated **AES-256-GCM (AES-NI)** & **ChaCha20-Poly1305** AEAD, and constant-time PIN authentication (`std.crypto.ct_eq`).
- **64×64 AVX2 Dirty-Tile Differential Codec** (`~4,651 FPS` browser / `~5,464 FPS` LAN) combining 0-collision band-skip `memcmp`, 4-byte `Solid` RLE, raw DEFLATE, and Zstandard.
- **Unified Rendezvous + Relay Server** replacing both RustDesk's `hbbs` and `hbbr` in one binary, formally verified with `pkg/verify` (`26/26` passed, `0` lint findings).

---

## Why BloodDesk?

| Dimension | BloodDesk (Blood) | RustDesk (Rust + Flutter) | AnyDesk (C++ Proprietary) |
| :--- | :---: | :---: | :---: |
| **Executable Size** | **~1.36 MB** Win/Linux CLI + **36.5 KB** Android APK | ~35–60 MB | ~15–20 MB |
| **Idle Memory (RSS)** | **5.1 MiB** | ~180–350 MiB | ~80–150 MiB |
| **Post-Quantum Crypto** | **Hybrid X25519 + NIST FIPS 203 ML-KEM-768** | Classical Curve25519 | Classical RSA/TLS |
| **Viewer Install Required** | **No** (embedded HTML5 PWA + **36.5 KB** vertical APK w/ QR) | Yes (Desktop/Mobile app) | Yes (Desktop/Mobile app) |
| **Rendezvous + Relay Server** | **1 unified binary** (`blooddesk server`) | 2 binaries (`hbbs` + `hbbr`) | Proprietary cloud |
| **Core Memory Safety** | **0 `unsafe` in Blood core** | Rust + C/C++/Dart FFI | Unmanaged C++ |
| **Formal State Verification** | **Exhaustive `pkg/verify` model check** | Unit tests | Closed source |
| **Self-Hosting & Licensing** | **100% MIT Open Source** | AGPL / Pro paywall | Commercial nag screens |

---

## Zero-Install Browser Viewer

Start `blooddesk host` and open the URL from any browser on your LAN — no client app, no CDN, no account, no commercial-use popups:

<p align="center">
  <img src="assets/web-viewer-preview.png" alt="BloodDesk Zero-Install Web Viewer" width="100%" />
</p>

- **Real-time telemetry HUD:** live FPS, measured RTT `ms`, KB/s bandwidth, dirty tile count, Clipboard push, `Fit / 1:1`, `Control / View only`, mobile `Keys`, and Fullscreen mode.
- **Parallel native browser decompression:** dirty 64×64 tiles decompress concurrently via `Promise.all` + `DecompressionStream('deflate-raw')` onto an HTML5 `<canvas>` with zero third-party scripts and hardened CSP / `X-Frame-Options` headers.
- **Constant-time PIN authentication & brute-force lockout:** `ct_eq_bytes` prevents timing side-channels, and 3 consecutive invalid PINs transition the verified session state machine to `LockedOut`.

---

## Native Vertical Android Client (`36.5 KB` Signed APK)

BloodDesk ships a zero-dependency vertical portrait Android client in [`android/`](android/) — **no AndroidX, no Flutter, no Compose, no OkHttp** — compiling directly with Android SDK `aapt2` + `d8` + `apksigner` into a **`36.5 KB`** APK (`~1,000×` smaller than RustDesk's ~35 MB APK):

- **Zero IP/Port Typing:** scan the UTF-8 **Terminal QR** printed by `blooddesk host` (`blooddesk://p/...` deep link) or enter the CRC-16 checked short Pairing Code (`BDK-XXXXX-XXXXX-XXXXX-XXXXX`).
- **Saved Devices Quick Access:** RustDesk-style vertical home list persisting paired hosts for instant 1-tap connect, rename, and removal.
- **Vertical Portrait Streaming + Key Combos:** pinch-to-zoom (`1×–4×`), 2-finger pan/scroll, sticky `Ctrl` / `Alt` / `Shift` / `Win` modifiers, and 1-tap `Ctrl+C`, `Ctrl+V`, `Alt+Tab`, `Win+D`, `Ctrl+Alt+Del`, `Esc`, `Tab`, `R-Click`, and arrow keys.
- **Direct `TCP_NODELAY` + Native C `zlib` (`14 µs` live `3440×1440` delta decode)** with tile-granular dirty-rect GPU `SurfaceView` blitting.

```powershell
# Build & sign blooddesk-android.apk locally (Android SDK 34 + JDK 17)
powershell -ExecutionPolicy Bypass -File android/build.ps1
```

---

## Measured Performance Benchmarks

Every metric below was measured directly on Windows 11 x86-64 using Blood `v0.0.24` (`blood build -o blooddesk.exe`) and is **100% reproducible** by running `blooddesk bench` on your own machine:

| Workload | Encode | Decode | Throughput / FPS | Wire Size / Metric |
| :--- | :---: | :---: | :---: | :--- |
| **1080p Desktop Editing (DeflateRaw · Browser/Android)** | `215 µs` | `15 µs` | **~4,651 FPS** | `657 B/frame` (`12,624×` vs raw) |
| **1080p Desktop Editing (Zstd · Native P2P)** | `221 µs` | `19 µs` | **~4,524 FPS** | `575 B/frame` (`14,425×` vs raw 8.1 MiB) |
| **1080p Desktop Editing (Raw · Gigabit LAN)** | `183 µs` | `3 µs` | **~5,464 FPS** | Bit-exact AVX2 `memcmp` band-skip |
| **1440p Desktop Editing (Zstd · Native P2P)** | `309 µs` | `18 µs` | **~3,236 FPS** | `564 B/frame` (`26,144×` vs raw 14.4 MiB) |
| **1080p Heavy Scroll (~25% complex dirty · DeflateRaw)** | `3.03 ms` | `1.76 ms` | **~330 FPS** | `144/510` dirty tiles (`10×` reduction) |
| **Post-Quantum NIST FIPS 203 ML-KEM-768 (0 unsafe)** | `38 µs` encaps | `35 µs` decaps | **`39 µs` keygen** | `702 µs` Hybrid X25519+ML-KEM-768 KEX |
| **AES-256-GCM Hardware-Accelerated AEAD (64 KiB)** | — | — | **~4,657–5,403 MB/s** | `24–28 µs` round-trip (`AES-NI=true`) |
| **ChaCha20-Poly1305 E2EE Transport (64 KiB)** | — | — | **~3,470 MB/s** | `37 µs` round-trip per 64 KiB frame |
| **BDK1 16-Byte Wire Header Decode (2M frames)** | — | — | **~816 M frames/s** | **`heap_allocs_delta = 0`** |
| **Live OS Monitor Capture (`3440×1440` DXGI GPU)** | `12 ms` | — | **~77–80 FPS** | Real 5-megapixel DXGI Desktop Duplication |
| **Idle Startup Memory / Portable Footprint** | — | — | **5.1 MiB RSS** | **`1.36 MiB` Win/Linux CLI + `36.5 KB` APK** |

```text
Run it yourself:
$ ./blooddesk.exe bench
```

---

## Architecture

<p align="center">
  <img src="assets/architecture.png" alt="BloodDesk Architecture" width="100%" />
</p>

### Pipeline Breakdown

1. **Typed-Effect Platform Abstraction (`src/platform.blood`, `native/platform_win32.c`, `native/platform_posix.c`):**
   - `service DeskPlatform` decouples screen capture, mouse/keyboard injection, and clipboard access from OS APIs.
   - **Windows (`native/platform_win32.c`):** DXGI Desktop Duplication GPU capture (`~77–80 FPS` at `3440×1440`) with automatic persistent Win32 DIB fallback, `timeBeginPeriod(1)` pacing, `SendInput`, and clipboard sync.
   - **Linux (`native/platform_posix.c`):** runtime `dlopen("libX11.so.6")` + `dlopen("libXtst.so.6")` screen capture and input injection with graceful headless fallback and zero compile-time X11 dev-header requirements.
2. **64×64 AVX2 Dirty-Tile Differential Codec (`src/codec.blood`):**
   - Band-level + row-wise LLVM AVX2 `memcmp` (`slice.eq`) against the previous frame skips unchanged regions with **zero hash collisions** (`~4,651 FPS` at 1080p; `0` dirty tiles = `8` bytes on the wire).
   - Uniform UI backgrounds hit the **4-byte `TileEncoding.Solid` fast path** (`16,384 B → 4 B`).
   - Complex dirty tiles compress into pre-allocated scratch buffers via **Zstd** (native peers) or **raw DEFLATE** (browser & Android C `zlib`), automatically falling back to `Raw` when incompressible.
3. **Post-Quantum & BDK1 Framing (`src/pqc.blood`, `src/crypto.blood`, `src/proto.blood`, `src/qr.blood`):**
   - Pure 0-unsafe **NIST FIPS 203 ML-KEM-768** (`39 µs` keygen / `38 µs` encaps / `35 µs` decaps) combined with X25519 hybrid key exchange (`702 µs` full handshake), Ed25519 identities, HKDF-SHA256, hardware **AES-256-GCM (`AES-NI`)**, and **ChaCha20-Poly1305** AEAD.
   - 16-byte aligned BDK1 wire header verified at `@budget(max_heap_allocs: 0)` (`~816 M headers/s`).
   - Pure Blood **ISO/IEC 18004 QR generator** + Crockford Base32 CRC-16 short Pairing Codes (`BDK-XXXXX-...`).
4. **Unified Rendezvous + Relay Server (`src/session.blood`, `src/net.blood`):**
   - Single-process replacement for `hbbs` + `hbbr`: 9-digit Device ID registration, heartbeat TTL eviction, peer lookup, and one-time relay ticket allocation — tested deterministically in memory using Blood's `std.sim.NetEnv`.

---

## Quickstart

### Prerequisites
- **[Blood `v0.0.24`](https://github.com/anomalyco/blood)** (`install.ps1` on Windows or `install.sh` on macOS/Linux)
- **Clang 16+** (`winget install LLVM.LLVM` on Windows, Xcode CLT on macOS, or `clang` on Linux)

### Build, Verify & Run

```bash
git clone https://github.com/Dafenxz0/blooddesk.git
cd blooddesk

# 1. Type-check, lint (0 warnings), and run all 26 tests + formal model checker
blood check
blood lint
blood test

# 2. Build the single ~1.36 MB native binary (Windows or Linux CLI)
blood build -o blooddesk

# 3. Run the reproducible benchmark suite on your machine
./blooddesk bench

# 4. Start the live desktop host + Terminal QR + embedded zero-install browser viewer
./blooddesk host --port 21118 --pin 482917 --fps 60
# -> Scan the printed QR in the 36.5 KB Android app, or open http://<lan-ip>:21118 in any browser!
```

### Other Commands

```bash
# Show generated 9-digit Device ID, Ed25519 public key, and detected monitor
./blooddesk info

# Run the unified Rendezvous + Relay server (hbbs + hbbr in one binary)
./blooddesk server --port 21116

# Resolve a 9-digit Device ID against a BloodDesk Rendezvous server
./blooddesk connect --id "530 230 630" --server 127.0.0.1:21116
```

---

## Formal Verification & Testing

BloodDesk leverages Blood's first-class verification ecosystem (`pkg/verify` + `std.sim.NetEnv` + `@budget`):

- **Exhaustive Finite Model Checking (`src/session_tests.blood`):** `verify.spec.explore` + `verify.spec.conform` prove across every reachable state that:
  1. Unconnected sessions can **never** hold `ViewOnly` or `FullControl` privileges.
  2. Unauthenticated or `ViewOnly` sessions can **never** inject mouse/keyboard/clipboard events.
  3. 3 failed authentication attempts strictly enforce `LockedOut`.
  4. Sequence numbers can **never** regress (anti-replay).
- **Property-Based Testing with Shrinking (`src/proto_tests.blood`, `src/codec_tests.blood`):** verifies bit-exact pixel round-trips and wire serialization across randomized inputs.
- **Zero-Allocation Hot-Path Gate (`src/proto_tests.blood`):** enforces `@budget(max_heap_allocs: 0)` on `decode_header`.
- **In-Memory Deterministic Networking (`src/net_tests.blood`):** tests full BDK1 packet framing over `std.sim.NetEnv` virtual sockets without touching OS ports.

> **Security & Pre-Alpha Notice:** Blood is currently in early pre-alpha (`v0.0.24`), and its standard library cryptography primitives (`std.crypto`) are explicitly unaudited. Use BloodDesk on trusted LANs, over WireGuard/Tailscale, or behind an audited TLS reverse proxy (Caddy/Nginx) until Blood reaches 1.0 cryptographic audits.

---

## Project Structure

```text
blooddesk/
├── package.blood              # Blood manifest, Win32 DXGI + Linux dlopen link targets
├── native/
│   ├── platform_win32.c       # DXGI Desktop Duplication GPU capture + GDI DIB fallback + SendInput
│   └── platform_posix.c       # Runtime dlopen(libX11 + libXtst) Linux capture & input injection
├── src/
│   ├── main.blood             # Windows & Linux CLI (host, server, connect, bench, info)
│   ├── proto.blood            # BDK1 16-byte wire protocol & 9-digit Device ID codec
│   ├── pqc.blood              # Pure 0-unsafe NIST FIPS 203 ML-KEM-768 + Hybrid X25519 KEX
│   ├── crypto.blood           # Ed25519, HKDF-SHA256, AES-256-GCM (AES-NI) & ChaCha20-Poly1305
│   ├── qr.blood               # ISO/IEC 18004 QR generator (Terminal UTF-8 + SVG) & CRC-16 Pair Code
│   ├── codec.blood            # 64x64 AVX2 memcmp dirty-tile codec + adaptive QoS
│   ├── session.blood          # Verified session security state machine & hbbs+hbbr directory
│   ├── web.blood              # RFC 6455 WebSocket + polished Unslop HTML5 viewer & QR modal
│   ├── net.blood              # TCP rendezvous/relay server & live streaming host loop
│   ├── platform.blood         # DeskPlatform typed-effect service + OS & Synthetic layers
│   ├── bench.blood            # Reproducible 1080p/1440p, ML-KEM-768, AES-NI, wire & DXGI benchmarks
│   └── *_tests.blood          # 26 unit, PQC, QR, property, simulated-net & pkg/verify proofs
├── android/                   # Zero-dependency 36.5 KB vertical portrait Android APK (QR + Saved Devices + combos)
├── promo-video/               # Remotion 1080p promotional video + 128 BPM arterial synth soundtrack
└── assets/                    # Official logo, hero banner, architecture diagram & viewer showcase
```

---

## Roadmap

- [x] `v0.1.0` — BDK1 wire protocol, 64×64 dirty-tile codec, ChaCha20-Poly1305 AEAD, formal `pkg/verify` model checking, Win32 capture/input/clipboard, unified `hbbs+hbbr` server, zero-install browser viewer.
- [x] `v0.2.0` — Native zero-dependency Android APK (`28.5 KB`), Unslop + tactile UI polish, constant-time PIN auth & CSP headers, Nano Banana brand logo & Remotion promo video.
- [x] `v0.3.0` — Pure 0-unsafe **NIST FIPS 203 ML-KEM-768 + X25519** post-quantum crypto, **DXGI Desktop Duplication GPU capture** (`~77–80 FPS` 5MP), **AVX2 `memcmp` `4,651 FPS` codec**, Linux runtime `dlopen` X11+XTest backend, **Terminal/Web QR + CRC-16 Pairing Codes**, vertical portrait **36.5 KB Android APK** with Saved Devices & RustDesk key combos.
- [x] `v0.4.0` — **4G/5G WAN over TLS 1.3 (`wss://`)** with zero port forwarding (`blooddesk-wan.ps1` + `--public`), **DXGI dirty-rect capture (`~102 FPS` at `3440×1440`) + live cursor**, **`5,405 FPS` delta**, live **`4G / HD / RAW`** switcher (`1720×720` Turbo 4G mode), **48.5 KB flagship Android APK** (async TX queue, Precision Trackpad + Direct Touch, focal pinch-zoom, Gboard Unicode IME, bidirectional clipboard, auto-reconnect, edge-to-edge notch insets & collapsible RustDesk dock).
- [ ] `v0.5.0` — Direct UDP NAT hole-punching & QUIC transport multiplexing (`pkg/quic`), PipeWire/Wayland native capture, live audio & chunked drag-and-drop file transfers.

---

## License

MIT © [Dafenxz0](https://github.com/Dafenxz0)
