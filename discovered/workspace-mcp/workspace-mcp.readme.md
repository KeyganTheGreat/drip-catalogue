# workspace-mcp

Native **Blood `v0.0.25`** single-binary CLI and JSON-RPC 2.0 stdio MCP server (`workspace_mcp` `v0.2.0`) for AI agents to inspect local workspaces, Git repositories, disk usage, large files, exact duplicates, and regenerable cache/build directories — **sandboxed and offline**. The 7 inspection tools are **100% read-only**; since `v0.2.0` one guarded tool, `ws_cleanup_delete`, can delete an allowlisted cache/build directory behind a 2-layer confirmation.

## Requirements
- **v0.1.0 (WSP-001):** Read-only workspace intelligence CLI + stdio MCP (7 tools)
- WSP-002 — Guarded Cache & Build Cleanup (2-Layer Confirmation), `v0.2.0`
- Blood toolchain: `v0.0.25` (uses only built-in `.Blood` packages: `mcp`, `mcp.stdio`)

## Build

```bash
blood pkg fetch
blood check
blood build
```

This compiles the native binary `./workspace_mcp`.

## CLI Usage

Workspace root resolution order: `--root <dir>` -> `WORKSPACE_ROOT` env var -> current directory (`.`).

```bash
./workspace_mcp --version
./workspace_mcp --root /path/to/workspace overview --json
./workspace_mcp --root /path/to/workspace du --max-depth 2 --limit 20 --json
./workspace_mcp --root /path/to/workspace large --min-bytes 1048576 --ext mp4 --limit 10 --json
./workspace_mcp --root /path/to/workspace dupes --min-bytes 1024 --limit 20 --json
./workspace_mcp --root /path/to/workspace repos --max-depth 4 --json
./workspace_mcp --root /path/to/workspace cleanup --limit 20 --json
./workspace_mcp --root /path/to/workspace find "ประชุม" --ext md --json

# WSP-002 guarded cleanup: preview (default), then delete
./workspace_mcp --root /path/to/workspace cleanup-delete web/node_modules --json
WORKSPACE_ALLOW_DELETE=1 ./workspace_mcp --root /path/to/workspace cleanup-delete web/node_modules --confirm --json
WORKSPACE_ALLOW_DELETE=1 ./workspace_mcp --root /path/to/workspace cleanup-delete py/.venv --confirm --include-caution --json
```

## Stdio MCP Server

Run as a JSON-RPC 2.0 stdio MCP server:

```bash
WORKSPACE_ROOT=/path/to/workspace ./workspace_mcp mcp
# or
./workspace_mcp --root /path/to/workspace mcp
```

### Exposed Tools (7 Read-Only Tools + 1 Guarded Delete Tool)

| Tool | Description |
|---|---|
| `ws_overview` | Total size, file/dir/symlink counts, top subdirectories, `elapsed_ms` |
| `ws_disk_usage` | Directory sizes sorted descending (`path`, `bytes`, `file_count`, `depth`) |
| `ws_large_files` | Largest files with optional `min_bytes`, `ext`, and `limit` |
| `ws_find_duplicates` | Exact duplicate groups (size-bucketed, 128-bit streamed hash + byte-for-byte verified) |
| `ws_git_repos` | Git repos under root with `branch`, `head_commit`, `dirty`, `dirty_files` |
| `ws_cleanup_candidates` | Regenerable cache/build dirs (`node_modules`, `target`, `dist`, `build`, `.next`, `__pycache__`, `.venv`, etc.) — report only |
| `ws_find_files` | Case-insensitive filename/path search (UTF-8 / Thai safe), extension, and size range |
| `ws_cleanup_delete` | **v0.2.0** Guarded deletion of one allowlisted cache/build directory (`path`, `dry_run?` default `true`, `confirm?` default `false`, `include_caution?` default `false`) |

## Guarded Cleanup Delete (WSP-002, v0.2.0)

`ws_cleanup_delete` / `cleanup-delete <rel_path> [--dry-run] [--confirm] [--include-caution] [--json]`

