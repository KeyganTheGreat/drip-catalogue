![TippMind, a hooded figure with a ball in the net glowing in its one red eye, painted on a football pitch at night](docs/images/banner.jpg)

<h1 align="center">TippMind</h1>

<p align="center"><b>The bot that does your Kicktipp tips.</b><br>All season, by your group's own rules. Free, open source, and written in <a href="https://github.com/anomalyco/blood">Blood</a>.</p>

<p align="center"><a href="#get-started">Get started</a> · <a href="docs/README.md">Docs</a> · <a href="docs/strategy/luck.md">Season report</a> · <a href="README.de.md">Deutsch</a></p>

TippMind is a Kicktipp bot: it plays in your [Kicktipp](https://www.kicktipp.com) group for you. It reads the odds and your group's points, works out which tip earns the most points on average, and fills it in before the deadline. Install it once, and it runs in the background all season.

**How good is it?** We replayed more than 50 seasons of real Kicktipp groups, with more than 1,000 players, counted season by season. With the bot's tips, you would have come first in more than 4 of 10, and among the first three in more than 7 of 10. By pure chance, it would have been fewer than 1 in 10 first places. Bonus questions are left out. That is the past, and no promise. [Here is how we counted](docs/strategy/evidence.md#against-real-players).

<p align="center"><a href="docs/strategy/evidence.md#against-real-players"><picture>
  <source media="(max-width: 600px)" srcset="docs/images/readme/seasons.phone.en.webp">
  <img src="docs/images/readme/seasons.en.webp" width="680" alt="The bot would have come first in more than 4 of 10 seasons. One bead for each of more than 50 real seasons, stacked on the place the bot would have taken. The red stack for first place is by far the tallest, second and third place follow. In more than 7 of 10 seasons it would have been among the top three.">
</picture></a></p>

## Get started

You need a Kicktipp account and a computer. An ordinary laptop is enough: whenever it is on, the bot tips this matchday and the next. If you are not in your group yet, the bot can join for you.

### With Docker (recommended)

For a whole season, on a computer that is always on, such as a small server, a NAS or a Raspberry Pi. The bot also comes back by itself after a restart.

Run this line in a terminal, on Windows in PowerShell. All you need is [Docker](https://docs.docker.com/get-started/get-docker/), and it has to be running. Docker Desktop for Windows and Mac is a download of about 600 MB, and the bot adds about 60 MB.

```sh
docker run -it --sig-proxy=false --name tippmind --restart unless-stopped -v tippmind:/data ghcr.io/frschi/tippmind
```

### With your AI agent

Give this to an agent with access to a terminal, such as Claude Code or OpenCode:

```text
Set up TippMind for me.
Follow the instructions in
https://github.com/frschi/TippMind/raw/main/docs/agents/setup.md
```

It asks you everything at once, shows you where your login is, and does the rest. Say yes to tipping, and the bot starts to tip by itself. Then your agent shows you what it does. Your login never goes through the chat.

### Without Docker

To try it out, or for a computer that is on often anyway. Install the program on a Mac or on Linux:

```sh
curl -fsSL https://github.com/frschi/TippMind/raw/main/install.sh | sh
```

Or on Windows, in PowerShell:

```powershell
irm https://github.com/frschi/TippMind/raw/main/install.ps1 | iex
```

Then open a new terminal and start the setup:

```sh
tippmind setup
```

### What happens then

Your agent asks all of this in one message. Without an agent, it goes like this:

1. The bot asks for your group and your [login cookie](docs/settings/login.md#copy-the-cookie).
2. It shows you its first tips, and asks whether it should tip by itself. Press Enter for yes.
3. From then on it tips every match by itself, even after a restart of the computer. If you would rather have [suggestions only](docs/get-started.md#let-it-tip), say so when it asks.

The **[quick start](docs/get-started.md)** explains every step.

## What it does

- **Tips every match.** It fills the empty matches of this matchday and the next, and improves its tips when the odds move.
- **Plays by your group's rules,** whatever they pay. [These it knows](#your-groups-rules).
- **Leaves your own tips alone,** with [two rare exceptions](docs/settings/tipping.md#your-own-tips-stay).
- **Answers bonus questions,** such as who will be champion, where you left them empty.
- **Shows your chances** of first place, and of [winning money](docs/settings/prize-money.md) if your group plays for it.
- **Follows your club,** if you name one. Its matches get [messages of their own](docs/settings/messages.md#your-favourite-club), at kickoff and at the end.
- **Shows how it would have done.** One command [plays the season again](docs/commands.md#see-how-things-stand), or last season, with its tips instead of yours.
- **Handles several groups and accounts,** each with [its own settings](docs/settings/login.md#several-accounts).
- **Runs all season by itself.** In a test in fast motion it ran [410 days without a restart](docs/strategy/evidence.md#a-season-without-anybody), and no match was left without a tip.
- **Stays small.** One program of 15 MB. No browser inside, no password, no API key.

## Your group's rules

You don't have to set anything: the bot reads the points from your group's own rules page, and looks for the best tip under exactly these points. If your group pays 10 instead of 4 points for the exact result, it may tip 1:1 instead of 1:0. It knows:

✅ **Fixed points:** for "Tendenz", "Tordifferenz" and "Ergebnis", such as 2, 3 and 4<br>
✅ **Home and away:** home wins, away wins and draws pay different points<br>
✅ **"Quotenregel":** the fewer players tip an outcome, the more it pays<br>
✅ **"Torabstand":** every goal the tip is off costs points<br>
✅ **More for some matches:** each match by its own rule, such as more points in the final<br>
✅ **After penalties:** cup matches count after 90 minutes or "nach Elfmeterschießen"<br>
✅ **Several competitions:** such as Bundesliga and DFB-Pokal in one group<br>
✅ **"Strategieverbot":** not too many equal tips on one matchday

If your group has a rule that the bot does not know, it says so and places nothing. [More about rules](docs/settings/tipping.md#which-groups-work)

## Messages on your phone

Get the bot's tips, each result and a recap of the matchday by [Discord, Telegram or ntfy](docs/settings/messages.md). The recap shows your place, your chance to finish first, and who was lucky.

<p align="center"><a href="docs/settings/messages.md"><picture>
  <source media="(max-width: 600px) and (prefers-reduced-motion: reduce)" srcset="docs/images/readme/phone.phone.still.en.webp">
  <source media="(max-width: 600px)" srcset="docs/images/readme/phone.phone.en.webp">
  <source media="(prefers-reduced-motion: reduce)" srcset="docs/images/readme/phone.still.en.webp">
  <img src="docs/images/readme/phone.en.webp" width="680" alt="Every matchday, on your phone. The recap: place 6 of 20, a 17 percent chance to finish first, 53 percent to win money. A message arrives: TSV Birkental won 2:0, your tip 2:1 earned 2 points.">
</picture></a></p>

## The season report

Points mix good tips with good fortune. The [report](docs/strategy/luck.md) tells them apart, for every player in your group:

- what everybody's tips were worth, and what luck added or took away
- who would lead without luck
- how many points each player gives away per tip
- who can still finish first, and your own chances

<p align="center"><a href="docs/strategy/luck.md"><picture>
  <source media="(max-width: 600px)" srcset="docs/images/readme/report.phone.en.webp">
  <img src="docs/images/readme/report.en.webp" width="680" alt="Good, or just lucky? Theo leads with 19.71 points of luck. Without luck, it would be you. Cords lead from the place each player earned to the place in the table.">
</picture></a></p>

One command writes it as a single file that you can send around, in English and German: `tippmind report my-group` ([with Docker](docs/commands.md#run-a-command))

## Pure math

No AI guesses your tips. TippMind calculates every one of them, and the same numbers always give the same tip:

- **Power method:** takes the bookmakers' margin out of the odds.
- **Poisson distribution:** turns the odds into goals, and the goals into a chance for every score.
- **Dixon-Coles correction:** corrects the chances of low scores such as 0:0 and 1:1.
- **Expected value:** compares all 121 tips from 0:0 to 10:10 under your group's rules, and takes the best.
- **Gauss-Hermite quadrature:** works out your chance of each place, and what it is worth in prize money.
- **Tested** on 14,599 matches from six European leagues.

The docs explain it in plain words: [how a tip is chosen](docs/strategy/README.md), and [what it is worth](docs/strategy/evidence.md).

**Got your own math?** [Plug it in](docs/plugins.md), in Python, TypeScript, Go, Rust or any other language.

## Connect your AI agent

The bot needs no AI, but yours can talk to it. Ask how you are doing, or say which tip you want. It works with Claude, OpenCode, Antigravity, Hermes and others, [over MCP or the command line](docs/agents/README.md). Over MCP, an agent sees nothing until you allow it.

<p align="center"><a href="docs/agents/README.md"><picture>
  <source media="(max-width: 600px) and (prefers-reduced-motion: reduce)" srcset="docs/images/readme/agent.phone.still.en.webp">
  <source media="(max-width: 600px)" srcset="docs/images/readme/agent.phone.en.webp">
  <source media="(prefers-reduced-motion: reduce)" srcset="docs/images/readme/agent.still.en.webp">
  <img src="docs/images/readme/agent.en.webp" width="680" alt="Ask your AI agent, such as Claude, OpenCode, Antigravity or Hermes. How am I doing? You are 6th of 20, 53 percent to end in the money. Tip Steinfurt 2:1. Done, it is your tip now.">
</picture></a></p>

## Documentation

[All pages](docs/README.md) at a glance. The first ones to read:

- [What is TippMind?](docs/what-is-tippmind.md): all of it in one picture
- [Quick start](docs/get-started.md): from nothing to a bot that tips
- Settings: [login](docs/settings/login.md), [tips](docs/settings/tipping.md), [messages](docs/settings/messages.md) and [their wording](docs/settings/wording.md), [odds](docs/settings/odds.md) and [prize money](docs/settings/prize-money.md)
- [Commands](docs/commands.md): standings, results, tips and the report
- [Troubleshooting](docs/troubleshooting.md): when something does not work
- [Switch and move](docs/switching.md): start in a running season, or move to another computer

## Written in Blood

The whole bot is one [Blood](https://github.com/anomalyco/blood) program that keeps its memory in one SQLite file. If you want to read a larger Blood project, start with the [architecture](docs/architecture.md). `src/model/` is pure calculation, and the tests need no account and no network.

## Good to know

- Tell your group that a bot plays along. It is a game among friends.
- Only for football groups that tip scores, such as 2:1. It also answers bonus questions, but only those it can calculate.
- Nobody can promise you a win. Always tipping 1:0 for the favourite is [practically as good](docs/strategy/evidence.md#is-always-tipping-10-enough) under common rules.
- The database holds your login. Keep it private.
- [Blood](https://github.com/anomalyco/blood), the language, is young and still pre-alpha, so expect breaking changes there.

**Something does not work, or you have a question?** [Open an issue](https://github.com/frschi/TippMind/issues/new/choose), or write to [contact@tippmind.dev](mailto:contact@tippmind.dev), in English or German. Never send your login.

If you like TippMind, leave a star: it helps others find it.

Not affiliated with Kicktipp · [MIT](LICENSE) · [Contributing](CONTRIBUTING.md) · Fonts in pictures and report: SIL Open Font License ([pictures](src/picture/FONT-LICENSE), [report](src/report/FONT-LICENSE))
