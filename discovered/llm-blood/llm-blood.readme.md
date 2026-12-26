# llm.blood

A small Llama inference engine written in [Blood](https://github.com/anomalyco/blood), a pre-alpha systems language with ownership checking, declared effects and property-based testing. About 1,400 lines without its tests, it runs the models of [llama2.c](https://github.com/karpathy/llama2.c) as floats or as INT8, on as many threads as you ask for.

It is the sibling of [llm.rattle](https://github.com/bruce3401/llm.rattle), with the same file formats, command line and comparisons with llama2.c. Where Rattle proves the program memory safe before it runs, Blood checks ownership when it compiles, and bounds and overflow while the program runs.

This is an experiment and not for production. It is not a project of Blood's authors, and Blood itself is early pre-alpha.

```console
$ bin/llm stories15M.bin -z tokenizer.bin -i "Once upon a time" -t 0 -n 60 -j 4 --q8
```

## What Blood checks, and what is tested

- **Checked by the compiler:** ownership, so no use after free or double free in safe code; the services each function uses, such as `needs { std.sys.Fs }`; and the errors it can fail with, such as `fails { FormatError }`. The package uses no `std.Unsafe` and no C. Blood's ownership checker [still has known gaps](https://github.com/anomalyco/blood/blob/main/.github/SECURITY.md#what-blood-does-and-doesnt-protect).
- **Checked while it runs:** every index is in bounds, and every `+`, `-` and `*` on integers doesn't overflow, except in the two functions marked `@overflow(wrap)`: the random number generator, which wants wrapping, and the INT8 dot product, whose comment says why it can't overflow and whose tests check the exact sum at the longest row. A mistake ends the program with a trap, not with corrupted memory. `requires` contracts on the kernels are checked too.
- **Threads:** the threads share the model only to read it, and write to nothing they share but `std.sync.Atomic`s. Each owns its scratch space and its part of the key and value cache. Nothing about the protocol between them is proved; it is tested below.

**The rest is tested.** `blood test` runs 48 tests, 19 of them on input that Blood generates and shrinks when a test fails:

- **Kernels:** the SIMD `dot`, `add_scaled`, RMSNorm, softmax, SiLU and rotation against plain loops; the INT8 dot product against the integer sum; the error of rounding to INT8 within its bound.
- **Forward pass:** a tiny model, built in memory with 4 query heads sharing 2 key and value heads, against llama2.c's forward pass written out plainly in `f64`, within 10⁻⁴, with a tied and with a separate output layer.
- **Threads:** 2 to 5 threads give the same logits as one, bit for bit, as floats and as INT8.
- **Sampler:** llama2.c's random numbers for one seed, the rules of top-p, and picks that stay in the vocabulary even for infinite or NaN scores.
- **Tokenizer:** merges, the fallback to bytes, and decoding what was encoded, for random UTF-8 text.
- **Damaged files:** every truncation of a model and of a tokenizer is refused, and 1,600 models and 200 tokenizers with random damage either load and run or are refused with a message.

As a check on the tests, [`tests/mutants.sh`](tests/mutants.sh) plants ten bugs one at a time, such as a rotation that turns the wrong way, keys and values swapped, or helpers that hand back wrong results, and the tests catch nine. The one they miss drops the check that keeps a helper from working on input that the main thread is still writing: that race needs a helper to stall at just the wrong moment, and nothing in the tests makes it.

## Speed

Tokens per second on Colab's CPU machine: an AMD EPYC 7B12 (Zen 2) with 4 cores and 8 threads, and AVX2. Each number is the best of five runs of 200 tokens with `-t 0`. llama2.c is built by gcc 13.3 with `-Ofast -march=native`, with OpenMP for more than one thread; this engine by Blood 0.0.23 with Clang 19, for `x86-64-v3`.

The machine is shared, and the same run can differ by a third from one session to another, so take the differences between columns loosely.

| Model | Threads | Blood f32 | llama2.c `run` | Blood INT8 | llama2.c `runq` |
|---|---:|---:|---:|---:|---:|
| stories15M | 1 | 276 | 280 | 833 | 308 |
| | 2 | 450 | 462 | 1658 | 579 |
| | 4 | 861 | 905 | 2093 | 985 |
| | 8 | 1090 | 1228 | 1766 | 921 |
| stories110M | 1 | 40 | 38 | 109 | 55 |
| | 2 | 67 | 67 | 174 | 103 |
| | 4 | 108 | 102 | 254 | 178 |
| | 8 | 118 | 113 | 268 | 175 |

- With floats, it is within about 10% of llama2.c at every number of threads.
- Past 4 threads, two threads share each core. That still helps the floats, and slows INT8 on stories15M.
- The INT8 formats differ, so those columns aren't the same work. This engine has one scale for each row of weights and one for the whole input vector, and `runq` has one for every 32 (stories15M) or 64 (stories110M) numbers, which should lose less precision. How much quality `--q8` costs hasn't been measured.

Why there is a pool of its own: Blood's `std.tasks.par_for_chunks_mut` took 5 to 12 µs to start and end each call here, and stories15M runs 25 matrix multiplications in the 3.6 ms that a token takes on one thread. The helpers in [`src/pool.blood`](src/pool.blood) spin for the whole run instead, take blocks of rows through atomic flags, and help each other at the end. Each keeps the cache of its own attention heads, so attention runs in parallel too.

## Building

You need Blood 0.0.23, which [`package.blood`](package.blood) pins, and what Blood needs: x86-64 Linux with Clang 16 or later and a Haswell or Zen processor, or arm64 Linux, or an Apple silicon Mac. Only x86-64 Linux has been tried.

```sh
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh && sh install.sh
git clone https://github.com/bruce3401/llm.blood
cd llm.blood
blood build -o bin/llm
```

`BLOOD_CC` picks the C compiler that links, such as `BLOOD_CC=clang-19`.

## Running

```sh
wget https://huggingface.co/karpathy/tinyllamas/resolve/main/stories15M.bin
wget https://github.com/karpathy/llama2.c/raw/master/tokenizer.bin
bin/llm stories15M.bin -i "Once upon a time" -j 4
```

| Option | Meaning |
|---|---|
| `-z FILE` | The tokenizer, `tokenizer.bin` by default |
| `-i TEXT` | The prompt |
| `-n N` | How many tokens to run, including the prompt |
| `-t T`, `-p P`, `-s SEED` | The temperature (0 always takes the likeliest token), top-p and the random seed |
| `-j N` | The number of threads, at most `BLOOD_THREADS` (by default, the number of processors) |
| `--q8` | Round the weights to INT8 while loading |
| `--tokens` | Print token numbers and not text |

It reads llama2.c's float checkpoints (its version 0) into memory. There is no GGUF, `mmap`, batching or GPU, and only stories15M and stories110M have been tried.

## Tests

```sh
blood test
tests/compare.sh bin/llm stories15M.bin tokenizer.bin tests/expected/stories15M -j 4
```

`blood test` runs the tests above. `tests/compare.sh` compares tokens with those that llama2.c gave:

- **Greedy, floats:** the same tokens for all 9 prompts of up to 200 tokens, on stories15M and stories110M, with 1, 4 and 8 threads.
- **Sampled:** with `STRICT=1`, 32 of the 36 cases agree on stories15M, with 1 and with 8 threads alike, and the other 4 part after 43 to 191 tokens. A build whose `dot` and `add_scaled` are plain loops without FMA, adding in llama2.c's order, agrees no better (32 of 36, and 30 of 36 on stories110M), so the rest of the difference lies elsewhere, perhaps in `exp`, `pow`, `sin` and `cos`, which Blood computes with its own code and llama2.c with glibc's.

`tests/build-reference.sh` and `tests/record.sh` record llama2.c's tokens, `tests/bench.sh` measures the speeds above, `tests/quantize-for-runq.py` converts a model for `runq`, and `tests/mutants.sh` plants the bugs.

## Layout

| Path | Contents |
|---|---|
| [`src/`](src) | The engine, and its tests in `*_tests.blood` |
| [`tests/`](tests) | Comparisons with llama2.c, the benchmark and the planted bugs |

Apache-2.0. [NOTICE](NOTICE) lists what this builds on.
