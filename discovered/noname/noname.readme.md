<div align="center">

<img src="web/icon.svg" width="72" height="72" alt="">

# NoName.md

**Your team's pages, email and AI memory. In plain Markdown files.**

A small, dark, quiet place to work, on a server of your own.<br>One program, one folder, no database.

[Quick start](#quick-start) · [What's inside](#whats-inside) · [For your agents](#one-memory-for-all-your-agents) · [Speed](#small-and-quick) · [Docs](#docs)

[![Release](https://img.shields.io/github/v/release/capthvnsen/noname?color=dc1431&labelColor=1e1e1e)](https://github.com/capthvnsen/noname/releases)
[![Tests](https://img.shields.io/github/actions/workflow/status/capthvnsen/noname/build.yml?branch=main&label=tests&labelColor=1e1e1e)](https://github.com/capthvnsen/noname/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-dc1431?labelColor=1e1e1e)](LICENSE)
[![Written in Blood](https://img.shields.io/badge/written_in-Blood-dc1431?labelColor=1e1e1e)](https://github.com/anomalyco/blood)

<a href="https://bluewest.io/dashboard/launch/github/capthvnsen/noname"><img src="docs/images/bluewest.svg" height="40" alt="Host it on BlueWest"></a>

</div>

<img src="docs/images/hero.webp" alt="A launch plan in NoName.md with a list of tasks and a budget, and the inbox on a phone">

<p align="center"><sub>Every picture here shows invented people.</sub></p>

## Why

Your notes are in one app, your email in another, and your AI agents forget everything when you close the window. NoName.md puts the three in one place that you own.

What you write is a file you can open with anything:

```console
$ cat /data/pages/launch-plan.md
---
title: Launch plan
owner: alex
---
Doors open on **12 March**. The lease is signed and Kim has the keys.

## This week

- [x] Sign the lease
- [ ] Order the espresso machine
```

## Quick start

You need Docker.

```sh
docker run -d --name noname -p 127.0.0.1:8080:8080 -v noname-data:/data \
  ghcr.io/capthvnsen/noname
docker logs noname
```

Open the setup link from the log, and choose a name and a password. That's it.

No server? [Host it on BlueWest](https://bluewest.io/dashboard/launch/github/capthvnsen/noname): sign up, press **Launch**, and open your copy. It asks for a setup code, which your project's page on BlueWest shows. For your own domain, https and backups, see [Run it on your own server](docs/self-hosting.md).

## What's inside

### Pages that stay out of your way

- **Write together.** Text is formatted as you type, `/` adds a block and `[[` links a page. Changes by others show up within about a second, and both are kept.
- **Nothing gets lost.** A save is on the disk before it is confirmed. Without a connection, your text waits in the browser. Pages keep 90 days of history, and the trash keeps them for 30.
- **Private or for the team.** Each page is one or the other, together with the pages in it.
- **On your phone.** Add it to the Home Screen and it opens like an app.

### One inbox, people first

<img src="docs/images/mail.webp" alt="The inbox: emails from people in one list, with tabs for codes, receipts, newsletters and the rest">

Connect up to ten Gmail or Google Workspace accounts and read them in one list. 2FA codes, calendar, receipts, notifications, newsletters and cold email each get a tab of their own, by plain rules. When one is wrong, choose where that sender always goes. One click unsubscribes. Nobody else on the team sees your email, and neither do your agents.

Get notifications on your phone and computer, and choose for each device which kinds of email it hears about. On an iPhone, add NoName.md to the Home Screen first. They only arrive while your server runs, so turn off any setting that puts it to sleep.

You register your copy with Google once, which costs nothing and [takes six steps](docs/mail.md).

### One memory for all your agents

<img src="docs/images/memory.webp" alt="A memory page that an agent wrote, with the fact first and what to do because of it">

Claude Code, Codex and others read and write the same pages over [MCP](https://modelcontextprotocol.io), from any device that reaches your server. What one learns, the next one knows.

- **Short on purpose.** One topic for each memory, best at 100 to 400 words. Over 800 is refused, so an agent never has to read a novel.
- **Picks up where the last one stopped.** Each project has a memory called **Now**: the goal, what is done and what is next.
- **Saved as they work.** Agents are told to save decisions, facts and failures right away. With each save they hear what others changed meanwhile.
- **Its own memory too.** What only one agent needs is kept apart, and only that agent loads it. The team can still read it.
- **You stay in charge.** Each agent has its own key, which can be read-only and can be taken away. Private pages stay private unless you allow them. What an agent changed is in the history, and you can undo it.

Open **Agents**, give the agent a name, and paste the command it shows into a terminal:

```sh
claude mcp add --scope user --transport http noname \
  https://pages.example.com/mcp --header "Authorization: Bearer <key>"
```

For Codex, Hermes and others the screen shows what to add. Agents get [their instructions](web/agents.md) when they connect and when they start a task. What you write on the page **Memory**, all of them read first.

## Small and quick

| What | How much |
| --- | --- |
| The server | one program of 8 MB |
| Memory | 9 MB when it has nothing to do, 30 MB with 1,000 pages |
| Start | answers after 55 ms |
| Open Mail | 2 ms |
| Open one of the newest emails | 1 ms |

<sub>Measured in Chrome on a Mac in December 2026, with 100 ms of added network delay and a stand-in for Gmail. Mail opens that quickly because the app fetches it ahead. An email from further down waits for Google, about 300 ms here.</sub>

## Good to know

This is a beta, and [Blood](https://github.com/anomalyco/blood) is a young language that still changes. Back up your folder.

- **Not here yet:** publishing a page as a website, a list of tasks across pages, and importing or exporting everything at once.
- **Agents need a key.** The Claude and ChatGPT phone apps only take a web sign-in (OAuth), so they can't connect yet.
- **Left out on purpose:** chat, calls, databases inside pages, and light mode.
- **For one team.** It is made for up to about 50 people and 10,000 pages in each copy.

## Docs

- [Run it on your own server](docs/self-hosting.md): settings, https, updates, backups, and what is in the folder
- [Connect Gmail](docs/mail.md): the steps at Google, what is kept, and what is locked
- [Why it is built this way](docs/adr) and [the words we use](GLOSSARY.md)

## Work on it

You need Blood 0.0.28, and Node only for the editor.

```sh
blood build noname.main --opt z -o noname && ./noname     # http://localhost:8080, files in ./data
blood test src                                    # storage and sign-in
python3 tests/api.py ./noname                     # the server from outside
python3 tests/brain.py ./noname                   # agents over MCP
python3 tests/crash.py ./noname                   # kills it while it saves
python3 tests/mail.py ./noname                    # mail, with a stand-in for Google
python3 tests/mail_faults.py ./noname             # mail when Google, the disk or the server fails
node tests/browser.mjs ./noname                   # two people in a real Chrome
node tests/mail.mjs ./noname                      # mail in a real Chrome
cd editor && npm ci && npm test && npm run build  # writes web/editor.js
```

`site/` is the website, [noname.bluewest.site](https://noname.bluewest.site). It is plain files and not part of the app.

Found a bug, or missing something? [Open an issue](https://github.com/capthvnsen/noname/issues/new).

## Thanks

Pages are drawn by [bloody](https://github.com/madster456/bloody) and written in with [CodeMirror](https://codemirror.net). Created in [T3 Code](https://t3.codes).

[MIT](LICENSE)
