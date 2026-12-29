# Blood FTS

Blood FTS is a local full-text search engine written in Blood. Build a single searchable file from a directory, text file or TSV. Search returns ranked matches, byte offsets and optional excerpts. A JSON Lines batch can insert, replace and delete documents by key.

This is pre-release software. The best fit is a collection that gets searched repeatedly and edited in batches. It has its own query syntax and file format. There is no SQL interface. See the [measured tradeoffs against SQLite FTS5](BENCHMARKS.md).

**The file format can change at any time before release.** There is no migration path. Keep your sources and rebuild the index when a file is refused.

## Try it

Run these commands from the directory containing this README. The included executables target Linux x86-64. The search program works independently of SQLite.

```sh
work=$(mktemp -d)
idx="$work/notes.bfts"
./bfts index examples/notes.tsv "$idx" --tsv
./bfts search "$idx" 'connection -draft'
./bfts search "$idx" '"release build"' --json
./bfts shell "$idx" --raw < examples/queries.txt
./bfts update "$idx" examples/edits.jsonl
./bfts info "$idx" --json
./bfts check "$idx"
./bfts compact "$idx"
```

The first query finds three notes. The update replaces `ops/connection`, adds `ops/latency` and deletes `draft/migration`. Seven live notes remain. Reapplying this particular example fails because the deleted key is gone.

## Index and query

`bfts index SOURCE INDEX.bfts` treats an explicit text file as one document. For a directory, relative paths become keys. Directory mode reads UTF-8 text, Markdown, reStructuredText, Org, AsciiDoc, logs and Blood files. See [the extension and directory filters](src/cli/ingest.blood). With `--tsv`, the first tab separates the key from the rest of each line. Keys must be unique and nonempty.

English mode uses Snowball Porter2 for unquoted words. Use `--plain` at build time for case folding without stemming. A saved index remembers its mode. Try `./bfts analyze 'Connections to databases' --json` or `./bfts stem running skies`.

| Query | Effect |
|---|---|
| `database connection` | Require both words. Explicit `AND` works too. |
| `database -draft` | Exclude documents matching `draft`. `NOT draft` also works. |
| `"release build"` | Require adjacent, case-folded words with their original spellings. |
| `connect*` | Match original word forms starting with the prefix. |
| `timeout OR network outage` | Match `timeout` or both `network` and `outage`. |
| `--any 'why did the deployment fail'` | Search free text and score each distinct term once. |

Operators are uppercase. Whitespace joins conditions within an OR branch. Every branch needs a positive condition. Parentheses are unsupported. The query limit is 64 KiB and structured queries allow up to 128 terms.

- `search` opens a read-only file mapping for one query. `shell` checks the whole file once, keeps it mapped, then accepts one query per line.
- The default limit is 10. Use `--limit 0` for counts. `--json` includes stable keys, one-based line and character column, a zero-based UTF-8 byte offset and a snippet. `--raw` returns total count and ranked document ordinals, byte offsets and scores.
- Higher scores rank first. Ties follow live insertion order. **Use keys for updates.** Numeric document IDs are local to the snapshot and can change after edits.

## Update and recover

Each line in [the example batch](examples/edits.jsonl) has one of these shapes.

```jsonl
{"op":"put","key":"release/42","text":"Search indexes are ready."}
{"op":"delete","key":"release/41"}
```

A put replaces the entire document and moves it to the end of the live order. The whole batch is validated before publication. Duplicate batch keys and missing deletes are errors. Batch related edits together to share one durable commit.

An open reader keeps its snapshot. Reopen it to see changes. File updates use an exclusive writer lock. An atomic replacement during lock acquisition can require retrying the batch. Keep initial builds and `index --replace` separate from running writers. The replacement flag requires an existing valid index when overwriting.

Every command ignores an incomplete last batch and uses the last committed state. `check` reports the ignored bytes. The next successful writer discards them. In the API, `Index.decode` stays strict and rejects them. For damage to committed data, restore a known good file or rebuild from the original documents. Never truncate a live mapping manually.

**The index includes recoverable source text.** Old versions may remain in the file after replacement or deletion. `compact` writes only live content to a new file and atomically replaces the old one. It can take seconds on a large collection and needs room for both files during the operation. Older open readers and backups can still hold the old content.

## Build and verify

The measured build used Blood 0.0.25. Only the optional comparison program links SQLite with FTS5. Its build needs the SQLite linker name, usually supplied by the development package.

```sh
blood check --all-errors
blood lint
blood test --engine native --release
blood build --release -o bfts
(cd bench && blood build --release -o compare)
./bfts verify
./bench/compare synth 50000 5
```

Use [the reproduction guide](docs/reproduce.md) to generate measurements for any changed build.

## Project guide

| Location | Responsibility |
|---|---|
| [src/analysis](src/analysis) | UTF-8 token boundaries, folding and English stemming |
| [src/index](src/index) | Bulk builder, dictionaries and packed postings |
| [src/storage](src/storage) | Binary layout, source recovery, validation and mapped readers |
| [src/search](src/search) | Query parsing, intersections, phrases, BM25 and snippets |
| [src/updates](src/updates) | Edit batches, deletion tracking, publication and compaction |
| [src/cli](src/cli) | Input formats, commands and output formatting |
| [tests](tests) | Functional, corruption, recovery and randomized tests |
| [bench/src](bench/src) | Standalone Blood comparator and SQLite binding |
| [bench/independent](bench/independent) | Supplied external verification scripts, driver and paired queries |

See [architecture and API notes](docs/architecture.md), [benchmark results](BENCHMARKS.md) and [rerun instructions](docs/reproduce.md). Blood FTS is available under the [MIT license](LICENSE). English stemming and the reference fixtures carry the [Snowball license](LICENSE-SNOWBALL) and [fixture notice](fixtures/english/COPYING).
