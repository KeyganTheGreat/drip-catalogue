<div align="center">

<img src="docs/logo.svg" alt="bloodorrent" width="560">

**A fast BitTorrent client for the terminal, written in [Blood](https://github.com/anomalyco/blood).**

[![CI](https://github.com/DmarshalTU/bloodorrent/actions/workflows/ci.yml/badge.svg)](https://github.com/DmarshalTU/bloodorrent/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-dc2440)](LICENSE)
[![Written in Blood](https://img.shields.io/badge/written%20in-Blood-dc2440)](https://github.com/anomalyco/blood)

<img src="docs/demo.gif" alt="Four torrents downloading in the full-screen view" width="820">

</div>

## Features

- **Several torrents at once** in a full-screen view that uses your terminal's own colours
- **Magnet links and `.torrent` files**, with peers from HTTP and UDP trackers, the DHT and other peers
- **Picks up where it stopped**, including half-finished pieces
- **Choose files**, limit speeds, or download in order to start watching early
- **Checks every piece**, and drops peers that send bad data
- **One program**, with no daemon and no configuration file

## Install

You need Linux on x86-64, Clang 16 or newer, and [Blood](https://github.com/anomalyco/blood#get-started):

```sh
curl -fsSL https://blood-lang.org/install.sh | sh
export PATH="$HOME/.blood/bin:$PATH"

git clone https://github.com/DmarshalTU/bloodorrent && cd bloodorrent
blood pkg fetch
mkdir -p ~/.local/bin && blood build -o ~/.local/bin/bloodorrent
```

## Use

```sh
bloodorrent                                   # open the full-screen view
bloodorrent -o ~/Downloads debian.torrent     # download one torrent
bloodorrent -o ~/Downloads "magnet:?xt=..."   # quote magnet links
```

In the view, paste a magnet link or the path of a `.torrent` file to add it. The list is kept between runs.

| Key | |
|---|---|
| <kbd>a</kbd> | Add a torrent |
| <kbd>space</kbd> | Pause or continue |
| <kbd>enter</kbd> | Choose files |
| <kbd>o</kbd> | Download in order |
| <kbd>s</kbd> | Keep seeding once it's complete |
| <kbd>l</kbd> | Limit speeds |
| <kbd>d</kbd> | Remove from the list; the files stay |
| <kbd>q</kbd> | Quit |

<details>
<summary><b>More for a single torrent</b></summary>

```sh
bloodorrent -l file.torrent                   # list its files, with their numbers
bloodorrent -f 1,3-5 file.torrent             # download only those files
bloodorrent --down 2M --up 500K file.torrent  # limit speeds
bloodorrent --in-order file.torrent           # from start to end
bloodorrent -s file.torrent                   # keep seeding until Ctrl-C
```

`bloodorrent --help` lists everything.

</details>

## Speed

Downloading 2 GiB on one machine, next to [libtorrent](https://libtorrent.org), the engine behind qBittorrent and Deluge:

| Client | From a libtorrent seeder | From a bloodorrent seeder |
|---|---|---|
| **bloodorrent** | **1656 MiB/s** | **2507 MiB/s** |
| libtorrent | 934 MiB/s | 780 MiB/s |

Averages of 3 runs over TCP on a Ryzen 7 7800X3D, with libtorrent 2.1 mostly on its default settings. This compares the clients, not the internet: on real torrents, peers and your connection usually set the pace. To run it yourself with [uv](https://docs.astral.sh/uv/):

```sh
blood build -o bloodorrent && uv run bench/bench.py
```

## How it works

```mermaid
flowchart LR
    T[Trackers] --> S
    D[DHT] --> S
    P[Peers] <--> S[Swarm<br>one thread, epoll]
    S -- full pieces --> W[Workers<br>SHA-1, disk]
    W -- verdicts --> S
    S -- progress --> V[View]
```

Each torrent has one thread that owns all of its connections and state, so nothing in it needs a lock. Hashing and disk writes happen on other threads, so they never hold up the network.

| File in `src/` | |
|---|---|
| `swarm.blood` | The peer loop: connections, requests, uploads |
| `pieces.blood` | Which piece to ask for next, and from whom |
| `wire.blood`, `bencode.blood`, `metainfo.blood` | The protocol and file formats |
| `tracker.blood`, `dht.blood` | Finding peers |
| `storage.blood`, `saved.blood` | Files on disk, and what's kept between runs |
| `session.blood` | One torrent from start to end |
| `view.blood`, `screen.blood` | The full-screen view |

## Develop

```sh
blood check   # types and ownership
blood test    # includes whole downloads over real sockets
```

## Not supported yet

- uTP, encrypted connections, and opening a port on the router (UPnP)
- BitTorrent v2-only torrents
- Answering other nodes' DHT queries

Blood is pre-alpha, and its TLS, which `https://` trackers use, hasn't been audited.

## License

[MIT](LICENSE). The films in the demo are [Blender's open movies](https://studio.blender.org/films/). Please only share what you have the right to.
