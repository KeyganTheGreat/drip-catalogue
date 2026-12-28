# wtmp, in Blood

Who logged in to this Linux machine, when, and from where. This is
[wtmp](https://github.com/carun/wtmp) written again in [Blood](https://blood-lang.org): the
same commands, output and settings file, with a redrawn dashboard.

![The Activity view: a calendar and columns of logins, who is on, what deserves a look, and rankings](docs/activity.png)

It reads the login database kept by [wtmpdb](https://github.com/thkukuk/wtmpdb), with its own
SQLite reader, and never writes to it. Recording goes through the `wtmpdbd` daemon.

## Build

Blood is young and changes quickly. This was written with version 0.0.25.

```
blood pkg fetch    # once: gets the packages it uses
blood build        # makes ./wtmp
blood test
```

## Use

`wtmp` alone opens the dashboard; `wtmp help` lists the commands. In the dashboard:

| Key | What it does |
|---|---|
| `1` to `5` | Activity, Sessions, Timeline, Boots, Users |
| `h` `j` `k` `l`, arrows | move |
| `enter`, `esc` | open what's selected, go back |
| `/` | filter, such as `user:arun from:10.* longer:1h` |
| `t`, `T` | time range, colour theme |
| `ctrl-p` | search every command |
| `?` | all the keys |

The mouse works too. It needs at least 60x16 characters, and follows `NO_COLOR`.
`WTMP_NO_MOTION=1` turns off movement.

![Timeline](docs/timeline.png)

## Checks against the original

```
tests/compare-with-rust.sh ./wtmp RUST_WTMP DATABASE   # every command, format, filter and theme
tests/compare-with-c.sh ./wtmp                         # `last` against the C original
../wtmp/tests/with-c-daemon.sh ./wtmp                  # recording, with the real daemon
```

`../wtmp/tests/demo-db.py FILE` makes a database to try it on, and `tests/shots.py` takes
pictures of the dashboard.
