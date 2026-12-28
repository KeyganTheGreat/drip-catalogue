<p align="center">
  <img src="assets/blood-header.gif" alt="BloodDesk — Remote desktop, rewritten in Blood" width="100%" />
</p>

<p align="center">
  <strong>Zero-bloat, GPU-accelerated, post-quantum remote desktop written in <a href="https://blood-lang.org">Blood</a>.</strong><br/>
  No Electron. No Flutter. No accounts. Open, scan the QR, control your PC at 60 FPS over Wi-Fi or 4G/5G.
</p>

<p align="center">
  <a href="https://github.com/Dafenxz0/blooddesk/releases/download/v0.9.1/blooddesk-windows-x86_64.exe"><img src="https://img.shields.io/badge/Windows-1.54_MiB-d9143a?style=for-the-badge" alt="Download Windows" /></a>
  <a href="https://github.com/Dafenxz0/blooddesk/releases/download/v0.9.1/blooddesk-android.apk"><img src="https://img.shields.io/badge/Android_APK-145_KB-111319?style=for-the-badge" alt="Download Android APK" /></a>
  <a href="https://github.com/Dafenxz0/blooddesk/releases/download/v0.9.1/blooddesk-promo.mp4"><img src="https://img.shields.io/badge/Launch_Film-1080p60-111319?style=for-the-badge" alt="Watch Launch Film" /></a>
  <a href="https://github.com/Dafenxz0/blooddesk/releases/tag/v0.9.1"><img src="https://img.shields.io/badge/Release-v0.9.1-111319?style=for-the-badge" alt="Release v0.9.1" /></a>
</p>

<p align="center">
  <img src="assets/blood-divider.gif" alt="" width="100%" />
</p>

## Quick Start

| 1. Open on Windows | 2. Scan on Android | 3. Control Anywhere |
| :--- | :--- | :--- |
| Run [`blooddesk-windows-x86_64.exe`](https://github.com/Dafenxz0/blooddesk/releases/download/v0.9.1/blooddesk-windows-x86_64.exe). Your QR appears in `<1s` and goes online over 4G/5G automatically. | Install [`blooddesk-android.apk`](https://github.com/Dafenxz0/blooddesk/releases/download/v0.9.1/blooddesk-android.apk) and tap **Escanear QR** — built-in camera scanner, zero external apps. | Hardware 60 FPS GPU H.264, touch & trackpad control, pinch-zoom `1×–8×`, or open the embedded web viewer from any browser. |

<p align="center">
  <img src="assets/blood-showcase.jpg" alt="BloodDesk — Desktop & Android" width="100%" />
</p>

- **Native Desktop (`1.54 MiB` · `17.4 MB` RAM):** Pure Win32 C11 darkroom UI with always-on 4G TLS 1.3 tunnel, automatic free-port selection, and full Windows/Linux CLI (`host`, `server`, `bench`).
- **Native Android (`145.3 KB`):** Built-in `Camera2` QR scanner, zero-copy `MediaCodec` H.264 with stale-frame drop, single-row `46dp` keyboard strip flush above Gboard, and 1-tap saved PCs.
- **Engine & Post-Quantum Crypto:** 1-pass DXGI BGRA→NV12 GPU H.264 (`1.51 ms`), AVX2 dirty tiles (`5,464 FPS`), hybrid **NIST FIPS 203 ML-KEM-768 + X25519**, and `0 unsafe` in Blood core.

<p align="center">
  <img src="assets/blood-divider.gif" alt="" width="100%" />
</p>

## BloodDesk vs RustDesk

| Metric | BloodDesk `v0.9.1` | RustDesk `v1.5.5` | Difference |
| :--- | :---: | :---: | :---: |
| **Windows Executable** | **`1.54 MiB`** | `25.17 MB` | **`16.3×` smaller** |
| **Android Signed APK** | **`145.3 KB`** *(with QR scanner)* | `27.98 MB` | **`197×` smaller** |
| **Idle Memory (RSS)** | **`5.1 MiB`** CLI · **`17.4 MB`** GUI | `~180–350 MiB` | **`~15×` lighter** |
| **Browser Client** | **Embedded in binary** | Separate deployment | **Zero install** |
| **Rendezvous + Relay** | **1 binary** (`blooddesk server`) | 2 binaries (`hbbs` + `hbbr`) | **Unified** |
| **Crypto & Verification** | **ML-KEM-768 PQC · `pkg/verify` 29/29** | Classical Curve25519 · Unit tests | **Formally proved** |

---

<details>
<summary><strong>Benchmarks</strong> — Live 4G/5G WAN &amp; reproducible <code>blooddesk bench</code></summary>

<br/>

| Workload | Measured Result | Notes |
| :--- | :---: | :--- |
| **Live 4G/5G WAN GPU H.264 (`wss://`)** | **`46–52 FPS` · `57 ms` RTT** | `212–381 KB/s` · `1720×720 → 3440×1440` native |
| **1-Pass DXGI → NV12 NVENC** | **`1.51 ms` (720p) · `4.46 ms` (1440p)** | Zero 20 MB RGBA copy · `0.01 ms` idle skip |
| **1080p Dirty-Tile Delta (`Raw` / `DeflateRaw` / `Zstd`)** | **`5,464` / `4,651` / `4,524 FPS`** | `575–657 B/frame` (`14,425×` vs raw) |
| **Post-Quantum ML-KEM-768 (0 unsafe)** | **`39 µs` keygen · `38 µs` enc · `35 µs` dec** | `702 µs` full Hybrid X25519 + ML-KEM-768 KEX |
| **AES-256-GCM AEAD (64 KiB, AES-NI)** | **`4,657–5,403 MB/s`** | `ChaCha20-Poly1305`: `3,470 MB/s` |
| **BDK1 16B Wire Header Decode (2M frames)** | **`816 M frames/s`** | `@budget(max_heap_allocs: 0)` |

</details>

<details>
<summary><strong>Build from Source</strong> — Blood <code>v0.0.24</code>, Clang 16+ &amp; Android SDK 34</summary>

<br/>

```bash
git clone https://github.com/Dafenxz0/blooddesk.git
cd blooddesk

# Verify types, 0 lint findings, and all 29 tests + formal proofs
blood check && blood lint && blood test

# Build native executable (Windows GUI+CLI or Linux CLI)
blood build -o blooddesk
```

```powershell
# Build & sign the 145 KB Android APK
powershell -ExecutionPolicy Bypass -File android/build.ps1
```

</details>

<details>
<summary><strong>Architecture &amp; Formal Verification</strong> — Pipeline &amp; <code>pkg/verify</code> proofs</summary>

<br/>

- **Capture &amp; Encode:** 1-pass DXGI Desktop Duplication BGRA → NV12 + native Windows cursor → Media Foundation GPU H.264 MFT (NVENC / QSV / AMF), with GDI DIB &amp; 64×64 AVX2 tile fallbacks; runtime `dlopen` X11 + XTest on Linux.
- **Formally Verified Session State Machine (`src/session_tests.blood`):** Exhaustive `pkg/verify` model checking proves unauthenticated or `ViewOnly` peers can never inject input, 3 invalid PINs enforce `LockedOut`, and anti-replay counters never regress (`29/29` passed, `0` lint findings).

</details>

<br/>

<p align="center">
  <sub>Blood <code>v0.0.24</code> is pre-alpha with unaudited crypto — use over trusted networks or TLS. MIT © <a href="https://github.com/Dafenxz0">Dafenxz0</a> · QR decode via Apache-2.0 <a href="https://github.com/zxing/zxing">ZXing Core</a>.</sub>
</p>
