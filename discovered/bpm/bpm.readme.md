<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/banner-dark.svg">
  <img src="assets/banner-light.svg" alt="">
</picture>

# BPM: Blood Process Manager

BPM keeps your programs running in the background. Start one, close the terminal, and it keeps running. If it
crashes, BPM starts it again.

## For humans

BPM runs anything you can start from a terminal: a web server, a bot, a script. It's one file, about 3 MB, for
macOS and Linux. It's basically PM2 written in [Blood](https://blood-lang.org).

It can also:

- start your apps when the machine boots (Linux), or when you log in (Mac)
- restart an app when its files change, when it uses too much memory, or at set times
- run several copies of an app on one port, and replace them one by one when you deploy
- get new versions of an app from wherever you keep them, and go back to the last one that worked
- keep what your apps print, and show all of them on one live screen
- start every app of a project from one file, including the `ecosystem.config.js` you have from PM2
- let your coding agents manage your apps, with its MCP server

## For coding agents

Use BPM for servers and other programs that should keep running after your session. If you have BPM's MCP
tools, [use those first](#mcp-or-the-command-line). `bpm COMMAND --help` has every option that isn't here.

### Install

```sh
curl -fsSL https://github.com/luisrudge/bpm/releases/latest/download/install.sh | BPM_BIN="$HOME/.local/bin" sh
```

This works on Macs with Apple silicon (macOS 15 or later), and on any Linux on x86-64 or ARM64. Without
`BPM_BIN`, it installs to `/usr/local/bin`, and may need `sudo` and the user's password. If the folder isn't in
`PATH`, the script says so.

To upgrade, run `bpm update`. It downloads the latest release, replaces `bpm` and switches the daemon to it. The
apps keep running. Where only root can write, it uses `sudo`.

To build it instead, you need Git, Blood 0.0.30 and Clang 18 or newer. On a Mac, Apple's Clang 17 or newer will do. In the folder
with BPM's source:

```sh
curl -fsSL https://blood-lang.org/install.sh | sh -s -- --version 0.0.30
export PATH="$HOME/.blood/bin:$PATH"
scripts/build.sh
mkdir -p ~/.local/bin && install bpm ~/.local/bin/
```

### MCP or the command line

The MCP tools are `list_apps`, `describe_app`, `read_logs`, `add_app`, `start_apps`, `stop_apps`,
`restart_apps`, `reload_apps`, `scale_app` and `delete_apps`. Those that start something wait a second. If the
app crashes in that time, you get an error with the end of its log. A later crash shows in `list_apps`. Use
the command line for config files, and for settings that `add_app` doesn't take.

To set them up in Claude Code, run this. You get the tools in the next session:

```sh
claude mcp add bpm -- bpm mcp
```

With `bpm mcp --read-only` there are only the first three. In other programs, add a stdio server with the
command `bpm` and the argument `mcp`.

### What goes wrong if you guess

- **With `bpm start`, options go before the program.** `bpm start app.js --name api` passes `--name api` to
  `app.js`. BPM may warn on stderr, and still exits with 0. Right: `bpm start --name api node app.js`.
- **Always pass `--name` when you add an app.** Without it, `bpm start npm run dev` makes an app named `npm`,
  and `bpm start server.js` one named `server`. That fails if another program has the name already.
- **`bpm start --name api node server.js` adds a new app, and it's an error if there is an `api` already.**
  `bpm start api` starts the `api` you have if it was stopped, and does nothing if it runs. After a change to
  the code, use `bpm restart api`.
- **After a start, `online` and exit status 0 don't mean that the app stayed up.** They only mean that the
  program began to run. Wait 2 seconds, then look at `bpm list --json`: `status` should be `online`, and
  `restarts` no higher than before.
- **BPM restarts a program no matter how it ends, even with exit code 0.** For something that runs once, add
  `--no-autorestart`.
- **`all` is every app in this `BPM_HOME`, including the user's.** `bpm kill` stops them all, and the daemon
  too. To try something out, make up a new folder and set `BPM_HOME` to it for every command. That gives you a
  daemon and a list of apps of your own, and there `bpm kill` is safe.
- **Looking can start apps.** If the daemon isn't running, for example after a reboot, `bpm list` starts it,
  and with it every app that nobody stopped. The MCP tools that only look don't do that.
- **`bpm start` saves your whole environment for the app, secrets included.** `add_app` over MCP passes only
  `PATH`, `HOME`, `USER`, `LOGNAME`, `SHELL`, `LANG`, `LC_*`, `TZ` and `TMPDIR`, and what you put in `env`.
- **Give secrets to an app in a file.** With `bpm start --env-file .env --name api node server.js`, or `env_file`
  in a config file or in `add_app`, BPM reads the variables in `.env` at every start and doesn't save them. They
  win over the ones from your shell. After a change to the file, `bpm restart api` is enough. If the file is
  missing or wrong at a start, the app is `errored`.
- **An app keeps the environment it was started with.** To give it the one that your shell has now, use
  `bpm restart api --update-env`.
- **`bpm env api` prints secrets.** Don't run it unless you need a value from it.
- **Command lines and logs aren't hidden.** `bpm list --json` and the MCP tools show an app's arguments, and
  `read_logs` shows what it prints. Pass secrets as environment variables, and don't print them.
- **`bpm update` does more than `pm2 update`.** PM2's only restarts its daemon with the version that npm
  installed, and restarts the apps with it. BPM's also downloads the latest release, and the apps don't
  restart. To keep a version that you installed yourself, use `bpm update --no-download`, which only switches
  the daemon.
- **`restarts` counts crashes** and other ends that nobody asked for. `bpm restart` doesn't change it.
  `bpm reset api` sets it to 0.
- **`bpm logs api` prints the last 50 lines of stdout, then of stderr, and ends.** Don't add `-f`, which never
  ends.

### Start an app and check it

```sh
bpm start --name api --cwd /srv/api node server.js
sleep 2
bpm list --json
bpm logs api -n 20
```

If a command needs a shell, use `sh -c`: `bpm start --name web sh -c 'cd web && npm run dev'`.

Commands for apps that exist take a name, an id, `all`, or a namespace, which means every app in it. An app is
in the namespace `default` unless you set another. You can give several, with spaces: `bpm stop api worker`.
When an app has several copies, `web` means all of them. Copies count from 0, so `web@0` is the first.

### JSON

`bpm list --json` prints an array with one object per app, or one per copy for an app with several. Only
`list` and `describe` have `--json`.

```json
{"id":0,"name":"api","namespace":"default","instance":null,"status":"online","pid":31494,"uptime_ms":4012,"restarts":0,"cpu_percent":0.0,"memory":39845888,"last_exit":null,"command":"/usr/bin/node server.js","cwd":"/srv/api","log":"/home/me/.bpm/logs/api.log","err_log":"/home/me/.bpm/logs/api.err","log_user":null,"err_log_user":null,"watching":false}
```

- `status` is `starting`, `online`, `stopping`, `stopped`, `restarting` (it crashed, and BPM waits before the
  next try) or `errored` (BPM gave up).
- `pid`, `uptime_ms`, `cpu_percent` and `memory` are `null` when it doesn't run, and the last two also just
  after a start. `memory` is in bytes, and 100 in `cpu_percent` is one core.
- `memory` covers the app and everything it started. On a Mac it's what Activity Monitor shows, and on Linux
  the resident size. `--max-memory` compares the same number.
- `last_exit` is how it last ended, such as `code(1)` or `signal(15)`.
- `log` is the file with its stdout, and `err_log` the one with its stderr.
- `instance` is the number of the copy, for an app with several.

`bpm describe api --json` prints an array of `{"info": ..., "spec": ...}`. `info` is the object above, and
`spec` has the settings. `spec.env` is always empty, even when the app has an environment. Warnings go to
stderr, so stdout stays valid JSON.

### Exit status

| Status | Meaning |
|---|---|
| 0 | Done. After `start` and `restart`, the app can still crash a moment later. `list` also exits with 0 when apps are `errored` |
| 1 | It failed, or the app you started or restarted is `errored`. A line on stderr that starts with `bpm:` says why |
| 2 | The command line is wrong, such as an option that doesn't exist |

`bpm deploy` and `bpm rollback` tell more:

| Status | Meaning |
|---|---|
| 0 | The app runs the version and it's healthy, or there was nothing new |
| 1 | The app has the new version now, but that one ended or isn't healthy |
| 3 | Nothing was switched. The app runs what it ran before |
| 4 | Nobody knows, because the daemon doesn't answer or couldn't save the switch. See `bpm describe api` |

### When something fails

| You see | Do this |
|---|---|
| `restarting` or `errored` | `bpm logs api --err`. Fix the cause, then `bpm restart api` |
| ``there is already an app called `api` `` | `bpm restart api` if it's the same app. It takes new settings too: `bpm restart --max-memory 500M api`. For another program, `bpm delete api` and start it again |
| `the daemon isn't running, so there are no apps` | This `BPM_HOME` has no apps, not even stopped ones. `bpm start` adds one and starts the daemon |
| `the daemon still runs BPM 0.1.0, and this is ...` | Only a warning: another `bpm` was installed. `bpm update --no-download` switches the daemon to it, and apps keep running |
| `macOS keeps BPM out of ..., so copies of it can't share a port` | The program is one of Apple's, or is signed in a way that forbids it. Use another build of it, like Homebrew's, or leave out `-i`. If one script starts it from another, write `sh ./inner.sh` instead of `./inner.sh` |
| `only root can do this. Run:` | On Linux, `bpm startup` prints a `sudo` command on stdout. Ask the user to run it |
| `launchd doesn't watch it yet` | On a Mac. The line says why. Your apps still run, so run `bpm startup` again in a moment |

### Config file

`bpm init` writes a sample `bpm.toml`. `bpm start` without arguments looks in the current folder for
`bpm.toml`, `bpm.json`, `ecosystem.config.js` (or `.cjs`, `.mjs`, `.ts`) and `ecosystem.json`, in this order.
For another file, give its name: `bpm start staging.toml`. It has to end in `.toml`, `.json`, `.config.js`, `.config.cjs`, `.config.mjs` or
`.config.ts`. YAML doesn't work.

```toml
[[apps]]
name = "api"
script = "server.js"          # or: command = "npm run dev"
args = ["--verbose"]
cwd = "api"                   # relative to this file's folder. Default: that folder
autorestart = true
watch = ["src"]               # or true for all of cwd
max_memory_restart = "300M"
cron_restart = "0 3 * * *"
kill_timeout = "5s"
max_restarts = 10             # quick crashes in a row before BPM gives up. Or "unlimited"
env_file = ".env"             # relative to cwd. What is under [apps.env] wins over it

[apps.env]                    # after the app's settings. What is below this line becomes a variable
PORT = 3000

[apps.env_production]         # added with --env production
NODE_ENV = "production"
```

- The settings have PM2's names. One that BPM doesn't know only gives a warning. With any other mistake in the
  file, the command fails and nothing changes.
- `bpm start` starts what doesn't run and restarts the apps whose settings changed in the file.
  `bpm restart api` doesn't read the file.
- Only two options go with a file, before or after it: `--env production`, and `--only api,worker` with
  commas. For example: `bpm start staging.toml --env production`.
- If you use `--env`, pass it every time you run `bpm start` or `bpm reload` with the file. Without it, those
  variables go away again.
- An app that you remove from the file keeps running until you run `bpm delete worker`.

### New versions of an app

Tell BPM how to find the latest version of an app and how to get it, with two shell commands. `bpm start` gets
the first one, and `bpm deploy api` the ones after that.

```toml
# a single program
[[apps]]
name     = "api"
script   = "./api"
latest   = "curl -fsSL https://files.example.com/api/latest.txt"
download = "curl -fsSL https://files.example.com/api/$BPM_VERSION/api -o api"
health   = "http://127.0.0.1:3000/health"

# a Node app from Git
[[apps]]
name     = "web"
script   = "server.js"
latest   = "git ls-remote https://github.com/acme/web refs/heads/main | cut -f1"
download = "git clone https://github.com/acme/web . && git checkout $BPM_VERSION && npm ci && npm run build"
```

```sh
bpm deploy api          # the latest version. If the app has it already, this does nothing
bpm deploy api v1.4.0   # this one
bpm rollback api        # back to the last version that worked
```

- `latest` runs in the folder of the config file, and prints one line: the version. That can be anything, like a
  tag, a commit or a date. BPM only compares it with the one that runs.
- `download` runs in a new, empty folder and puts the app there. `$BPM_VERSION` is the version, and
  `$BPM_CONFIG_DIR` the folder of the config file, for a script that you keep there.
- Both run as you, with your environment. They can't ask for a password. `latest` may take 30 seconds and
  `download` 30 minutes. `download_timeout = "1h"` changes that.
- BPM doesn't save or log what they print. But it saves the commands, and `bpm describe --json` shows them, so
  keep tokens in a file.
- **BPM doesn't check what was downloaded.** That's up to your command. If it fails, nothing changes. For
  example, with a list of checksums next to the program:
  `curl -fsSL .../api -o api && curl -fsSL .../SHA256SUMS | grep ' api$' | sha256sum -c`.
- `script` is in the folder of the version. A name without a slash, such as `npm`, is on `PATH` as usual.
- `health` is a URL that answers with a 2xx status when the app works. It gets 30 seconds, or
  `health_timeout = "2m"`. Without `health`, the app has to run for 10 seconds.
- **`bpm deploy` never goes back by itself.** If a version isn't healthy, it stays, `bpm deploy` exits with 1, and
  you decide. With `auto_deploy`, see below, BPM can go back for you. BPM keeps the last version that worked, however many bad ones come after it.
- **`bpm rollback` brings back the program, not its data.** If a version has changed a database, it stays
  changed. Going back needs no network and no build.
- After a change to the config file, run `bpm start`. `bpm deploy` doesn't read the file.
- These apps can't have several copies, run as another user, or use `watch`. `bpm run` doesn't take them.

**Keep data and settings outside of the version.** The app runs in the folder of its version, and BPM deletes
that folder a few versions later. With `cwd = "data"` it always runs in `data`, next to the config file, and
only `script` comes from the version. Then `env_file` starts in there too, as in every other app: `"../.env"`.
Without `cwd`, `env_file = ".env"` is next to the config file.

**New versions by themselves.** With `auto_deploy`, BPM runs `latest` on a schedule and deploys what's new. It's off
unless you set it.

```toml
auto_deploy   = "*/5 * * * *"   # every 5 minutes. The same syntax and time zone as `cron_restart`
auto_rollback = true            # the default. `false`: a bad version stays, and you decide
```

- **Every new version that `latest` prints goes live**, and nobody is asked. So let it print only what may: a
  release or a branch that your tests have passed, for example.
- If a version isn't healthy, BPM goes back to the last one that worked. Like `bpm rollback`, that doesn't undo
  what the version did to your data. If no earlier version worked, the bad one stays.
- A version that wasn't healthy gets no second try by itself. The next one that `latest` prints does. To try the
  same one again, run `bpm deploy api`.
- BPM doesn't compare versions to see which is newer. But it never goes by itself to one that the app has left,
  such as the one before a `bpm rollback`. It remembers the last 100. `bpm deploy api` takes any of them.
- If nothing was switched, because the download failed for example, the next check tries again. If that fails too,
  BPM waits 10 minutes, then twice as long each time, up to 6 hours. Another version needn't wait.
- There is no check while the app is stopped, or while somebody deploys it. After a time without BPM, or with the
  machine asleep, one check makes up for all that were missed.
- Both commands run with the environment that the app was started with, but without the variables of the config
  file. After a change to `PATH` or a token, run `bpm restart api --update-env`.
- `bpm describe api` shows the version, how the last try went and which version is skipped. `daemon.log` in BPM's
  folder has a line for everything that `auto_deploy` did.

From a public GitHub release:

```toml
[[apps]]
name     = "api"
script   = "./api"
latest   = 'url=$(curl -fsSLI -o /dev/null -w "%{url_effective}" https://github.com/acme/api/releases/latest) && echo "${url##*/}"'
download = "curl -fsSL https://github.com/acme/api/releases/download/$BPM_VERSION/api-linux-x86_64 -o api"
```

From a private one, with `jq`. `github.header` has one line, `Authorization: Bearer YOUR_TOKEN`, and only you
may read it (`chmod 600 github.header`). Curl reads the token from there, so it isn't in the arguments of a
process, where everybody on the machine could see it.

```toml
[[apps]]
name     = "api"
script   = "./api"
latest   = "curl -fsSL -H @github.header https://api.github.com/repos/acme/api/releases/latest | jq -r .tag_name"
download = 'sh "$BPM_CONFIG_DIR/download.sh"'
```

```sh
# download.sh
set -e
releases=https://api.github.com/repos/acme/api/releases
auth="@$BPM_CONFIG_DIR/github.header"
file=$(curl -fsSL -H "$auth" "$releases/tags/$BPM_VERSION" | jq -r '.assets[] | select(.name == "api-linux-x86_64") | .url')
curl -fsSL -H "$auth" -H "Accept: application/octet-stream" "$file" -o api
```

### Defaults

| What | Default |
|---|---|
| BPM's own folder | `~/.bpm`. `BPM_HOME` sets another |
| Logs | `logs/NAME.log` and `logs/NAME.err` in there. When one grows past 10 MB, BPM moves what's in it to `NAME.log.1` or `NAME.err.1` and replaces the one before |
| Stopping | SIGTERM to the app and everything it started, SIGKILL after 5 seconds |
| Crashes | If the app ran for at least a second, BPM restarts it at once. If not, it waits 100 ms, and twice as long each time, up to 15 s. It gives up after 10 quick crashes in a row, which takes about 40 seconds. With `--max-restarts unlimited` it never does |
| Versions of an app | `releases/NAME` in BPM's folder: the one that runs, and the last other one that worked |
| Files watched | Not `node_modules`, hidden files or its own logs |

### After a reboot

On Linux with systemd, `bpm startup` prints a `sudo` command. Ask the user to run it once, and from then on the
apps start when the machine does.

On a Mac, run `bpm startup` once, without `sudo`. From then on launchd starts BPM and the apps when the user logs
in, and starts BPM again if it crashes. Apps that run already keep running. `bpm unstartup` undoes it, and
leaves the apps running too.

- The apps start at login, not at boot. After a reboot nothing runs until the user logs in, and when they log out,
  the apps stop.
- While the Mac sleeps, the apps don't run.
- If `bpm` moves to another folder, run `bpm startup` again. After `bpm update` that isn't necessary.
- For a `BPM_HOME` of your own, set it for `bpm startup` and `bpm unstartup` too. Each has its own job in
  `~/Library/LaunchAgents`.
- For apps in `~/Desktop`, `~/Documents` or `~/Downloads`, macOS may ask whether `bpm` may use that folder. What
  the user has allowed their terminal doesn't count for BPM any more.
- When the user logs out, macOS gives BPM a minute to stop the apps. One with a longer `kill_timeout` may go on
  running after that, until BPM is back.

Without `bpm startup`, and on a Linux without systemd, the apps start again with the first `bpm` command, such as
`bpm list`.

### Known limits

- Some programs can't run as several copies on one port (`bpm start -i 4 --name web node web.js`), because BPM
  can't step in when they open it. On Linux that's most Go programs. On a Mac it's Apple's own, like
  `/usr/bin/python3` and `/usr/bin/ruby`, and some that are signed for a strict mode of macOS. There, BPM says so
  in the app's error log. Node, Bun, Deno, and Python or Ruby from Homebrew work on both, and so does Go on a Mac.
- On a Mac, a program also can't share if one of Apple's other tools starts it, like `make`, by its full path. The
  same goes for a script with `#!/bin/sh` or `#!/bin/zsh` that another script starts, unless that one puts `sh` or
  `zsh` in front of it.
- `bpm reload` replaces copies one at a time. You lose no requests only if the app finishes the ones it has
  when it gets SIGTERM.
- The first `bpm reload` after BPM has crashed, or after `bpm startup` or `bpm unstartup` on a Mac, can cut off a few
  connections on a busy app. The next ones don't.
- Starting at boot needs Linux with systemd. On a Mac, apps start when the user logs in, and not while it sleeps.
- If the power goes out within about half a second of a command, BPM may forget that command. On a busy disk
  that can be a few seconds.
- `bpm logs` shows normal output first and errors after it. To keep them in order, start the app with
  `--log FILE`, which puts both in one file.
- When a log reaches 10 MB, BPM moves it to `api.log.1` and starts a new one. It keeps only one old file, so
  copy what has to be kept.
- From PM2, these are missing: PM2 Plus, its `deploy` over SSH, `serve`, modules and YAML config files. Schedules can't have
  seconds.

Working on BPM itself? Read [AGENTS.md](AGENTS.md).

## License

[MIT](LICENSE)
