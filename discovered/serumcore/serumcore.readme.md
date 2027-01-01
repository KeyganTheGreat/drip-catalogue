# SerumCore (`serum`)

**SerumCore** is a lean, hardened fork of [`anomalyco/blood`](https://github.com/anomalyco/blood) built for fast local CLI utilities, systems experiments, and AI-agent coding loops.

> **Fork & Security Notice:** SerumCore is derived from `anomalyco/blood` under the MIT License (`Copyright (c) 2026 Anomaly`, preserved in [`LICENSE`](./LICENSE)). To reduce attack surface, **all unaudited cryptography (`std.crypto`), native TLS (`tls.Tls`), and unverified networking/database modules have been removed** from this distribution.

---

## Why SerumCore?

Upstream Blood delivers sub-second incremental type-checking and LLVM-backed native speed, but ships with early pre-alpha security and networking libraries that have not been independently audited. SerumCore strips the toolchain down to its core strengths:

* **Fast AI Feedback Loops:** Keeps the store-backed incremental checker (`serum check`) and fast test runner for rapid edit-verify cycles.
* **Reduced Attack Surface:** Removes unaudited native crypto, TLS, HTTP/gRPC/QUIC, and database implementations so they cannot be accidentally imported into real projects.
* **Transparent Attribution:** Tracks the exact upstream commit in [`FORK_ORIGIN.md`](./FORK_ORIGIN.md) for easier security auditing.

---

## What Was Removed (and How to Handle It)

| Removed Module | Recommended Alternative |
| :--- | :--- |
| `std.crypto`, `pkg/crypto`, `pkg/bls`, `pkg/kzg`, `pkg/secp256k1`, `pkg/jwt`, `pkg/s3`, `pkg/merkle` | Call an audited library (e.g., `libsodium` or `OpenSSL`) via FFI if cryptography is required. |
| `tls.Tls` (`pkg/tls`, `pkg/http/tls`, `std/os/ktls*`, `std/sys/*tls_roots*`) & external HTTP/gRPC/QUIC servers (`pkg/http`, `pkg/grpc`, `pkg/quic`, `pkg/mcp/http`, `pkg/otel/http`, `pkg/otel/grpc`) | Run SerumCore services strictly on `localhost` or Unix sockets behind an audited reverse proxy (**Caddy** or **Nginx**). |
| Unverified DB/wire drivers (`pkg/pg`, `pkg/redis`, `pkg/sql`, `pkg/bsqlite`, `pkg/kv`) | Isolate database access behind a tested sidecar or audited client library. |

> **Retained Internal Non-Security Helpers:** Minimal pure-Blood helpers remain solely where the compiler/runtime requires them:
> - `std.hash.sha256` (`std/hash/sha256.blood`) — non-secret FIPS 180-4 SHA-256 for toolchain `SHA256SUMS.txt` and Mach-O/content checksums (no hardware crypto intrinsics).
> - `std.map.SipKey` (`std/map/siphash.blood`) — SipHash-1-3 strictly for `std.SecureMap` hash-flooding resistance.
> - `std.hash.Blake3` (`std/hash.blood`) — incremental compiler store digesting.
> - `std.mem.volatile_zero` (`std/mem.blood`) and `git.git_sha1` (`pkg/git/oid_sha1.blood`) — buffer wiping and legacy Git object ID compatibility.
>
> Do **not** treat these internal helpers as audited cryptography.

---

## Current Status & Limitations

SerumCore inherits upstream's **early pre-alpha** status and is **not recommended for production systems handling sensitive user data**:

* **Ownership Checker:** Upstream's ownership checker is still stabilizing and may not catch every memory-safety edge case.
* **Breaking Changes:** APIs and CLI flags may change before `v1.0`.
* **Platform Support:** Primarily tested on Linux and macOS; Windows support remains experimental.

---

## Quick Start

Default configuration and cache directories are isolated from upstream:
* **Config / Toolchain Root:** `~/.serumcore`
* **Compiler Cache:** `~/.cache/serumcore`

```bash
# Verify installation and version
serum --version

# Run fast incremental type-checking
serum check

# Run the test suite
serum test

# Build a release binary
serum build --release
```

## License & Origin

- Licensed under the MIT License — see [`LICENSE`](./LICENSE) (`Copyright (c) 2026 Anomaly`).
- Third-party notices are preserved in [`THIRD-PARTY-NOTICES.md`](./THIRD-PARTY-NOTICES.md) and [`UNICODE-LICENSE.txt`](./UNICODE-LICENSE.txt).
- Exact upstream snapshot details are recorded in [`FORK_ORIGIN.md`](./FORK_ORIGIN.md).
