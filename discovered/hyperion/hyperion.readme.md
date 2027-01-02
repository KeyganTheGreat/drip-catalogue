# Hyperion

Hyperion is an app for working with AI that runs on your own computer: chats, bots, mail, calendar, notes, documents, pictures, research and work on your files, in one place.
On Linux it has [a window of its own](docs/window.md). The same Hyperion opens in any browser and [on your phone](#on-your-phone), with everything where you left it.
It uses the models you already have. Connect a ChatGPT, Claude, GitHub Copilot or SuperGrok subscription, a key from a provider, or a model server on your own network.
It never loads or downloads a model itself. Your chats, emails and notes are in one folder on your disk.

Hyperion is written in [Blood](https://blood-lang.org), about 130,000 lines of it, with a page in plain JavaScript. GitHub does not know Blood yet, so the bar with the languages leaves it out.

**Made to go with [Kite](https://github.com/lemon274/kite), and it works without it.** Kite runs models on your own computer, for words, pictures, music and speech, and gives other apps one address for all of them; Hyperion is the place where you use them. Kite may also run on another computer, such as a server at home: give Hyperion its address and key once. Nothing here requires Kite: a subscription, a key or any other model server does as well.

**This is version 1.0, and it is young.** Nobody outside has examined how safe it is, so keep it on your own computer or behind a VPN, and do not open it to the internet. Mail, calendars, cloud storage, chat apps, speech and picture services were so far tried only against imitations of them, not with real accounts. Keep backups, and [say what breaks](https://github.com/lemon274/hyperion/issues).

![The home page in the morning: what is left of each plan along the sky, the morning brief, and what needs an answer](docs/pictures/home.webp)

All pictures here show invented people and data.

## What is different about it

- **It knows what your plans have left.** The Sundial shows how much of each subscription is used, when it resets, and whether it will last at this pace.
- **The button that sends is a sun.** Hold it and pull it up, and this one message is thought about harder. The sky says how long such answers took you, and how many more the plan has room for.
- **It works at night.** What would expire unused can go into a list of jobs while you sleep. In the morning there is a short brief about what was done. See [the night shift](docs/night-shift.md).
- **Several models can work on one question.** Compare them side by side with the names hidden, let a council argue and conclude, or put them into one chat and call them with @.
- **Bots have a face, a character and a memory of their own if you want.** They follow standing orders, and what they need from you waits in one inbox.
- **Everything the page does, a program can do too.** Every call is described in [`web/openapi.json`](web/openapi.json), and Codex or Claude Code can use your notes, mail and calendar through [MCP](docs/mcp.md), as far as you allow.
- **It can go dark for your graphics card.** When a model on the same computer needs it, the theme Eclipse turns the page black and still.

| | |
| --- | --- |
| ![A chat with a plan, steps and code](docs/pictures/chat.webp) Chat | ![A chat beside the changes it made to a project, each with a way back](docs/pictures/work.webp) Work in a folder, with a way back |
| ![A mail conversation with a summary above it](docs/pictures/mail.webp) Mail | ![A week in the calendar, in the theme Papyrus](docs/pictures/calendar.webp) Calendar |
| ![A document with suggestions to accept or refuse](docs/pictures/docs.webp) Documents | ![Two answers to the same question side by side](docs/pictures/compare.webp) Compare |
| ![A note with a table and a list to tick off](docs/pictures/notes.webp) Notes | ![Questions for research, running, recurring and done](docs/pictures/research.webp) Research |
| ![Pictures by day](docs/pictures/gallery.webp) Gallery | ![What is left of each plan, drawn as the path of the sun](docs/pictures/sundial.webp) Sundial |
| ![Seven bots with their faces](docs/pictures/bots.webp) Bots | ![The same chat in Eclipse, black and still](docs/pictures/eclipse.webp) Eclipse |

<p><img src="docs/pictures/phone-home.webp" width="31%" alt="The home page on a phone"> <img src="docs/pictures/phone-chat.webp" width="31%" alt="A chat on a phone"> <img src="docs/pictures/phone-calendar.webp" width="31%" alt="A day of the calendar on a phone"></p>

## What you need

- **Linux.** Hyperion is made on Linux first, and tested on x86-64.
- **Or Windows** 10 or 11, as a program of its own, without Linux inside. It is new: GitHub's Windows machines try every version, and hardly anybody has used it at home yet. [docs/windows.md](docs/windows.md) says how to get it and what is different there.
- **Or a Mac** with an M chip and macOS 15 or newer. Everything for it is written: the start script, starting when you sign in, the fence around commands. It was started and stopped on a Mac of GitHub's, and nobody has used it at home yet. Tell us what you find.
- **Or Docker.** `docker compose up -d` with the file of the newest version; [docs/docker.md](docs/docker.md) says more.
- **The Blood compiler**, only to build it yourself. Hyperion is written in [Blood](https://blood-lang.org).
  ```
  curl -fsSL https://blood-lang.org/install.sh | sh
  export PATH="$HOME/.blood/bin:$PATH"
  ```
- **clang**, for the same, from the package manager of your system: `sudo pacman -S clang`, `sudo apt install clang` or `sudo dnf install clang`. On a Mac it comes with `xcode-select --install`.
- **WebKitGTK 6.0** for the window, and two sets of GStreamer plugins for films and for talking hands-free in it; other sound plays without them. `hyperion install` looks what is missing, says the one line that gets it, and runs it when you say yes. Without them, and on a Mac, Hyperion opens in the browser. [docs/window.md](docs/window.md) says more.

Some parts use other programs when they are there. Nothing breaks without them, and Settings, Health and activity shows which ones were found.

| Program | What it is for |
| --- | --- |
| `codex`, `claude`, `copilot`, `grok` | the subscription of that company |
| `git` | changes, branches and worktrees, and `hyperion update` |
| `bwrap` (bubblewrap) | keeps commands of a model inside their folder. **Worth having.** A Mac has its own way to do this. |
| `rg` (ripgrep) | fast search in files |
| `pdftotext`, `pdftoppm` (poppler) | reading PDFs |
| `tesseract` | text in pictures and scans |
| `ffmpeg` | sound and video, and photos from an iPhone (HEIC; on Ubuntu 24.04 these also need `libheif-examples` and `libheif-plugin-libde265`) |
| Chromium or Chrome | web pages that need a real browser, and documents as PDF |
| LibreOffice | Word files as PDF, with their own layout |
| `node`, `python3` | many MCP servers, and scripts of a model |
| `bw` | passwords from Bitwarden or Vaultwarden |
| `op` | passwords from 1Password |

## Start

**On Windows**, download [hyperion-windows-x86_64.zip](https://github.com/lemon274/hyperion/releases/latest/download/hyperion-windows-x86_64.zip), unpack it with "Extract all", and double-click **Hyperion**. Windows warns because the program is not signed yet: press "More info", then "Run anyway". [docs/windows.md](docs/windows.md) says more.

**On Linux**, one line fetches a finished copy, checks it, puts it into your app menu and starts it. It needs no administrator rights:

```
curl -fsSL https://github.com/lemon274/hyperion/releases/latest/download/get.sh | sh
```

The program goes to `~/.local/lib/hyperion`, your data to `~/.local/share/hyperion`. Or build it from its source, on Linux or a Mac:

```
git clone https://github.com/lemon274/hyperion
cd hyperion
./hyperion
```

It builds the program the first time, which takes a minute or two. Then it says its address, `http://127.0.0.1:7020`, and opens its window. Ctrl+C stops it.

1. **Make your account.** The first person is the owner.
2. **Connect a model.** The page leads you there; the next part of this text says how each kind works.
3. **Ask something.** Type `/` in a chat to see what else it can do, and press Ctrl+K anywhere to find a page, a chat or a setting.

To have it in your app menu, and at work in the background from the moment you sign in to the computer:

```
./hyperion install      # for you alone, without administrator rights; afterwards "hyperion" works in every terminal
hyperion uninstall      # undoes that; your data stays
```

| Command | What it does |
| --- | --- |
| `hyperion open` | opens the window, or brings it to the front, and starts Hyperion when it is not running. `hyperion open /notes` goes to the notes, `--browser` takes the browser. |
| `hyperion open --quick` | a small window for one question. Settings, Keyboard shortcuts says how a key of your desktop opens it |
| `hyperion status` | says whether it runs, at which address, and where your data is |
| `hyperion stop` | stops it; an answer that is being written is kept as far as it got |
| `hyperion --safe` | starts with everything at rest that runs by itself, for when something keeps ending it |
| `hyperion update` | fetches the newest version, makes it ready beside the old one, and changes over. When the new one does not start, the old one comes back with its database. |
| `hyperion back` | returns to the version before the last update, with the database as it was then |
| `hyperion backup`, `hyperion restore FILE` | a backup and the way back from the terminal, for a timer or when the page does not open |
| `hyperion reset-password NAME` | a new password for somebody who cannot get in any more |
| `hyperion help` | the rest, such as `--port`, `--data` and `--host` |

### Updates

Once a day Hyperion asks GitHub whether there is a newer version; it says nothing about you or your computer. When there is one, whoever looks after this Hyperion reads what is new and can install it with one press, or with `hyperion update`. Under Settings, Server, they can also come by themselves at night, or not at all.

You can go on working while it is fetched and checked, or built from its source. Then Hyperion restarts, which takes some seconds. If the new version does not start, the old one comes back with its database. Files you changed yourself are never lost: when they are in the way, it says which and leaves everything as it is.

You get versions with a number and a few lines about what is new, not every change. `hyperion update --newest` takes every change as it is made, and is meant for people who work on Hyperion. In a container a new version is a new image, see [docs/docker.md](docs/docker.md).

## Connect your models

Open **Connections**. You can have as many as you like, also several accounts of the same kind, and choose for every chat who answers. When one is used up or does not answer, the next one can take over; that list is under Settings, Models.

**A subscription.** Hyperion talks to the company's own program, which has to be installed on the same computer. You sign in on the company's page, and that program keeps the sign-in.

| | Program | Worth knowing |
| --- | --- | --- |
| ChatGPT | [Codex](https://developers.openai.com/codex/cli) | can make pictures too |
| Claude | [Claude Code](https://code.claude.com/docs) | |
| GitHub Copilot | [Copilot](https://docs.github.com/copilot/how-tos/copilot-cli) | models of several makers |
| SuperGrok | [Grok](https://x.ai/cli) | |

The rules of these companies for their plans hold here as well. Claude Code and Grok are started without any API key, other address or cloud service that is set in your environment, so that nothing is charged to a key by accident. If your Claude account allows extra usage, it is used only after you switch on **Go on when the plan is used up** for that connection.

**A key.** OpenAI, Anthropic, Google Gemini, xAI, OpenRouter, Groq, DeepSeek, Mistral, Azure OpenAI and a dozen others are in the list. Anything else works when it speaks like OpenAI or Anthropic: give its address. You pay the provider for what you use.

**Models on your own computer, with [Kite](https://github.com/lemon274/kite).** This is the pair Hyperion is made for, but it is optional. Install Kite, get a model in it, and Hyperion has it: for chats, pictures, music and speech, with nothing to set up. Kite need not be open. When you send a message to one of its models, Hyperion starts it without its window, and lets it go when nobody has used it for a quarter of an hour or when Hyperion ends; then your graphics card is free again. The first answer takes a little longer, and the chat says what it waits for. Work in the background, such as a bot at night, uses Kite while it is running; it starts Kite only when you chose one of its models for that work yourself, and while the card is mostly free. A switch under Connections turns Kite off in Hyperion. This works on Linux, when both belong to the same person; in Docker or in Windows, Connections shows Kite once it is open, and one press connects it.

**Kite on another computer**, such as a server without a screen: run `kite serve` there, turn on other devices with `kite network on` and a key with `kite network key`, then add it under Connections, **On another computer**, with that address and key. It stands beside the Kite of this computer under a name of its own. Hyperion cannot start that one. Both computers have to be in the same home or office network, or in the same Tailscale network from Kite 2.1 on, for Kite refuses the internet.

**Another server of your own.** Start Ollama, LM Studio, llama.cpp, vLLM or LiteLLM as you always do. Hyperion looks for them on this computer, and takes an address for those on another one.

**In a chat.** The button with the model's name shows what you used last, and below it your providers. Press a provider for its models, or type a few letters of a name. An old chat whose model is gone goes on with the one its plan suggests now, or with your model for chats. Beside it stands how long the model thinks: Medium in every new chat, and as long as it can for a model of Kite, until you choose something else there. Names of chats and other small jobs are done with Low; a model on your own computer is left as it is for them. Both can be changed under Settings, Models.

## What is in it

**Chats.** Branches and versions of an answer, folders, search in everything, files and pictures, a queue for the next question, private chats that are gone when you leave them, `/sh` or a line that starts with `!` for a command of your own, presets and saved prompts. A plan first when you want one: you approve it, change it or drop it before anything happens. `/btw` asks something beside the chat and leaves no trace in it. When you switch it on, it suggests what to write next, and Tab takes it. What you talk about opens beside the chat when you ask for it: a note, a mail with an answer begun, a file at its line, a setting. Chats from ChatGPT, Claude, Open WebUI and Odysseus can be brought in.

**Several models.** Side by side with hidden names, a scoreboard of your own votes, test sets, a council, group chats.

**Bots.** Ready-made ones to begin with, or describe your own. Standing orders in plain words ("every weekday at seven"), watching a page for changes, small apps that a model builds for you, one inbox for everything that needs your decision, and the [night shift](docs/night-shift.md). On the board you write down what should be done, one card each; a free bot takes the next one and leaves the result on it. A bot can also write to you first when it has something to say: off until you switch it on, at most as often as you choose, and its page says what that used.

**[Work on this computer](docs/work.md).** Give a chat a folder: it reads, edits and runs things there. You see files, differences, a terminal and the website it just started beside the chat; point at a part of that page to say what should change. The sidebar can group chats by project, and a session you began with Codex or Claude Code in a terminal goes on here with all it knows. Every model follows the `AGENTS.md` and `CLAUDE.md` of a project, and files open in your own editor. What an answer changed in the folder can be rewound, and single parts of a file can be staged or discarded. A review by a second model puts its findings beside the lines they are about. Helpers work on parts at the same time. A git worktree keeps an experiment apart; say once what a new copy needs, such as `npm ci` and your `.env`, and each one is ready before the chat begins. Buttons for Run, Test and whatever else you start often stand beside the chat. A chat can change files in more than one folder: add them in the folder menu or with `/add-dir`. The folder may lie on another computer that you reach over ssh, or the commands of a project run in a container. Your own [hooks](docs/work.md#hooks) can look at every step.

**[Mail](docs/mail.md).** Any account with IMAP and SMTP. Sorted by what needs an answer, with summaries, drafts in your tone, rules, sending later, and unsubscribing from mailing lists. At the mail desk a small model can read everything and a stronger one only what matters, each with as much freedom as you give it.

**[Gmail, Google Calendar and Contacts](docs/google.md).** All three with one password made for Hyperion. Say what may happen there, from only reading to sending. See your partner's calendar beside yours, and make one event for both.

**[The instruments](docs/instruments.md).** Three skies that say what is true. The Sundial shows what your plans have left. The button that sends is a sun: hold it and pull it up, and this one message is thought about harder. In Together everybody's day is a layer of cloud, light falls where all of you are free, and you can push a cloud aside.

**Calendar, contacts, notes, tasks.** CalDAV and CardDAV, subscribed calendars, invitations, events typed as a sentence, and labels that new events get by themselves. Notes with links between them, daily notes, drawings, reminders that come back. Hyperion can also do what a note or a task says, and leaves the answer there.

**Documents.** Text, sheets, slides and code. Opens and writes Word, Excel and PowerPoint files and reads the old ones of these too. A Word file keeps its own layout when you change the words in it. Texts, tables, slides and web pages can become a PDF, a PDF can become a Word file, and forms are filled in and signed. A model makes suggestions, and you accept or refuse them one by one.

**[Pictures, videos and music](docs/gallery.md).** Made by Kite on your own graphics card, or by OpenAI, Google, xAI, a ChatGPT plan, Stability, Replicate, fal, or by ComfyUI and AUTOMATIC1111 on your own machine. An editor with layers, and a gallery with albums that also takes HEIC and raw photos.

**[Recipes](docs/recipes.md).** A cookbook for the household. Recipes from a link, a photo or a text, amounts for as many as you are, a plan for the week, a shopping list that works in the shop, and timers for a whole meal in one picture.

**[Research and the web](docs/web.md).** Reads many pages and writes a report in which every quote was checked against its page. Can look again every week and say only what is new. Pages that need a click or a sign-in open in a browser of its own, where you can watch and take over.

**Library.** What Hyperion remembers about you, which you can read, change and delete; skills; your own documents to ask questions of.

**[Voice](docs/voice.md).** Dictate into any field, talk hands free, have answers read aloud, record a meeting and get a transcript. With a model for speech in Kite, what you say is written down on your own computer, without any setting. Otherwise it needs a speech service: Speaches, whisper.cpp or Kokoro (for reading aloud) at home, or one on the internet (Groq and Google Gemini have a free tier).

**[Chat apps](docs/chat-apps.md).** Telegram, WhatsApp (your own number or a business one), Signal, Discord, Slack, Microsoft Teams, Google Chat, Mattermost, iMessage, SMS, Matrix and email. Notifications on your phone also through ntfy, Gotify, Pushover or the browser.

**[The terminal](docs/terminal.md).** `hyperion ask "..."` answers one question, also about what comes through a pipe; `hyperion chat` is a whole chat with tools, permissions and your bots. Notes, tasks, calendar and mail from there too.

**[Your editor](docs/editors.md).** Zed, JetBrains, VS Code and others can have Hyperion as their agent, through the Agent Client Protocol.

**[Other programs](docs/mcp.md).** MCP servers, services with an API such as Home Assistant or GitHub, webhooks in both directions, API tokens.

**[Plugins](docs/plugins.md).** Install those of Codex and Claude Code from the page, and open what is in them to every model.

**[Google Drive and OneDrive](docs/cloud.md).** With Docs, Sheets, Slides, SharePoint and OneNote: ask about your files, add them to a message, keep a folder in the library, and let a model change them when you allow it.

**[Models for other programs](docs/models.md).** An address that understands OpenAI's API, for everything that lets you enter one: an editor, a notes program, a script. Behind it are the models you connected, your ChatGPT and Claude plans among them, and your bots.

**Looks.** 24 themes, or one of your own: made by hand, or described in a chat ("a harbour at night, with one lamp") and drawn by the model. Type size, space and corners can be set, or asked for in a chat ("larger type, please"); shortcuts can be changed, and the page works on a phone.

## How safe it is

A model that can read your mail and run commands can also do harm, by mistake or because a web page talked it into something. This is what stands in the way.

**You choose for each chat how much it may do.**

| | |
| --- | --- |
| Read only | looks and plans, changes nothing |
| Ask first | asks before it changes or runs anything. This is where a new chat begins. |
| Auto | works freely in its folder, and asks before it sends something out, leaves the folder or sets up work that goes on by itself |
| Approve for me | works as in Auto, and a second model answers what you would be asked: it lets through what your task needs, holds back what it does not, and leaves the rest to you |
| Full access | never asks. Only for what you would do blindly yourself. |

An email that a model wrote waits for your yes, even with full access.

The second model hears what you asked for and sees one step at a time, never the pages and files the first one read. It can be wrong in both directions: what it held back is shown with its reason and a button to allow it once. Which model looks is the role "Looks at steps" under Settings, Models; what it should know about your work stands under Settings, Permissions. Codex brings a reviewer of its own, which is used there.

What a model sets up to run later, such as a standing order or a card on the board, gets no more freedom than its chat. In Auto it asks before it sets up an order or a bot, and every time before one may run a command by itself or work in another folder.

Under Settings, Permissions you can also write lasting rules for commands, files, websites and tools: always allowed, always ask, or never. A rule comes before the mode of the chat, also before full access.

**Commands are fenced in, when bubblewrap is installed; on a Mac the system does it. On Windows there is no fence yet, so Hyperion asks before each command.** Inside the fence, in Auto they see the chat's folder and the tools you installed, and nothing else of your home folder; they can write only there, in folders you added, in `/tmp` and in caches of their own; and they have no network until you allow it for that command, or only the addresses you chose. In Read only they can write nothing either. What stays in the folder can still do harm later: read a program or a script that Auto changed before you run it yourself. A command that you allow in Ask first, and everything in Full access, runs with your own rights. Commands of Claude Code go through the same fence. Codex brings one of its own: in Auto it writes only in the folder and has no network, but it can read more of the disk than that. Grok and Copilot cannot be fenced in, so in Auto they ask before every command that does more than look.

**Some places are closed to models.** SSH and GPG keys, browser profiles, files with passwords, and Hyperion's own data.

**A project may bring settings that start programs.** Before Codex or Claude Code uses the ones of a folder, Hyperion asks you once. You can take a yes for Claude Code back under Settings, Permissions.

**Text from outside is not an order.** Web pages, emails and answers of tools are handed to the model marked as data. That helps, but no such mark is perfect; this is why the steps that matter ask you. In a chat that read such text, what a model wants to remember about you waits for your yes unless you said it yourself, and so does an address it put together, which could carry your words away. For the same reason pictures from the web wait for a click. Links from outside cannot reach into your home network, and pages a model wrote run shut off from the rest.

**Secrets.** Keys and passwords are stored encrypted, and your own password only as a hash. Models can use an entry of the vault by name without seeing it. The page shows that a key is there, never the key.

**Who gets in.** Hyperion listens only on your own computer until you change that. Everybody has to sign in, with a second step if you like. Other people you invite have their own space, and at first no access to the files and commands of the computer.

**What leaves your computer.** What you ask, and what the model reads for it, goes to the provider you connected. A chat with a model on your own computer stays there, also for its title and when that model is off, unless you say otherwise; what it adds to the memory is known in other chats too. Pictures on other sites wait for your click. Searches go to the search engines you chose, and the weather on the home page asks Open-Meteo when you gave it a place. Hyperion itself reports nothing to anybody; once a day it asks the place it came from whether there is a newer version, which you can switch off under Settings, Server. With only a model of your own connected, your questions stay at home.

**What it cannot promise.** It is young, and nobody outside has examined it. Whoever can read your files can read its data folder, apart from the secrets, whose key lies beside them. Do not open it to the internet without one of the ways below.

## On your phone

Start Hyperion with `--host 0.0.0.0`, or change it under Settings, Server, and open the address it shows on the phone. Before the first account exists, it then asks for a code that stands in the terminal, so that nobody else in the network can be faster. Instead of the whole network you can choose one address of this computer, such as the one of Tailscale or of a VPN: then nobody gets in another way, and this computer itself always does.

From outside your home, do not open a port in your router. Settings, Server has the lines for Tailscale, which only your own devices can reach, and for Caddy with a name of your own. Notifications, the microphone and Hyperion as an app on the phone need HTTPS; both of these bring it, and for your own network the same page makes a certificate.

Once it is installed on an Android phone, Hyperion stands among the apps you can share with. Share a picture, a PDF, a sound or a link, and say what becomes of it: a question in a chat, a note, a picture in the gallery, a document, or a recording with its words written down. Questions that reach you as a notification have their answers in it: Allow once and Don't allow, or a field for your own words. An iPhone shows the notifications too, but without buttons, and does not let pages take part in sharing.

## Your data

Everything lies in `~/.local/share/hyperion`, on Windows in `%LOCALAPPDATA%\Hyperion`, or in the folder you give with `--data`.

| | |
| --- | --- |
| `hyperion.db` | chats, notes, mail and all the rest, an SQLite database |
| `files/` | uploads, pictures and made files |
| `secret.key` | opens the stored keys and passwords. Never give it away. |
| `backups/` | the backups made on this computer |

**Backup.** Settings, Backup makes one file with everything, now or every night, and can copy it to another disk. Give it a password: then it is encrypted and contains the key for your stored secrets. Without a password anybody who has the file can read it, and the keys of your providers have to be typed again after a move.

From a terminal, `hyperion backup FILE` writes the same file, `hyperion backup check FILE` says what is in one, and `hyperion restore FILE` puts it in place while Hyperion is stopped. What was there before is kept for two weeks. A backup also holds what waited to be sent when it was made. None of that goes out a second time: such emails stand among your drafts and say that you should look in Sent first, and standing orders go on with their next time.

**Another computer.** Make a backup with a password, and on the new computer run `hyperion restore FILE`. Or start Hyperion there, make an account, and choose the file under Settings, Backup.

**Another program.** Settings, Account, Download everything gives you one JSON file.

**Away with it.** `hyperion uninstall`, then delete this folder and the data folder.

## Settings from outside

For a container ([docs/docker.md](docs/docker.md)) or a script, before anybody has opened the page. The command line counts before these, and these count before what was saved in the page.

| | |
| --- | --- |
| `HYPERION_DATA`, `HYPERION_WEB` | the data folder, and the folder `web` |
| `HYPERION_HOST`, `HYPERION_PORT` | the address, such as `0.0.0.0`, `100.64.0.9` or `fd7a:115c::9`, and the port, such as `7020` |
| `HYPERION_MEMORY` | how many megabytes it may take before it is started anew; `0` is no limit. Without it, three quarters of what is there, and at most 8192 |
| `HYPERION_NAMES` | names it answers to beside plain addresses, such as `ai.example.org`, with commas between them |
| `HYPERION_OWNER` with `HYPERION_PASSWORD_FILE` or `HYPERION_PASSWORD` | makes the first account. Once there is one, they do nothing. |
| `HYPERION_TRACK` | `main` takes every change when Hyperion updates from its sources, not only what was released |
| `HYPERION_SETUP` | a JSON file with connections to models and with settings, read once |

```
{"connections": [{"preset": "openai", "key_file": "/run/secrets/openai"},
                 {"preset": "ollama", "base": "http://ollama:11434/v1"}],
 "settings": {}}
```

## When something does not work

- **"Hyperion is already running with the folder ..."** Only one can use a data folder. `hyperion status` says where it is, `hyperion stop` ends it.
- **"Port 7020 is taken."** Start it with another one: `hyperion --port 7021`.
- **A subscription is not found.** Its program has to be installed for the same user. Install it, then press Look again under Connections.
- **"This address is not one Hyperion answers to."** You opened it by a name it has not heard of. Add the name under Settings, Server, on an address that works.
- **Hyperion ended and came back.** An error in it ended it, and it started itself again, which takes about a second. Answers that were being written are kept as far as they got. What ended it twice is left alone for a while: one email, one file, or a whole part such as the calendar, while everything else goes on. Settings, Health and activity shows what it was, with a button to try it again. The same happens when it hangs, which it notices after a minute or a few, and when it takes too much memory (`HYPERION_MEMORY`). After five stops in a row it starts with everything at rest and tries again an hour later. You can start it like that yourself with `hyperion --safe`: chats work, and nothing runs by itself.
- **Anything else.** Settings, Health and activity shows what went wrong lately, and the log.
- **A forgotten password.** An owner or admin makes a link for a new one under Settings, People. When nobody can get in, type `hyperion reset-password NAME` on the computer it runs on; `hyperion no-two-step NAME` is for a lost phone. `hyperion people` says who is there.

## How it is built

The server is one program written in Blood 0.0.30, in [`src/`](src), about one file for each area, with SQLite inside. The page in [`web/`](web) is plain HTML, CSS and JavaScript modules: no framework and no build step, what you read is what runs. The page itself loads no fonts or scripts from other servers. Two things in a sandbox can: Python in a chat comes from jsdelivr.net, and the preview of a page that a model wrote may load libraries from public servers, and pictures from anywhere once you let it.

The finished program is about 28 MB. On an eight-core desktop it gave its first answer 0.2 seconds after the start, used 37 MB of memory with an empty data folder, and stayed below 2 % of one core at rest with 50,000 messages and 20,000 emails.

```
blood check                       # does it compile?
blood build --dev -o build/hyp    # a quick build for working on it
blood test                        # the tests inside the source
python3 tests/all.py              # everything else: the server, the page in a real browser, pretend mail servers and chat apps
python3 tests/demo.py             # Hyperion with the invented data of the pictures above
```

The tests need Python, Node and Chromium. They never use your accounts. [`AGENTS.md`](AGENTS.md) explains how the source is arranged and what to watch out for.

## Licence

Hyperion is free under the [MIT License](LICENSE): use it, change it, build on it and pass it on, as long as its copyright note stays with it. What comes from other people, such as fonts, icons and libraries, is listed with its licence in [THIRD-PARTY.md](THIRD-PARTY.md).
