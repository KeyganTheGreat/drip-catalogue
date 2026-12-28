# Blood Impact

![Blood 0.0.25](https://img.shields.io/badge/Blood-0.0.25-9e2539?style=for-the-badge)
[![MIT license](https://img.shields.io/github/license/arsyadal/blood-impact?style=for-the-badge)](LICENSE)

**Know which callers and tests to check before changing a Blood function.**

Blood Impact is a local MCP server for developers and coding agents working in [Blood](https://github.com/anomalyco/blood). Its `change_impact` tool combines the compiler's function signature, caller analysis, and test selection in one response. It does not edit source or run tests.

## Build and connect

Install [Blood 0.0.25](https://github.com/anomalyco/blood/releases/tag/v0.0.25), then build from this repository:

```sh
git clone https://github.com/arsyadal/blood-impact.git
cd blood-impact
blood build -o ./blood-impact
```

In your MCP client, choose stdio, set the command to the absolute path of the `blood-impact` binary, and set its working directory to a trusted Blood project. Make sure the client starts the server with `blood` on its `PATH`.

### Codex

Add this to `~/.codex/config.toml`, replacing both paths. Set `PATH` in the child environment only if Codex does not already pass a path that includes Blood.

```toml
[mcp_servers.blood_impact]
command = "/absolute/path/to/blood-impact"
cwd = "/absolute/path/to/trusted-blood-workspace"

# Optional: replace this with the full PATH the server should use.
# [mcp_servers.blood_impact.env]
# PATH = "/absolute/path/to/blood-bin:/usr/local/bin:/usr/bin:/bin"
```

Start Codex and ask: “Use `blood_impact` to run `change_impact` for `blood_impact.session`.” Use that symbol when the configured workspace is this repository; otherwise choose a function from the target workspace. Approve the call if prompted. The compiler may update its local cache, so the tool does not declare itself read-only.

For non-interactive `codex exec`, pre-approve only this tool if you trust the executable and workspace:

```toml
[mcp_servers.blood_impact.tools.change_impact]
approval_mode = "approve"
```

## Query a function

Call `change_impact` with an exact function name. For example, when the working directory is this repository:

```json
{"symbol":"blood_impact.session"}
```

| Field | What it tells you |
| --- | --- |
| `symbol` | The function's resolved name. |
| `signature` | Its declared signature, including `needs` and `fails` when present. |
| `callers` | Caller definitions, source locations, and depth: `1` for direct callers, greater than `1` for transitive callers. |
| `tests` | Tests selected by the compiler, with its selection reason and depth. |

These are candidates to review, not a prediction of what will break or a guarantee of test coverage. See [compatibility and limits](COMPATIBILITY.md) for protocol versions, compiler queries, and capture limits.

## Development

```sh
blood check
blood test
blood lint
blood build -o ./blood-impact
bash tests/mcp-smoke.sh ./blood-impact
```

The smoke test needs Git and `jq`. It clones the pinned Blood v0.0.25 sources into a temporary directory and queries `mcp` and `mcp.stdio` as separate packages alongside `jsonrpc`. It checks that the compiler reports callers and selected tests across the package boundary. GitHub Actions runs these checks on macOS ARM64 and Linux x86-64.

## License

[MIT](LICENSE)
