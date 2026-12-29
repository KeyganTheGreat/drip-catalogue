<p align="center"><a href="https://hemorook.com"><img src="assets/banner.svg" alt="Hemorook, a chess engine written in Blood" width="100%"></a></p>

<p align="center">
  <a href="https://hemorook.com"><b>Play it in your browser</b></a> ·
  <a href="https://hemorook.com/log">Decision log</a> ·
  <a href="https://blood-lang.org/">The Blood language</a>
</p>

[![ci](https://github.com/Facug03/hemorook/actions/workflows/ci.yml/badge.svg)](https://github.com/Facug03/hemorook/actions/workflows/ci.yml)

**Hemorook** is a chess engine written from scratch in [Blood](https://blood-lang.org/), with a neural network trained
by its own trainer, also in Blood. It speaks UCI, so it runs in any chess program, and it plays on Lichess as
[Hemorook](https://lichess.org/@/Hemorook).

> [!NOTE]
> Its Lichess rating is still settling. Its strength is measured against Stockfish 19, with the opponent, the time control and
> the margin of error on [hemorook.com](https://hemorook.com/). Those levels are Stockfish's own scale.

## Draw first blood

You need Blood 0.0.25 on Apple silicon or x86-64 Linux with AVX2 and BMI2. The script downloads that exact version and
checks its hash. Building also needs Clang 16 or newer: `xcode-select --install` on a Mac, `sudo apt install clang lld`
on Ubuntu 24.04 or newer.

```sh
git clone https://github.com/Facug03/hemorook && cd hemorook
scripts/get_blood.sh ~/blood-0.0.25 && export PATH=~/blood-0.0.25:$PATH
blood build --opt 3 --lto thin -o build/hemorook
build/hemorook bench             # the first number must match scripts/bench.expected
```

Then add `build/hemorook` as a UCI engine in Cute Chess, En Croissant, Banksia or any other chess program.

| Option | Default | |
|---|--:|---|
| `Hash` | 16 | Memory for the transposition table, in MB |
| `Threads` | 1 | Search threads |
| `Move Overhead` | 20 | Milliseconds kept in reserve on every move |
| `Ponder` | false | Think on the opponent's time |

`DevOff` switches search techniques off one by one. It exists for testing.

## Anatomy

| | Part | What it does |
|---|---|---|
| **Bones** | `bitboard` `position` `movegen` | Magic bitboards and legal move generation, checked against known move counts |
| **Heart** | `search` `see` | Principal variation search with iterative deepening, pruning, reductions and extensions |
| **Blood** | `nnue` `net_data` | A (768 → 512) × 2 → 1 network with 8 output buckets, mirrored by the king, updated move by move |
| **Memory** | `tt` | A transposition table shared by every thread (Lazy SMP) |
| **Voice** | `uci` | The UCI protocol and the clock |
| **Marrow** | `train` `prep` | Turns Lichess evaluations into training data, and data into a network |

## What earns its blood

Each technique was switched off and the engine played against itself, at 3 seconds plus 0.03 per move. The test stops
when the evidence is clear, or after 800 games. These matches came before the search was tuned.

| Technique | Elo gained | Games | Verdict |
|---|--:|--:|---|
| Late move reductions | +195 ± 39 | 210 | Kept |
| Singular extensions | +94 ± 28 | 322 | Kept |
| Reverse futility pruning | +81 ± 26 | 358 | Kept |
| Late move pruning | +56 ± 20 | 438 | Kept |
| Null move pruning | +55 ± 21 | 472 | Kept |
| Exchange pruning | +44 ± 19 | 622 | Kept |
| Correction history | +32 ± 16 | 800 | Not settled |
| Continuation history | +28 ± 16 | 800 | Not settled |
| Capture history | +5 ± 15 | 800 | No clear gain |
| Internal iterative reductions | +3 ± 15 | 800 | No clear gain |
| Futility pruning | +2 ± 16 | 800 | No clear gain |
| History pruning | +2 ± 15 | 800 | No clear gain |
| Probcut | +1 ± 16 | 800 | No clear gain |
| Razoring | -3 ± 15 | 800 | No clear gain |

These are gains against itself, not a rating, and they do not add up: the techniques overlap. Every match is recorded
in [`provenance/experiments.jsonl`](provenance/experiments.jsonl). The [decision log](https://hemorook.com/log) tells
the rest, including what failed.

## Who drew it up

An AI model wrote the code, directed by a person. Every commit names the model and the tool that ran it, and
`scripts/provenance.py report` adds up tokens, tool calls and hours. [The site](https://hemorook.com) shows the same
figures.

## Work on it

[`AGENTS.md`](AGENTS.md) has the working loop, for people and models alike. In short:

```sh
blood test --release            # move counts, position keys, exchanges, network, search
scripts/lint.sh                 # every static check
scripts/get_tools.sh            # match runner and opening book (Apple silicon only)
scripts/sprt.sh NEW OLD         # does the change gain strength?
```

### Train the network

The full data set is 20 downloads that become 8 GB of positions. One is enough to try it. On Ubuntu, install
`python3-venv` first.

```sh
blood build hemorook.prep.main --opt 3 --lto thin -o build/prep
blood build hemorook.train.main --opt 3 --lto thin -o build/train
python3 -m venv train/.venv && train/.venv/bin/pip install numpy pyarrow
train/.venv/bin/python train/fetch.py 0 19                  # first and last download
cat train/data/evals_*.bin > train/data/all.bin
build/train train/data/all.bin nets/new.net 512 200000 0.001 1 8   # units, steps, rate, king zones, threads
python3 scripts/embed.py nets/new.net                       # then build the engine again
```

- [`CONTRIBUTING.md`](CONTRIBUTING.md) explains how to change the engine and prove that the change helps.
- [`deploy/`](deploy/README.md) runs the bot on Lichess from any Ubuntu server.
- [`web/`](web/README.md) is the site: the same engine, compiled to WebAssembly.

## Credits

- [Blood](https://blood-lang.org/), the language. Hemorook is an independent project, not affiliated with its makers.
- [Lichess](https://database.lichess.org/#evals), for the open database of evaluated positions. Those evaluations were
  made by [Stockfish](https://stockfishchess.org/), and the network learned from them.
- [fastchess](https://github.com/Disservin/fastchess) and the Stockfish opening books, for the test matches.
- The [Chess Programming Wiki](https://www.chessprogramming.org/), where most of these ideas are written down.

[MIT](LICENSE)
