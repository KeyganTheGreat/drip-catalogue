# BloodyDuck

An analytical SQL database in the style of DuckDB, written in
[Blood](https://github.com/anomalyco/blood). It is one 4.9 MB program with nothing to install beside
it, and a database is one file.

[Try it in your browser](https://kartikbazzad.github.io/bloodyduck/) ·
[Guide](docs/GUIDE.md) · [SQL reference](docs/SQL.md) · [Python](docs/PYTHON.md) · [C](docs/C.md) · [Extensions](docs/EXTENSIONS.md) · [How it works](docs/DESIGN.md)

```sql
select year, species, count(*) as sightings, median(birds) as typical
from 'sightings/*/*.parquet'
where year >= 2023
group by all
order by sightings desc;
```

**This is version 0.7, and Blood is pre-alpha.** Use it to explore data, and keep the originals.
Later versions will read the database files of this one.

## What it does

- **Reads files where they are.** Parquet, CSV and JSON, one file or thousands, with `year=2024` folders as
  columns. It writes such folders too.
- **Speaks a lot of SQL.** Every kind of join, window functions with all frames, subqueries
  anywhere, recursion, `PIVOT`, `ASOF` joins, regular expressions, lists, structs, maps, JSON, time zones, views, exact DECIMAL with 38 digits, and some 350 functions. See the [SQL reference](docs/SQL.md).
- **Works past the end of memory.** Files of any size go in and out, and sorts, joins, groups and
  windows move to a temporary file when they have to.
- **Shares a file.** Several programs can work on one database at the same time. Reading never waits, and writers take turns.
- **Serves other programs.** `bloodyduck serve` speaks the protocol of PostgreSQL, so `psql` and the drivers of most languages
  can use a database [over the network](docs/SERVER.md).
- **Keeps data safe.** Transactions, checksums on every block, and saves that survive a crash or a
  power cut.
- **Runs inside your program,** from [Python](docs/PYTHON.md), with pandas, Arrow and polars tables as results and in queries, and from [C](docs/C.md).
- **Can be extended.** Functions written in SQL are kept in the database, and [extensions](docs/EXTENSIONS.md) in Python, C or any other language add functions and file formats.
- **Has a real shell**, with line editing, history and Tab completion.
- **Runs in a web page**, as 4.2 MB of WebAssembly.

## Start

On macOS 15 or newer with Apple silicon, or on any Linux:

```bash
curl -fsSL https://kartikbazzad.github.io/bloodyduck/install.sh | sh
```

[The script](site/install.sh) puts one program in `~/.local/bin`. You can also
[download it](https://github.com/KartikBazzad/bloodyduck/releases) yourself, or
[build it](#work-on-it).

Open a shell on a new database file:

```bash
bloodyduck birds.bdb
```

Or run SQL and leave:

```bash
bloodyduck -c "select species, count(*) from 'sightings.parquet' group by species"
```

The [guide](docs/GUIDE.md) goes on from here, with made-up data you can create yourself.

In Python it looks like this. The package comes with each [release](https://github.com/KartikBazzad/bloodyduck/releases):

```python
import bloodyduck

con = bloodyduck.connect("birds.bdb")
df = con.execute("select species, count(*) as n from 'sightings.parquet' where year = ? group by all", [2024]).df()
```

## Speed

TPC-H at scale 1 on an Apple M4, against DuckDB 2.0.0. All 22 answers are the same to the last digit.

| | BloodyDuck | DuckDB |
|---|---|---|
| 22 queries on a database file | 210 ms | 239 ms |
| The same from Parquet files | 582 ms | 497 ms |
| Size of the database file | 197 MB | 292 MB |
| Import `lineitem.parquet`, 205 MB | 0.38 s | 0.59 s |
| Import `orders.csv`, 174 MB | 0.19 s | 0.56 s |
| Write `lineitem.parquet` again | 0.51 s | 0.40 s |
| Import 3 million JSON objects, 473 MB | 0.22 s | 0.64 s |
| Totals over 2,406 small Parquet files | 79 ms | 90 ms |
| One month out of those 2,406 files | 29 ms | 46 ms |

On average, by geometric mean, a query takes 0.76 times as long as in DuckDB. It is clearly faster on
18 of the 22 and furthest behind on Q21, at 1.2 times. Best of 3 to 15 warm runs. `bench/run.py`,
`bench/parquet.py`, `bench/import.py`, `bench/json_import.py` and `bench/windows.py` repeat most of these, once
`bench/tpch_data.sh` has made the data (about 2 GB).

## Not there yet

Schemas, `ATTACH`, and a few functions. [The whole list](docs/SQL.md#not-supported) has the details, and the [roadmap](docs/ROADMAP.md) what comes next.
BloodyDuck refuses what it cannot do, and never rounds behind your back.

## Work on it

With Blood 0.0.25:

```bash
blood build bloodyduck.main -o bin/bloodyduck
```

`tools/build-linux.sh` makes the programs for Linux, on Linux or a Mac. It also needs clang 16 and zig 0.17.

`tools/build-lib.sh` makes the library for C, `bin/libbloodyduck.dylib` or `.so`, with clang on a Mac and zig on Linux. The Python package in
`python/` finds it there:

```bash
tools/build-lib.sh
PYTHONPATH=python python3 -c "import bloodyduck; print(bloodyduck.connect().execute('select 42').fetchall())"
```

`python3 tools/build-wheel.py bin/libbloodyduck.dylib macos-arm64` packs both into a file for `pip install`, in `out/`. For
Linux, name the `.so` and `linux-x64` or `linux-arm64`.

| Command | Checks |
|---|---|
| `python3 tests/all.py` | All of these |
| `blood test` | Units, storage formats and simulated power cuts |
| `python3 tests/compare.py sql` | 3,124 edge cases of SQL against DuckDB |
| `python3 tests/compare.py stored` | Those that change nothing, on tables in a database file |
| `python3 tests/compare.py tpch` | The 22 TPC-H answers |
| `python3 tests/fuzz.py 1500 1` | Random queries; add `windows`, `sorts`, `wider`, `lists`, `structs` or `json` for more of those |
| `python3 tests/files.py` | Many files as one table |
| `python3 tests/partition.py` | Writing folders with `PARTITION_BY` |
| `python3 tests/parquet.py` | Parquet in every encoding, and damaged files |
| `python3 tests/parquet_nested.py` | Lists and structs in Parquet files |
| `python3 tests/json_files.py` | JSON files in every layout, and damaged ones |
| `python3 tests/transactions.py 100 1` | Random statements in and out of transactions |
| `python3 tests/regex.py` | Random regular expressions against DuckDB |
| `python3 tests/limits.py` | Queries with very little memory |
| `python3 tests/durability.py` | Killing the program while it writes |
| `python3 tests/shell.py` | Typing into the shell |
| `python3 tests/library.py` | The C library and the Python package, also with pandas and pyarrow if they are there |
| `python3 tests/extensions.py` | Extensions, also those that fail, hang or send nonsense |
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
