# bsearch

Fast file search for Apple Silicon Macs, written in [Blood](https://github.com/anomalyco/blood). Find files by fuzzy name, search their contents, or jump to a definition. The CLI, JSON API and MCP tools share a local index.

## Quick start

Install the Xcode Command Line Tools and [Blood 0.0.22](https://github.com/anomalyco/blood/releases/tag/v0.0.22). Then build and search this repository.

```sh
git clone https://github.com/lassejlv/bsearch.git
cd bsearch
blood pkg fetch
make
./bsearch 'in:src query'
./bsearch 'in:src sym:parse_query' --json
```

The first query starts a background daemon. Use `in:.` to stay in the current project. An unscoped name search can index the entire accessible disk.

To install the command in `~/.local/bin`, run `./bsearch install`. Add that directory to your PATH if needed.

## Examples

```sh
bsearch 'in:. mian.blood'                       # Find main.blood despite a typo
bsearch 'in:. src/**/*.blood !test/ query'     # Include a glob and exclude a folder
bsearch 'in:. ext:blood "grep:pub fn"'         # Find literal text
bsearch 'in:. regex:fn\s+\w+_dir'              # Match a regular expression
bsearch 'in:. git:modified' --json              # List changed files as JSON
bsearch 'in:~/Downloads type:image size:>5mb'  # Combine filters
```

See the [usage guide](docs/usage.md) for all filters, login startup, project isolation, the JSON API and [MCP setup](docs/usage.md#json-and-mcp).

## Benchmark

On 10,000 Rust source files, bsearch used **31% less time per search at the median** across 3,920 timed requests to each daemon.

| Metric | bsearch | Rust FSearch |
| --- | ---: | ---: |
| Median search | 31.8 µs | 45.9 µs |
| p95 search | 193.8 µs | 354.0 µs |
| First name result on a fresh index | 35.9 ms | 30.0 ms |
| Resident memory after queries | 122.1 MiB | 145.0 MiB |

Rust returned the first result sooner and had lower p95 latency for exact names and typos. The [full benchmark](benchmarks/README.md) includes the workload, results by query type, [saved measurements](benchmarks/results) and commands to reproduce the comparison.

## Development

Run `make check` for type checking, lint and unit tests. Run `make test` to build the seven examples and exercise the CLI, daemon, live updates and MCP with Python 3.

bsearch ports [Noah Dunnagan’s FSearch 0.2.2](https://github.com/noahdunnagan/fsearch/tree/4bc11cef48db33c45cff6578037cadb3a22bdd91). The [port map](PORT.md) covers the implementation and compatibility differences. [MIT license](LICENSE).
