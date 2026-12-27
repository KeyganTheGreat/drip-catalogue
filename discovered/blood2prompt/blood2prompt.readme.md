<a id="readme-top"></a>

<div align="center">
  <a href="#about-the-project">
    <img src="assets/blood2prompt-icon.svg" alt="Blood2Prompt logo" width="96" height="96">
  </a>

  <h3 align="center">Blood2Prompt</h3>

  <p align="center">
    Turn a whole codebase into one ready-to-paste AI prompt. A native Blood rewrite of Code2Prompt that runs 8x to 25x faster in our warm-cache benchmarks.
    <br />
    <a href="#getting-started"><strong>Get started »</strong></a>
    <br />
    <br />
    <a href="#features">Features</a>
    ·
    <a href="#benchmarks">Benchmarks</a>
    ·
    <a href="https://github.com/CodeRitzy/Blood2Prompt/releases">Releases</a>
    ·
    <a href="#usage">Usage</a>
    ·
    <a href="#roadmap">Roadmap</a>
    ·
    <a href="#acknowledgments">Credits</a>
  </p>
</div>

<details>
  <summary>Table of Contents</summary>
  <ol>
    <li><a href="#about-the-project">About The Project</a></li>
    <li><a href="#features">Features</a></li>
    <li><a href="#benchmarks">Benchmarks</a></li>
    <li><a href="#why-it-is-faster">Why It Is Faster</a></li>
    <li><a href="#built-with">Built With</a></li>
    <li><a href="#getting-started">Getting Started</a></li>
    <li><a href="#usage">Usage</a></li>
    <li><a href="#differences-from-code2prompt">Differences from Code2Prompt</a></li>
    <li><a href="#roadmap">Roadmap</a></li>
    <li><a href="#contributing">Contributing</a></li>
    <li><a href="#license">License</a></li>
    <li><a href="#contact">Contact</a></li>
    <li><a href="#acknowledgments">Acknowledgments</a></li>
  </ol>
</details>

## About The Project

When you ask an AI model about your code, it can only see what you give it. Copying files into a chat one at a time is slow, and it is easy to miss one.

