![Vein, with a smiling red drop as the dot of the i. A small, fast coding agent, written in Blood. Open source.](assets/banner.png)

# Vein

A fast coding agent for your terminal. You say what you want; it reads your code, changes it and runs the tests.

It opens in a few milliseconds, is one 8 MB program, and works with your ChatGPT plan.

![Vein finding and fixing a bug: it runs the tests, reads the file, edits it and runs the tests again](assets/screen.png)

[Watch the 60-second film](https://github.com/GatienBoquet/vein/blob/downloads/vein-presentation.mp4)

## Get started

**1. Install.** On Linux, or in [WSL](https://learn.microsoft.com/windows/wsl/install) on Windows:

```sh
curl -fsSL https://raw.githubusercontent.com/GatienBoquet/vein/main/install.sh | sh
```

or, if you have Node:

```sh
npm install -g vein-agent
```

**2. Sign in** with your ChatGPT plan:

```sh
vein --login
```

**3. Open it** in your project:

```sh
cd my-project
vein --chatgpt
```

Then just ask: `fix the failing test`, `add a dark mode`, `explain how login works`.

<details>
<summary>I have an API key, or a local model</summary>

```sh
export OPENAI_API_KEY=your-key
vein
```

For Ollama, OpenRouter or any other server that speaks OpenAI's API, add its address:

```sh
export OPENAI_BASE_URL=http://localhost:11434/v1
```

</details>

<details>
<summary>Will it run on my computer?</summary>

| | |
|---|---|
| Linux, x86-64 | Yes, from Ubuntu 22.04, Debian 12 or Fedora 35 on (glibc 2.34) |
| Windows | Yes, in WSL2 |
| macOS, ARM | Not yet |

The installer checks the download, puts `vein` in `~/.local/bin` and changes nothing else. To update, run it again. To remove Vein, delete `~/.local/bin/vein` and `~/.vein`. With npm, that is `npm install -g vein-agent@latest` and `npm uninstall -g vein-agent`, then `~/.vein`.

</details>

## Good to know on day one

| | |
|---|---|
| `Enter` | send, also while it works |
| `Esc` | stop it |
| `@` | mention a file |
| `Alt-V` | paste a picture |
| `!npm test` | run a command yourself and show the result |
| `/model` | change the model |
| `/resume` | go back to an earlier conversation |
| `/permissions` | choose who approves commands |
| `/help` | everything else |

It asks before it runs a command: `y` for yes, `a` to stop asking, `n` for no.

For scripts, once you have chosen a model: `vein -p --chatgpt "fix the failing test"`. This runs everything without asking.

## What it can do

- **Work on its own:** read, edit and write files, run commands, and search the web on a ChatGPT plan.
- **Do many things at once:** it can write a script that makes hundreds of calls, or send subagents to work side by side.
- **Stay careful:** you approve commands, or a second model checks them and asks you only when in doubt.
- **Remember:** every conversation is saved, and long ones are summarized instead of cut off.
- **Fit your setup:** MCP servers, skills, prompt templates, `AGENTS.md`, and extensions in plain JavaScript.
- **Keep to itself:** no telemetry.

The [manual](docs/MANUAL.md) explains all of it.

## How fast is it?

Beside [pi](https://github.com/earendil-works/pi), whose design Vein follows:

| | Vein | pi |
|---|---|---|
| Ready to type | **4.6 ms** | 439 ms |
| Edit a file | **4.4 ms** | 466 ms |
| 100 tool calls | **152 ms** | 1347 ms |
| Open a chat of 2,000 messages | **8.9 ms** | 596 ms |
| A script with 300 tool calls | **9.4 ms** | 1012 ms |
| Memory of 10 open sessions | **17 MB** | 688 MB |

This is the agent alone, with a stand-in for the model, on a small Linux machine (Vein 0.4.3 and pi 1.12.0, December 2026). In real work most of the wait is the model, so expect a lighter agent, not one that is a hundred times quicker. [All measurements, also of Codex, Claude Code and OpenCode](bench/README.md).

## Before you rely on it

- **It is young.** It is written in [Blood](https://github.com/anomalyco/blood), a language that is itself pre-alpha and whose TLS has not been audited.
- **It is not a sandbox.** A command you allow can do anything you can.
- **It was tried for real** on Ubuntu under WSL2 with a ChatGPT plan. OpenAI with an API key was tried only against a stand-in.
- **Not there yet:** proxies, OAuth for MCP servers, themes, sign-in for other providers. The [manual](docs/MANUAL.md#known-limits) has the rest.

Something does not work? [Open an issue](https://github.com/GatienBoquet/vein/issues).

## Build it yourself

With [Blood](https://github.com/anomalyco/blood) 0.0.28:

```sh
blood pkg fetch
blood test
BLOOD_CPU=generic BLOOD_NO_RELR=1 blood build vein.main -o ./vein
python3 e2e/run.py --vein ./vein      # needs node, git and tmux
```

`tools/release.sh` makes the faster one that is published.

## Credits

Vein follows the design of [pi](https://github.com/earendil-works/pi) by Mario Zechner, and some of its tests come from pi's by way of [pi-blood](https://github.com/arhen/pi-blood). Its scripts run on the JavaScript engine of [Blood Browser](https://github.com/context-dot-dev/blood-browser). It is an independent project, not affiliated with any of them, with OpenAI or with the agents named here.

[MIT](LICENSE). [Notices](THIRD-PARTY.md) for what is built in.