**2-layer confirmation.** Deletion is disabled unless the server/CLI runs with `WORKSPACE_ALLOW_DELETE=1`.
By default the call is a **dry-run preview** (`dry_run` defaults to `true`; `confirm` defaults to `false`) and returns
`target`, `tier`, `category`, `file_count`, `dir_count`, `symlink_count`, `bytes_freed`, `deleted: false`, `dry_run: true`, `allow_delete_env`
without touching the disk.

Actual deletion happens **only** when all of these hold:

1. env `WORKSPACE_ALLOW_DELETE=1`
2. `confirm: true` (CLI: `--confirm`)
3. `dry_run: false` (MCP must pass it explicitly; CLI: `--confirm` without `--dry-run`)

If `confirm: true` and `dry_run: false` are given but `WORKSPACE_ALLOW_DELETE` is not `1`, the call fails with a clear error and deletes nothing.

**Allowlist (basename of the target directory):**

| Tier | Names | Extra gate |
|---|---|---|
| `safe` | `node_modules`, `__pycache__`, `.pytest_cache`, `.mypy_cache`, `.ruff_cache`, `.next`, `.nuxt`, `.turbo`, `.vite`, `.parcel-cache`, `dist`, `coverage`, `target`, `pip`, `uv`, `Homebrew`, `openbot-updater`, `chrome-devtools-mcp` | none |
| `caution` | `.venv`, `venv`, `build`, `out`, `.cache` | requires `include_caution: true` / `--include-caution` |

Anything else (`src`, `vault`, `.git`, `.gradle`, `DerivedData`, the workspace root `.`, regular files) is rejected even with the env gate and `confirm: true`.

**Sandbox & symlinks.** The target must be a relative path strictly inside `WORKSPACE_ROOT`: `..`, absolute paths, the root itself, a target that is a symlink, and symlinked parent components are rejected. Removal uses native Blood `std.sys.Fs.remove_tree` (directories opened `O_NOFOLLOW`, entries removed with `unlinkat`), so symlinks inside the target are unlinked and never followed. No shell `rm -rf` is used.

`ws_cleanup_candidates` / `cleanup` now also report `tier` (`safe` or `caution`) per candidate; reported-only names outside the delete allowlist (`.gradle`, `DerivedData`) are shown as `caution` and are never deletable.

## Verification

```bash
python3 tests/test_wsp001_contract.py
python3 tests/test_wsp002_cleanup_contract.py
# Optional real-world benchmark on any directory (read-only):
python3 tests/test_wsp001_contract.py --bench-dir /path/to/dir
```

## Platform Compatibility & Verified Benchmarks

| Platform | Status | Contract Suite | Notes |
|---|---|---|---|
| **Linux x86_64** (Blood `v0.0.25`, Clang 19) | Verified | **49/49 PASS** | 870-file Markdown repo: `overview` 3.90 ms, `dupes` 3.53 ms, `repos` 7.85 ms |
| **macOS arm64** (Apple M3, Blood `v0.0.25`, Apple Clang 21) | Verified | **48/48 PASS** | 870-file Markdown repo: `overview` 9.17 ms, `dupes` 21.29 ms, `repos` 42.25 ms; 46,514-file workspace (4.2 GiB): 5 CLI scans in 2.08 s |
| **Windows 11 x86_64** (Smart App Control ON) | Blocked natively | — | `blood.exe` from `anomalyco/blood` `v0.0.25` is unsigned and blocked by Windows Smart App Control (`An Application Control policy has blocked this file`). Use **WSL (Ubuntu)** instead if Smart App Control is enabled. |

| Suite (Linux x86_64, v0.2.0) | Result |
|---|---|
| `tests/test_wsp001_contract.py` | 49/49 PASS (assertions updated for v0.2.0: version `0.2.0`, 8 tools in `tools/list`, read-only annotation check scoped to the 7 WSP-001 tools, and the write-API source audit allows `Fs.remove_tree` only in `cleanup_delete.blood`) |
| `tests/test_wsp002_cleanup_contract.py` | 43/43 PASS |

## License

MIT — see [LICENSE](LICENSE).
