# BloodyDuck

An analytical SQL database in the style of DuckDB, written in
[Blood](https://github.com/anomalyco/blood). One 2.2 MB program, one file per database.

[Try it in your browser](https://kartikbazzad.github.io/bloodyduck/).

This is version 0.1 and Blood is pre-alpha. Use it to explore data, and keep the originals.

## Build and run

You need Blood 0.0.25.

```bash
blood build bloodyduck.main -o bin/bloodyduck
```

```bash
bin/bloodyduck birds.bdb -c "create table t as from 'sightings.csv'"
```

```bash
bin/bloodyduck birds.bdb
```

The last one opens a shell; `.help` lists its commands. The arrow keys move through the statement
and the ones before it, which are kept in `~/.bloodyduck_history`, readable only by you. Tab
completes keywords and names, Ctrl-C drops what you typed, and Ctrl-D leaves. Without a file name,
the database lives in memory. `-csv` and `-json` change the output, `-timer` times each query, and
`-readonly` lets several processes read one file.

Parquet files can be queried where they are, and written:

```bash
bin/bloodyduck -c "select species, count(*) from 'sightings.parquet' group by species"
```

```bash
bin/bloodyduck birds.bdb -c "copy t to 'sightings.parquet'"
```

Sorts, joins, groups and windows may be larger than memory. What does not fit goes to a temporary
file. A query aims to stay below 60% of the machine's memory, or below what you say:

```sql
set memory_limit = '2GB'; set temp_directory = '/Volumes/fast';
```

## Speed

TPC-H at scale 1 on an Apple M4, best of 10 warm runs, against DuckDB 2.0.0: BloodyDuck takes
1.02 times as long on average (geometric mean), and 291 ms against 259 ms for all 22 queries
together. It is clearly faster on 8 queries and furthest behind on Q18, at 1.6 times. Money columns are
DECIMAL(15,2) in both, and all 22 answers are the same to the last digit.
The file takes 197 MB, against 292 MB for DuckDB's.

`bench/windows.py` times 12 window queries over the same data. Seven of them, among them moving
averages, moving maximums and 30-day totals, finish well ahead of DuckDB.

Straight from Parquet files, the same 22 queries take 1.20 times as long as in DuckDB. Loading the
205 MB `lineitem.parquet` into a new database takes 0.49 s against 0.66 s, and rewriting it as
Parquet 0.62 s against 0.48 s.

## Website

`site/` is a static page that runs the engine in the browser. A push to `main` that
changes it publishes it to GitHub Pages. To run it locally it needs an HTTP server:

```bash
python3 -m http.server 4173 -d site
```

`tools/build-web.sh` rebuilds `site/bloodyduck.wasm` after a change to the engine. It needs
`wasm-ld` from Homebrew's `lld@22`.

## Tests

```bash
blood test
```

```bash
python3 tests/compare.py sql
```

```bash
python3 tests/fuzz.py 1500 1
```

```bash
python3 tests/transactions.py 100 1
```

```bash
python3 tests/limits.py
```

```bash
python3 tests/durability.py
```

```bash
python3 tests/parquet.py
```

```bash
python3 tests/shell.py
```

`tests/compare.py`, `tests/fuzz.py`, `tests/transactions.py`, `tests/limits.py` and
`tests/parquet.py` compare against the `duckdb` command, so it must be installed. `tests/shell.py` types into the shell through a pseudo-terminal.
`bench/tpch_data.sh` makes the TPC-H data (about 2 GB) for `tests/compare.py tpch`,
`bench/run.py` and `bench/parquet.py`.

[docs/DESIGN.md](docs/DESIGN.md) explains how it works, and lists what is missing.

## Licence

[MIT](LICENSE)
