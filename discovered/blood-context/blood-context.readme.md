# blood-context

A code-to-LLM-context packer, written in [Blood](https://github.com/anomalyco/blood). It walks a
source tree under its `.gitignore` rules and leaves out binary files, likely secrets and large
files. Files are read in parallel and written into one XML, Markdown or JSON file with a directory
tree and a token estimate. The XML layout follows the one [Repomix](https://github.com/yamadashy/repomix)
made popular.

```console
$ blood-context ~/src/project -o context.xml
Repository packed

Files scanned     8   (left after .gitignore)
Files included    6
Ignored           1 files, 2 folders (.gitignore)
Skipped           binary 1, sensitive 1
Estimated tokens  46   (4 ASCII bytes or 1 other character each; not a tokenizer)
Output            context.xml
$ blood-context --list
sensitive	.env
included	.env.example
binary	docs/logo.png
included	src/main.rs
...
```

Status: **MVP, pre-alpha** (like Blood itself). Built and tested with Blood 0.0.22 on macOS arm64.

## Build

```sh
blood test                                   # unit tests (Blood)
blood build bctx.main -o blood-context       # release binary
python3 tests/test_cli.py ./blood-context    # black-box tests (needs git)
```

`BLOOD_THREADS=N` sets the number of reader threads (default: all cores).

## Usage

```text
blood-context [DIR] [-o OUT] [--format xml|md|json] [--stdout] [--max-tokens N]
              [--max-file-size BYTES] [--include GLOB]... [--exclude GLOB]... [--no-gitignore] [--list]
```

| Option | Effect |
|---|---|
| `DIR` | the tree to pack (default `.`) |
| `-o OUT` | output file (default `context.xml`, `.md` or `.json` by format); the format follows the extension unless `--format` is given |
| `--stdout` | write to standard output instead |
| `--max-tokens N` | keep files in path order while the estimated total stays within `N`; the rest are marked `over-budget` |
| `--max-file-size B` | leave out files larger than `B` bytes (default 1 MiB) |
| `--include G`, `--exclude G` | keep only files matching an include glob, then drop those matching an exclude glob. A glob with a `/` matches the whole relative path (`src/**`), one without matches the file name (`*.rs`). Same glob syntax as `.gitignore`. |
| `--no-gitignore` | don't apply `.gitignore` rules |
| `--list` | print `status<TAB>path` for every file instead of packing |

Exit status: `0` ok, `2` bad arguments or an unreadable directory or output.

What is left out, and how each is reported in `--list`:

* **ignored** (not listed): files and folders matched by a `.gitignore` in the tree, at any depth,
  or by `.git/info/exclude` at the root. The rules follow git's: `#` comments, trailing spaces
  unless escaped, `!` negation, a trailing `/` for folders only, and a leading or inner `/` to
  anchor the pattern to its `.gitignore`'s folder. `*`, `?`, `[...]` with ranges and
  `[:class:]`, `\` escapes and `**` follow git's wildmatch, ported from git's source. Deeper files
  override shallower ones, and an ignored folder is never entered. `.git` folders are skipped.
* `binary`: a NUL byte in the first 8,000 bytes (git's test), or content that isn't valid UTF-8.
* `sensitive`: by name (`.env` and `.env.*` except `.example`/`.sample`/`.template`, SSH private
  keys like `id_rsa`, `.npmrc`, `.pypirc`, `.netrc`, `.htpasswd`, `.git-credentials`,
  `credentials.json`, `secrets.{json,yml,yaml}`, and `*.pem`, `*.key`, `*.p12`, `*.pfx`,
  `*.keystore`, `*.jks`, `*.kdbx`) or by content (a PEM `PRIVATE KEY` block, an AWS access key id
  `AKIA…`, a GitHub token `ghp_`/`gho_`/`ghs_`/`ghu_…`). This catches common mistakes; it is **not
  a secret scanner** and doesn't replace one.
* `too-large`, `symlink` (symbolic links are not followed), `special`, `filtered`
  (`--include`/`--exclude`), `over-budget`, `unreadable`, and `output-file` (the output file
  itself, when it lies inside the tree).

Output:

* **XML** (default): a short header, `<file_summary>`, `<directory_structure>` and one
  `<file path="...">` element per file. The content is copied raw, not XML-escaped, as in
  Repomix's XML output, so it reads like the source; the path attribute is escaped.
* **Markdown**: a tree, then one `### path` section per file in a code fence that is longer than
  any backtick run inside the file.
* **JSON**: `{"directory", "files_included", "estimated_tokens", "tree", "files": [{"path",
  "tokens", "content"}]}`.
* Files are in byte order of their paths. The token estimate is one token per 4 ASCII bytes
  (rounded up) plus one per non-ASCII character. It is a budgeting aid, **not a tokenizer**, and
  real counts vary by model.

`examples/run-examples.sh` builds a small demo project in a temporary folder and packs it in each
format. Its output is in `examples/output.txt`.

## Tests

* `src/ctx_tests.blood` (5 tests): wildmatch cases taken from git's `t3070-wildmatch.sh`,
  `.gitignore` parsing and matching (negation, folder-only, anchoring, escapes, trailing spaces,
  rule precedence), sensitive names and contents, the token estimate, argument parsing, and a
  walk and read of a real temporary tree.
* `tests/test_cli.py` (418 checks) is independent of the Blood code, and **git is the oracle**.
  It builds 400 random trees, each with random `.gitignore` files at several depths and sometimes
  `.git/info/exclude`. The patterns cover wildcards, `**`, classes, negation, folder-only and
  anchored rules, escapes, trailing spaces and Unicode names. In every tree the files
  blood-context keeps must equal `git ls-files --others --exclude-standard` exactly, with global
  git config turned off. 204 of the 400 trees ignore something. Other checks cover each
  left-out category, `--include`/`--exclude`, the three formats (every file byte for byte, the
  tree, Markdown fences), the token estimate and total, the greedy budget, the output file being
  skipped, `--no-gitignore`, and exit codes.
* To confirm the test can fail, two mutations were tried. Breaking negation (`!`) made 6 of the
  400 trees fail. Ignoring the folder-only `/` made 68 fail.
* The benchmark adds a third check on real trees: the Python competitor (git for the ignore rules,
  its own code for everything else) must give a **byte-identical** XML file.

## Benchmark

`benchmarks/prepare-corpora` copies two public source trees that were already on the machine into
a data folder and runs `git init` in each, so git applies the same `.gitignore` rules for the
Python competitor:

* the Python 3.12 standard library from Homebrew, without `site-packages` (2,749 files, 61 MB);
* the crates.io sources Cargo had downloaded (968 crates, 49,759 files, 1.2 GB, 350 `.gitignore`
  files). blood-context includes 46,295 of these files, giving a 710 MB XML file and about 177M
  estimated tokens. That is far more than any model context; it is a stress test.

`benchmarks/run` times each tool 10 times on the first tree and 5 on the second, interleaved,
after a warm-up. Contenders:

* **blood-context**, on all cores and on 1 thread.
* **python + git ls-files**: `competitors/py_context.py`, a single-process script that asks git
  for the file list and then applies the same rules.
* `git ls-files` on its own as a floor for listing. It writes no output and isn't a competitor.

**Repomix isn't installed** (it needs Node packages that aren't on the machine, and nothing new
was installed), so the tool this one follows wasn't measured. Neither was any other packer.

Results from 2026-12-25 on an Apple M5 (10 cores, 32 GB), macOS 27, warm page cache. **The
machine was shared with other jobs (load average ≈ 9–10 during the run)**, so absolute times are
noisy. Full tables are in [`benchmarks/results/latest.md`](benchmarks/results/latest.md).

| tree | blood-context, all cores | blood-context, 1 thread | python + git ls-files | git ls-files alone |
|---|---:|---:|---:|---:|
| Python stdlib, 61 MB | **53 ms**, 49 MB RSS | 89 ms, 48 MB | 245 ms, 56 MB | 16 ms |
| crates.io sources, 1.2 GB | **1.47 s**, 774 MB | 1.86 s, 772 MB | 5.08 s, 793 MB | 351 ms |

What this shows and doesn't show:

* blood-context was 4.6× faster than the Python script on the standard library and 3.5× faster on
  the crates tree. On one thread it was 2.7× faster on both trees.
* More threads helped little on the big tree (1.86 → 1.47 s, with 3.3× the CPU time). The walk
  and the 710 MB write are sequential, and much of the time is system time spent reading and
  writing.
* Memory: blood-context holds the contents of every included file until it writes, like the
  Python script, so peak memory grows with the output (774 MB for a 710 MB output). The output
  is written in 1 MiB pieces, not built in memory. An earlier version built it in memory too and
  peaked at 1.9 GB; that was fixed before this run.
* Repomix does more than this tool (secretlint scanning, a real tokenizer, comment removal,
  remote repos), so a comparison with it would not be like for like even if it were installed.

## Limits

* Not read: the git index (a tracked file that matches `.gitignore` is left out, while git would
  keep it), `.gitignore` files above `DIR`, and the global `core.excludesFile`. Matching is case
  sensitive, which is git's `core.ignorecase=false`; git on macOS defaults to `true`. A nested
  repository is walked into (only its `.git` is skipped), while git treats it as one entry.
* No real tokenizer, so counts are estimates. No incremental or watch mode, no comment stripping,
  no remote repositories.
* Blood's directory listing is UTF-8 only. macOS (APFS) doesn't allow other file names, and
  Linux file systems with such names weren't tested.

## License

MIT. See [LICENSE](LICENSE).
