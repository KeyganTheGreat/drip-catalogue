![Vein, a small, fast coding agent for the terminal, written in Blood. Open source.](assets/banner.png)

# Vein

A coding agent for the terminal that is open before you have let go of the key. One 8 MB program, no runtime.

[![Watch the 60-second film](assets/film.png)](https://github.com/GatienBoquet/vein/blob/downloads/vein-presentation.mp4)

## Install

Linux on x86-64 with glibc 2.34 or newer (Ubuntu 22.04, Debian 12, Fedora 35), and Windows through WSL2:

```sh
curl -fsSL https://raw.githubusercontent.com/GatienBoquet/vein/main/install.sh | sh
```

It puts `vein` in `~/.local/bin` after checking the download against its checksum, and changes nothing else. Or take the archive from the [downloads](https://github.com/GatienBoquet/vein/tree/downloads) branch. There is no build for macOS or ARM yet.

## Start

With a ChatGPT plan, through OpenAI's own [sign-in for open-source tools](https://developers.openai.com/siwc/token-sharing-open-source):

```sh
vein --login
vein --chatgpt
```

With an API key, or any server that speaks OpenAI's API, a local one included:

```sh
export OPENAI_API_KEY=...            # and OPENAI_BASE_URL for another server
vein
```

One answer, for scripts: `vein -p --model MODEL "fix the failing test"`.

![Vein finding and fixing a bug: it runs the tests, reads the file, edits it and runs the tests again](assets/screen.png)

## What it does

- **Four tools:** read, edit, write and bash. Every change is shown as a diff.
- **Codemode:** for a step that takes many calls, the model writes one script that makes them, side by side where that helps, and gets back only what the script prints. The scripts run on a JavaScript engine written in Blood, in a package the compiler lets touch nothing but Vein's own tools.
- **Subagents:** independent parts of a job run side by side, each in a conversation of its own, and only their reports come back.
- **Extensions:** a `.js` file in `~/.vein/extensions` adds tools, `/` commands and hooks that can stop or change a call. No Node, no build step, and no way out but Vein's tools, which ask as usual.
- **Asks before commands,** or lets a second model read them first (`/permissions review`) and asks you only when that one has a doubt.
- **Web search** with sources, on a ChatGPT plan.
- **Sessions** you can resume, name and export; long ones are summarized before they reach the model's limit.
- **MCP servers, skills, prompt templates, pictures,** `AGENTS.md`.
- **Finds its cache again:** all but the new part of a conversation comes from OpenAI's prompt cache, where it costs a tenth or less. `/session` shows how much.
- **No telemetry.** It talks to the model's server, OpenAI's sign-in and the MCP servers you set up, and to nobody else.

The [manual](docs/MANUAL.md) has the keys, commands, settings and files.

## Numbers

What the agent itself costs, with a scripted model that answers at once. Milliseconds, launch included:

| | Vein | fx | Crush | Claude Code | Codex | pi | OpenCode |
|---|---|---|---|---|---|---|---|
| `--help` | 1.0 | **0.3** | 37 | 33 | 6 | 233 | 450 |
| Ready to type | **3.5** | 4.5 | 110 | 145 | 20 | 264 | 3265 |
| Edit a file | **3.6** | 11 | 82 | 146 | 149 | 347 | 2523 |
| Search 300 files | **6.6** | 8.5 | 80 | 168 | 177 | 352 | 2589 |
| Search, read, edit, write, run | **23** | 50 | 114 | 242 | 254 | 393 | 2893 |
| 100 tool calls | **92** | 592 | 425 | 1363 | 2061 | 1005 | 5843 |
| Memory for the five steps, MB | **11** | 14 | 86 | 143 | 162 | 124 | 556 |

Median of 7 runs on Linux with 2 cores, on 26 December 2026: Vein 0.2.0, fx 0.0.21, Crush 1.2.1, Claude Code 2.1.358, Codex 0.180.0, pi 1.12.0, OpenCode 1.19.6. The others do more than Vein, and a small machine is harder on some than on others. [How it was measured](bench/README.md).

### Codemode

What it changes with a real model: GPT-6 Luna at low thinking on a ChatGPT plan, three runs each, every result checked. The same Vein with codemode and without it:

| Average of 3 runs | With | Without |
|---|---|---|
| Run 12 slow checks and list those that fail | **13 s** | 51 s |
| Change 12 pages with the edit tool | **23 s** | 38 s |
| Rename a function in 30 files | **10 s** | 13 s |

Where one shell command does the job, as in adding up numbers from many files, it gained nothing.

And what the program itself takes, beside [pi-blood](https://github.com/arhen/pi-blood) 0.1.5-alpha, another port of pi to Blood, and pi 1.12.0, with a scripted model. These are pi-blood's own jobs, moved to Linux; milliseconds, median of 11 runs:

| | Vein 0.3.0 | pi-blood | pi |
|---|---|---|---|
| Ready to type | **3.1** | 13 | 321 |
| Codemode, 300 tool calls | **5.9** | 75 | 716 |
| Codemode, sort 20,000 lines | **51** | 77 | 510 |
| Codemode, CPU loop | **328** | 539 | 2312 |
| Open 2,000 messages | **7.5** | 82 | 447 |
| 10 reads and 10 edits | **18** | 47 | 449 |
| 11 requests over HTTPS | **19** | 42 | 400 |
| Memory of 10 open sessions, MB | **18** | 54 | 684 |

pi-blood is made for macOS and has things Vein does not, such as extensions, subagents and more providers. We built it for Linux ourselves. [All jobs](bench/README.md).

### A whole job

**With a real model, the model is most of the wait.** So here is a real job: a Next.js app in six steps with GPT-6 Luna at medium thinking on a ChatGPT plan, judged by 43 checks that the agents never see.

| Average of 3 runs | Vein | pi 1.12.0 |
|---|---|---|
| Checks passed | 43, 43, 43 | 42, 43, 43 |
| Time | 7.9 min | 9.9 min |
| Input tokens | 2.0 M | 2.0 M |
| of them from the cache | 97.4% | 97.1% |
| The agent's processor time | 1.0 s | 21.6 s |

Three runs are a small sample, and runs of one agent differ by more than the two averages do. Read it as "on a par with pi, and lighter".

## Before you rely on it

- **It is young.** Vein is written in [Blood](https://github.com/anomalyco/blood), which is pre-alpha, and Blood's TLS has not been audited.
- **It is not a sandbox.** A command you allow has all your rights. `-p` runs everything without asking unless you add `--permission review`.
- **Tested for real** on Ubuntu 24.04 under WSL2 with a ChatGPT plan. OpenAI with an API key was tested against a stand-in only.
- TLS 1.3 only, and no proxies: `HTTPS_PROXY` is ignored.
- MCP servers get no OAuth; put a token in `headers`.
- Closing the terminal window while a command runs can leave that command running. Stop it first with Esc.
- Two copies of Vein carrying on the same session at once mix it up.
- No themes, and no sign-in for providers other than OpenAI.

## Build it

With [Blood](https://github.com/anomalyco/blood) 0.0.22:

```sh
blood test
BLOOD_CPU=generic BLOOD_NO_RELR=1 blood build vein.main -o ./vein   # tools/release.sh makes the faster one that is published
python3 e2e/run.py --vein ./vein      # in tmux, against a scripted model; needs node and git
```

## Credits

Vein follows the design of the core of [pi](https://github.com/earendil-works/pi) by Mario Zechner. The JavaScript engine under codemode is that of [Blood Browser](https://github.com/context-dot-dev/blood-browser), without the browser. The code, prompts and file formats are its own. It is an independent project, not affiliated with pi, Blood, OpenAI or any agent named here.

[MIT](LICENSE). [Notices](THIRD-PARTY.md) for what is built in.
