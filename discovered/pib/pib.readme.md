<div align="center">

<img src="docs/assets/banner.svg" alt="pib, the coding agent for delusional engineers" width="100%">

One line. As many agents as you want. One small program for the terminal,<br>
[pi](https://github.com/earendil-works/pi) rewritten in [Blood](https://github.com/anomalyco/blood).

[Install](#install) · [What to say](#what-to-say) · [Keep what is good](#watch-them-and-keep-what-is-good) · [Documentation](https://gilbertsahumada.github.io/pib/) · [Contributing](CONTRIBUTING.md)

<img src="docs/assets/swarm.gif" alt="Someone types &quot;Make this shop feel instant, swarm it 12&quot; and presses Enter: twelve agents start at once, each on its own line, and end with their changes, their tests and one question" width="100%">

<sub>The real interface, driven by a scripted model.</sub>

</div>

## Install

On **macOS** 15 or newer, or on **Linux** with glibc 2.34 or newer (Ubuntu 22.04, Debian 12, Fedora...; on Windows, inside WSL):

```sh
curl -fsSL https://raw.githubusercontent.com/gilbertsahumada/pib/main/install.sh | sh
cd ~/my-project
pib --max-cost 5
```

It is one program in `~/.local/bin`, without `sudo`. The same first line updates it ([more](docs/usage.md#installing)).

The first time, type `/login` to save a key, or to sign in with your ChatGPT plan or OpenRouter ([how](docs/providers.md#connecting-an-account)). Those two sign-ins are new and not yet tried with a real account. If a key like `ANTHROPIC_API_KEY` is already set, pib uses it. It also works with [a model on your own computer](docs/providers.md#your-own-servers-and-models).

> [!WARNING]
> **pib is an alpha: things will change and break, and we improve it in the open.** It has passed short trials with real Claude models; long sessions, large projects and most other providers are little tested. Blood itself is in pre-alpha. pib runs the commands the model asks for with your permissions, without a sandbox.

## What to say

Write what you want, and add the words:

| You say | pib does |
|---|---|
| `make this shop feel instant, swarm it 12` | Twelve agents at once, each with its part. `zerg it` starts as many as your limit allows |
| `megacook the search page` | Three agents solve the same thing, and the best one stays |
| `grind it: make startup 2x faster, stop at $5` | Tries one change after another, measures each, keeps only what wins |
| `delusional: this app should feel instant everywhere` | 30 wild ideas, the best 6 built, another agent to break each one, and what is left with measured numbers |

<table>
<tr>
<td width="50%"><img src="docs/assets/zerg.gif" alt="zerg it: a red plague covers the window and leaves thirty-two agents at work" width="100%"></td>
<td width="50%"><img src="docs/assets/megacook.gif" alt="megacook: flames go out and leave three agents that do the same task" width="100%"></td>
</tr>
<tr><td align="center"><code>zerg it</code></td><td align="center"><code>megacook</code></td></tr>
</table>

Before you press Enter, pib says how many agents start and about what they cost. The effects last two seconds, delay nothing, and can be turned off in `/settings`. More in [Threads](docs/threads.md#starting-a-swarm).

## Watch them, and keep what is good

![The board of threads: a tree with the model, activity, context, time and cost of each session, and the chosen one in detail below](docs/assets/board.svg)

| | |
|---|---|
| Tab | The [board](docs/usage.md#the-board-of-threads), with every agent: what it does, what it changed, if its tests pass and who has a question for you |
| `/go <name>` | Step into one and talk to it. `/main` comes back |
| `/diff <name>` | See what it did |
| `/apply <name>` | Put that in your folder, without a commit. `/discard <name>` throws it away |
| Ctrl+N | Your projects, the chat and its threads side by side: keep asking while they work |
| `/leader ~/api` | Another main session next to yours, in that folder. Up to [nine](docs/usage.md#several-leaders) |

The magic words are optional: ask for threads, and the model decides how to split the work. To show it a file, type [`@`](docs/usage.md#files-with-) or [drop it](docs/usage.md#dropping-files) on the terminal.

## Why pib

- **Light.** 64 agents at once take 160 MB, against 7.5 GB for pi, and one starts about 15 times faster ([measurements, and what they don't say](docs/performance.md)).
- **It cleans up after itself.** Delete a session and the folders of its threads go too. Work that is nowhere else is saved in a local branch first, and `/clean` shows what is left ([how](docs/threads.md#what-is-left-on-the-disk)).
- **Your choice of model.** Claude, GPT, Gemini, and over a thousand more from [40 providers](docs/providers.md). A strong one to talk to and a cheap one for the work, if you want.
- **Careful with your money and your computer.** `--max-cost 5` pauses everything once about 5 dollars are spent, and pib [asks](docs/usage.md#project-trust) before it follows the instructions of a folder that is new to you.
- **Yours to change.** Ask for a plugin, "make me a plugin that stops forced pushes", and allow it after seeing what it can reach ([how](docs/plugins.md)). pib also carries its own source, and [builds a changed copy of itself](docs/usage.md#its-own-documentation-and-source).

It comes from [pi](https://github.com/earendil-works/pi): it keeps pi's session files, settings, skills and prompt templates, and can run your installed pi in every thread. If you want a mature agent, with a GitHub Copilot login or extensions that change the screen, use pi. See [what pib does not have](docs/pi-compatibility.md#not-ported-yet).

## Documentation

[The site](https://gilbertsahumada.github.io/pib/) has all of it, and so does `pib docs`.

- [What's new](docs/changelog.md) in each version
- [Using pib](docs/usage.md): commands, keys, settings, scripts
- [Threads](docs/threads.md): how agents share the work and report back
- [MCP servers](docs/mcp.md)
- [Plugins](docs/plugins.md), and [driving pib from another program](docs/rpc.md)
- [Is pib better than pi?](docs/performance.md) What is measured, and what is not
- [Architecture](docs/architecture.md): how it is built

## Contributing

Help is welcome: using pib on Linux, testing other providers, or porting a missing piece of pi. You don't need to know Blood or have an API key to start. [CONTRIBUTING.md](CONTRIBUTING.md) explains how to build it, the code and where to begin.

Found a bug? [Open an issue](https://github.com/gilbertsahumada/pib/issues/new/choose) with the command you ran and what happened. Security problems go [another way](SECURITY.md).

## License

[MIT](LICENSE). pib derives from pi, also under the MIT license: see [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md). pib is an independent project, not affiliated with pi or Blood.
