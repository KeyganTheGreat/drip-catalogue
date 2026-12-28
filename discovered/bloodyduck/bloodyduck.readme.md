# BloodyDuck

An analytical SQL database in the style of DuckDB, written in
[Blood](https://github.com/anomalyco/blood). It is one 2.4 MB program with nothing to install beside
it, and a database is one file.

[Try it in your browser](https://kartikbazzad.github.io/bloodyduck/) ·
[Guide](docs/GUIDE.md) · [SQL reference](docs/SQL.md) · [How it works](docs/DESIGN.md)

```sql
select year, species, count(*) as sightings, median(birds) as typical
from 'sightings/*/*.parquet'
where year >= 2023
group by all
order by sightings desc;
```

**This is version 0.1, and Blood is pre-alpha.** Use it to explore data, and keep the originals.

## What it does

- **Reads files where they are.** Parquet and CSV, one file or thousands, with `year=2024` folders as
  columns.
- **Speaks a lot of SQL.** Every kind of join, window functions with all frames, CTEs, subqueries,
  exact DECIMAL, and over 130 functions. See the [SQL reference](docs/SQL.md).
- **Works past the end of memory.** Sorts, joins, groups and windows move to a temporary file when
  they have to.
- **Keeps data safe.** Transactions, checksums on every block, and saves that survive a crash or a
  power cut.
- **Has a real shell**, with line editing, history and Tab completion.
- **Runs in a web page**, as 1.9 MB of WebAssembly.

## Start

You need Blood 0.0.25.

```bash
blood build bloodyduck.main -o bin/bloodyduck
```

Open a shell on a new database file:

```bash
bin/bloodyduck birds.bdb
```

Or run SQL and leave:

```bash
bin/bloodyduck -c "select species, count(*) from 'sightings.parquet' group by species"
```

The [guide](docs/GUIDE.md) goes on from here, with made-up data you can create yourself.

## Speed

TPC-H at scale 1 on an Apple M4, against DuckDB 2.0.0. All 22 answers are the same to the last digit.

| | BloodyDuck | DuckDB |
|---|---|---|
| 22 queries on a database file | 291 ms | 259 ms |
| The same from Parquet files | 603 ms | 499 ms |
| Size of the database file | 197 MB | 292 MB |
| Import `lineitem.parquet`, 205 MB | 0.50 s | 0.60 s |
| Import `orders.csv`, 174 MB | 0.35 s | 0.57 s |
| Write `lineitem.parquet` again | 0.70 s | 0.44 s |
| Totals over 2,406 small Parquet files | 79 ms | 90 ms |
| One month out of those 2,406 files | 29 ms | 46 ms |

On average, by geometric mean, a query takes 1.02 times as long as in DuckDB. It is clearly faster on
8 of the 22 and furthest behind on Q18, at 1.6 times. Best of 3 to 10 warm runs. `bench/run.py`,
`bench/parquet.py`, `bench/import.py` and `bench/windows.py` repeat most of these, once
`bench/tpch_data.sh` has made the data (about 2 GB).

## Not there yet

Lists and structs, regular expressions, views, `ALTER TABLE`, recursive CTEs, time zones, and DECIMAL
values of more than about 18 digits. [The whole list](docs/SQL.md#not-supported) has the details.
BloodyDuck refuses what it cannot do, and never rounds behind your back.

## Work on it

| Command | Checks |
|---|---|
| `blood test` | Units, storage formats and simulated power cuts |
| `python3 tests/compare.py sql` | 1,130 edge cases of SQL against DuckDB |
| `python3 tests/compare.py tpch` | The 22 TPC-H answers |
| `python3 tests/fuzz.py 1500 1` | Random queries; add `windows` or `sorts` for more of those |
| `python3 tests/files.py` | Many files as one table |
| `python3 tests/parquet.py` | Parquet in every encoding, and damaged files |
| `python3 tests/transactions.py 100 1` | Random statements in and out of transactions |
| `python3 tests/limits.py` | Queries with very little memory |
| `python3 tests/durability.py` | Killing the program while it writes |
| `python3 tests/shell.py` | Typing into the shell |
| `python3 tests/docs.py` | Every example in these documents |

Most of them compare with the `duckdb` command, so it has to be installed.

`site/` is the web page. A push to `main` that changes it publishes it. To see it locally:

```bash
python3 -m http.server 4173 -d site
```

`tools/build-web.sh` rebuilds `site/bloodyduck.wasm` after a change to the engine. It needs `wasm-ld`
from Homebrew's `lld@22`.

## Licence

[MIT](LICENSE)