[Code2Prompt](https://github.com/mufeedvh/code2prompt), by Mufeed VH and its contributors, solves this. Point it at a project folder and it builds a single document containing:

- a tree of the folders and files,
- the text of every file, each in its own code block,
- a token count, so you know whether it fits in your model's context window.

It skips what `.gitignore` skips, lets you include or exclude files by pattern, can add your git diff, and can shape the output with templates.

**Blood2Prompt is that same tool, rewritten in [Blood](https://github.com/anomalyco/blood).** The options, config file, templates and terminal interface follow Code2Prompt. In the benchmark cases below, the generated prompt is byte for byte the same. What changes is how long you wait and how much memory it takes.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Features

- **Terminal interface (TUI):** pick files, change settings, view token statistics, edit templates and save the prompt.
- **Smart filtering:** include and exclude files with glob patterns, following `.gitignore` rules.
- **Templates:** Handlebars templates, including Code2Prompt's built-in ones.
- **Output formats:** Markdown, XML or JSON, with optional line numbers and full directory tree.
- **Token counts:** several tokenizers, plus a token map showing which files are largest.
- **Git integration:** add diffs, logs and branch comparisons to the prompt.
- **Legacy text encodings:** non-UTF-8 files are read too.
- **Clear file tree:** folder and file icons with branch lines in the terminal interface.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Benchmarks

Compared with Code2Prompt built from commit `8c6a687`. Warm figures are the median of 15 runs with files already cached; cold figures are the median of 7. Measured on the build before the 12.26.26 title, file-tree and version changes.

### At a glance

| Measure | Code2Prompt | Blood2Prompt | Result |
| --- | --- | --- | --- |
| Warm run, largest project (80.7 MB prompt) | 2.31 s | 92 ms | **25.0x faster** |
| Cold run, same project | 2.39 s | 200 ms | **11.9x faster** |
| Warm run, Code2Prompt's own repo | 311 ms | 17.6 ms | **17.7x faster** |
| Start-up, one tiny file | 48.6 ms | 3.8 ms | **12.9x faster** |
| Peak memory, largest project | 436 MB | 90 MB | **4.8x less** |
| Throughput, largest project | 35 MB/s | 875 MB/s | **25x more** |
| Program size | 21.5 MB | 5.6 MB | **3.8x smaller** |

### All cases

| Project | Code2Prompt | Blood2Prompt | Faster | Peak memory |
| --- | --- | --- | --- | --- |
| 1 tiny file | 48.6 ms | 3.8 ms | **12.9x** | 32 MB → 7 MB |
| Code2Prompt's own repo (402 files, 3.9 MB prompt) | 311 ms | 17.6 ms | **17.7x** | 64 MB → 15 MB |
| Same, only `*.rs` files | 62 ms | 7.1 ms | **8.8x** | 37 MB → 9 MB |
| Same, JSON with line numbers | 320 ms | 17.5 ms | **18.3x** | 76 MB → 17 MB |
| 20,000 small files (33.8 MB prompt) | 935 ms | 110 ms | **8.5x** | 237 MB → 77 MB |
| Blood's packages (2,677 files, 80.7 MB prompt) | 2.31 s | 92 ms | **25.0x** | 436 MB → 90 MB |
| Same, `o200k` tokenizer | 1.66 s | 108 ms | **15.4x** | 463 MB → 93 MB |

In plain terms:

- **Time:** 8.5x to 25x faster warm, and 2.3x to 12x faster with the files dropped from the Linux page cache (cold).
- **Memory:** about 3x to 5x less.
- **On the largest project:** a 2.3 second wait becomes less than a tenth of a second.

Where it is not faster: reading files in legacy (non-UTF-8) text encodings. One warm test of an earlier build was 15% slower (322 ms against 279 ms), while using less memory.

Measured on one machine (Intel Core i5-12600KF, WSL2 Ubuntu) in normal desktop use. Your numbers will differ. Raw data is in [`bench/results`](bench/results) and the method in [`bench/README.md`](bench/README.md).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Why It Is Faster

Blood compiles to native code, as Rust does, so a change of language alone does not explain the gap. The gain comes from how this version was written in Blood:

- **Starts sooner.** The token tables are built into the program as binary data and ready in about 2 ms, instead of being decoded on every run.
- **Counts tokens with less work.** Hand-written splitters replace a regular expression engine, and words already counted are remembered during the run.
- **Uses all your cores.** Large files are cut at safe points and counted in parallel.
- **Holds less in memory.** The output is streamed from the files' own text instead of being assembled in full first.
- **Waits less on memory requests.** It reserves memory in larger steps, so parallel workers block each other less.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

### Built With

- [Blood](https://github.com/anomalyco/blood) 0.0.23
- Clang / LLVM
- Python, for the tests and benchmarks

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Getting Started

### Quick Install

Linux x86-64, including Windows through WSL2:

```sh
curl -fL -o blood2prompt https://github.com/CodeRitzy/Blood2Prompt/releases/download/v12.26.26/blood2prompt-x86_64-unknown-linux-gnu
chmod +x blood2prompt
mkdir -p ~/.local/bin && mv blood2prompt ~/.local/bin/
```

Make sure `~/.local/bin` is on your `PATH`.

### Quick Start

```sh
blood2prompt .                                        # print the prompt
blood2prompt path/to/project --output-file prompt.md  # save it to a file
blood2prompt path/to/project --tui                    # choose files interactively
```

In the terminal interface: arrows move, Space ticks a file, Enter builds the prompt, then S saves it.

### Binary releases

Download the latest binary from [Releases](https://github.com/CodeRitzy/Blood2Prompt/releases). Each release lists a SHA-256 checksum. Only Linux x86-64 is published: there are no native Windows or macOS builds yet. It needs glibc 2.36 or newer (Ubuntu 24.04, Debian 12 or later) and an Intel Haswell or AMD Zen CPU or newer.

### Source build

Requires:

- [Git](https://git-scm.com/downloads)
- [Blood](https://github.com/anomalyco/blood#get-started) 0.0.23
- Clang 16 or newer
- Linux x86-64 with glibc 2.36 or newer (the source build was tested on Debian 12), on an Intel Haswell or AMD Zen CPU or newer

1. Install Blood.

   ```sh
   curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh && sh install.sh
   export PATH="$HOME/.blood/bin:$PATH"
   ```

2. Clone and build.

   ```sh
   git clone https://github.com/CodeRitzy/Blood2Prompt.git
   cd Blood2Prompt
   export BLOOD_TOOLCHAIN=0.0.23
   blood toolchain install 0.0.23
   blood pkg fetch
   blood build -o build/blood2prompt
   ```

3. Run it.

   ```sh
   build/blood2prompt path/to/your/project
   ```

A copy of the program named `code2prompt` also answers `--version` and `--help` as Code2Prompt does, so scripts can use it as a drop-in.

### Run Tests

The tests compare Blood2Prompt with the original program, so they need a Code2Prompt build and the helper in `tests/oracle`.

```sh
tests/run_all.sh REFERENCE ORACLE
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

```sh
blood2prompt .                                  # print the prompt for this folder
blood2prompt . -i '*.rs,*.md' -O prompt.md      # only some files, saved to a file
blood2prompt . -l -F json --encoding o200k      # line numbers, JSON, another tokenizer
blood2prompt . --diff                           # include your git changes
blood2prompt --tui .                            # choose files in the terminal interface
blood2prompt --help
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Differences from Code2Prompt

It is very close, but **not an exact copy**:

- Templates that use partial or decorator blocks are refused.
- The terminal interface is titled Blood2Prompt and draws branch lines in the file tree.
- Some error and warning messages are worded differently, and there is no progress spinner.
- Copying to the clipboard uses `wl-copy`, `xclip`, `xsel` or `pbcopy`. A failed copy is reported as failed. Real clipboards have not been tested.
- In the terminal interface, your terminal is restored if the program is terminated, quitting during generation is immediate, tied file types keep a fixed order, and it does not copy an upstream crash on wide characters in narrow windows.
- The optional entity map and compression features are not implemented.

The full list is in [docs/PARITY.md](docs/PARITY.md). Blood is pre-alpha, and so is this.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Roadmap

- [x] Folder walking, ignore rules and include/exclude patterns
- [x] Markdown, XML and JSON output with token counts
- [x] Git diff and log
- [x] Legacy text encodings
- [x] Terminal interface
- [ ] Partial and decorator blocks in templates
- [ ] Optional entity map and compression
- [ ] Testing on macOS and Windows

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Contributing

Contributions and bug reports are welcome. Please open an issue with the command you ran, what you expected and what happened before submitting a large change.

1. Fork the project.
2. Create a feature branch: `git checkout -b feature/your-feature`.
3. Run the test suite.
4. Commit your changes and open a pull request.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

This repository is distributed under the MIT License. See [LICENSE](LICENSE). Third-party material is listed in [THIRD_PARTY.md](THIRD_PARTY.md).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Contact

For questions, feedback, or bug reports, open a GitHub issue in this repository.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Acknowledgments

- **[Code2Prompt](https://github.com/mufeedvh/code2prompt)** by [Mufeed VH](https://github.com/mufeedvh) and contributors. The idea, behaviour, command-line design, default templates and terminal interface are theirs. Blood2Prompt is an independent rewrite and is not affiliated with or endorsed by them.
- [Blood](https://github.com/anomalyco/blood), the language it is written in.

<p align="right">(<a href="#readme-top">back to top</a>)</p>
