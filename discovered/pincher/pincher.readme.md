<a href="https://crabhive.com"><img src="art/readme/hero.jpg" width="100%" alt="CRABHIVE presents Pincher, an SVG vectorization tool"></a>

# Pincher

**Turn a picture into an SVG** that stays sharp at any size, with colours you can change. Most pictures take about a tenth of a second on a fast desktop.

Free, open source, and presented by **[CRABHIVE](https://crabhive.com)**. Written in [Blood](https://github.com/anomalyco/blood).

[![CI](https://github.com/40verse/pincher/actions/workflows/ci.yml/badge.svg)](https://github.com/40verse/pincher/actions/workflows/ci.yml)

**[Run it](#run-it)** · **[Pick your settings](#pick-your-settings)** · **[Point your agent at it](#point-your-agent-at-it)** · **[CRABHIVE](#made-by-crabhive)** · **[How fast](#how-fast)** · **[How it works](#how-it-works)**

<img src="art/readme/eye.webp" width="100%" alt="Zooming in on a portrait. The PNG breaks into pixels, the SVG stays sharp, then the orange turns blood red while the eye stays green">

## Run it

```sh
git clone https://github.com/40verse/pincher && cd pincher && sh install.sh
```

Then give it a picture:

```sh
pincher photo.jpg -o photo.svg
```

PNG, JPEG or WebP in. One plain SVG out, with no scripts, fonts or outside links. See-through parts stay see-through, right up to the edge. Everything runs on your machine, and your picture is never uploaded.

**What you need**

- **Linux, a Mac with Apple silicon on macOS 15 or later, or Windows with [WSL](https://learn.microsoft.com/windows/wsl/install).** Every change is built and tested on Linux x86-64, Linux ARM and a Mac.
- **git, curl and Clang 16 or newer.** On Debian or Ubuntu: `sudo apt install git curl clang lld`. On a Mac: `xcode-select --install`

`install.sh` gets the exact version of Blood that Pincher is written for, builds Pincher, and puts the command in `~/.local/bin`. If you already use Blood, your own version stays the default.

## Pick your settings

| Your picture | Try this |
|---|---|
| Photo or painting | `pincher in.jpg -o out.svg` |
| Logo, icon or flat drawing | `pincher in.png -o out.svg --crisp -c 8` |
| Detailed drawing you will zoom into | `pincher in.png -o out.svg --crisp -c 48` |
| Anything that has to be a small file | `pincher in.jpg -o out.svg -c 16 --speck 80 --keep 30` |

<details>
<summary><b>Every option</b></summary>
<br>

| Option | What it does | Default |
|---|---|--:|
| `-o FILE` | where to write the SVG | the picture's name plus `.svg` |
| `-c N` | how many colours to sort into, 1 to 256. With `--crisp`, the most colours the drawing may have | 64 |
| `--size N` | long side to work at, in pixels | 2000 |
| `--speck N` | melt regions smaller than N pixels | 6 |
| `--keep N` | unless they stand out by N (2.3 is just visible) | 8 |
| `--shapes N` | most shapes to draw. See-through parts are not shapes, and a shape with only those around it always stays | 150000 |
| `--crisp` | flat colours and no blends, with one clean line at every edge | off |
| `--time` | say how long each stage took | off |

</details>

<details>
<summary><b>When to use <code>--crisp</code></b></summary>
<br>

By default Pincher stays close to the picture, soft edges and grain included. Close up, those edges show as fine steps. `--crisp` is for drawings, logos and small pictures that you will enlarge. It enlarges a small picture up to four times first, gives every soft pixel to the side it belongs to, and smooths the outlines, so you can go right in.

Every shape gets one flat colour, and the whole drawing never has more colours than `-c` says. So `--crisp -c 8` gives you a logo in at most eight.

It leaves out grain and soft shading, and it takes longer: 1.6 seconds for a 613 by 896 portrait. For a photo, leave it off.

</details>

<details>
<summary><b>Change a colour</b></summary>
<br>

Every shape carries a plain hex colour, so you can edit the SVG in any text editor or drawing app. To move a whole family of shades at once, as in the picture above, there is a small script (it needs [Node](https://nodejs.org)):

```sh
node ad/recolor.mjs in.svg out.svg '#f87911' '#a90c17'
```

The first colour is the one to change. The second is what it becomes. The rest of the picture stays as it was. Black, white and greys have no family of shades, so one of those changes only where it matches exactly.

</details>

## Point your agent at it

Pincher comes with a [skill](skills/pincher/SKILL.md): one page that tells an agent how to install it, which settings suit which picture, and how to check the result.

**Just once.** Paste this to any agent that can run commands:

```text
Turn photo.jpg into an SVG with Pincher. First read
https://github.com/40verse/pincher/blob/main/skills/pincher/SKILL.md
and install Pincher if it is missing. Show me the result next to the original.
```

**For good.** From this folder, copy the skill to where your agent looks for them:

```sh
# Claude Code
mkdir -p ~/.claude/skills && cp -r skills/pincher ~/.claude/skills/

# Codex, and other agents that read ~/.agents/skills
mkdir -p ~/.agents/skills && cp -r skills/pincher ~/.agents/skills/
```

After that, "make this logo an SVG" is enough.

**With nothing to install.** Connect your agent to [CRABHIVE](#made-by-crabhive), which has its own vectorizer built in.

Agents working on Pincher's own code should start with [AGENTS.md](AGENTS.md).

## Made by CRABHIVE

<a href="https://crabhive.com"><img src="art/readme/crabhive.jpg" width="100%" alt="The CRABHIVE crab in red. Presented by CRABHIVE. Open source."></a>

[CRABHIVE](https://crabhive.com) is an editor with agents inside the page, working from a project that remembers what you decided.

**Turning a picture into an SVG is a standard tool there.** Open an image in the Studio and choose Vectorize, or let your agent do it: Claude, Claude Code, Cursor and Codex can all connect to CRABHIVE, trace a picture, recolour it and put it in your document.

Pincher grew out of that tool. It is a new version, written from scratch in Blood to run on its own, at least 20 times faster than the original in [our tests](#how-fast), and free for anyone to use.

**If Pincher is useful to you, the best way to support it is to try CRABHIVE.**

- **[Request beta access](https://crabhive.com/waitlist)**
- **[Connect your agent](https://crabhive.com/connect.html)**, once you have an account. For Claude Code:

  ```sh
  claude mcp add --transport http crabhive https://mcp.crabhive.com/mcp
  ```

## How fast

<img src="art/readme/faster.jpg" width="100%" alt="31 times faster than the original implementation, on the valley picture">

On six of our seven test pictures, Pincher traced at least 31 times faster than our original vectorizer. On the seventh, a small app icon, it was 21 times. That is on 12 threads, and it counts the tracing only.

| Milliseconds, lower is better | Pincher, 12 threads | Pincher, 1 thread | vtracer, default | vtracer, finest | CRABHIVE's own |
|---|--:|--:|--:|--:|--:|
| badge: flat logo shapes | **33.1** | 98.1 | 221 | 221 | 2,044 |
| glow: soft light, tiny dots | **46.7** | 203 | 134 | 157 | 2,336 |
| icon: CRABHIVE's app icon, small | **13.6** | 26.5 | 38.4 | 43.9 | 287 |
| ink: thousands of pen strokes | **44.0** | 220 | 669 | 767 | 2,690 |
| portrait: a generated picture, fine hair | **77.9** | 304 | 3,221 | 4,832 | 2,543 |
| poster: heavy grain, the hardest | **104** | 372 | 5,970 | 6,952 | 3,292 |
| valley: a stand-in for a photo | **123** | 591 | 506 | 14,816 | 3,819 |

Middle time of up to 20 runs, from pixels in memory to finished SVG text. Reading and decoding the picture is not counted for anyone. Pincher and CRABHIVE's tracer were asked for 96 colours. vtracer 1.1.0 ran at its default settings and at its finest.

- **On every core**, Pincher was the fastest on all seven pictures: 2.8 to 57 times faster than vtracer's default, and 21 to 61 times faster than the JavaScript tracer inside CRABHIVE that it grew out of.
- **On one core**, which is all vtracer uses, it is mixed. Pincher won on badge, icon, ink, portrait and poster. It lost to both vtracer settings on glow, and to the default on valley.

Not all of that is Blood. Much of it is doing the work in a better order, and several pixels at a time.

<details>
<summary><b>How close is the drawing?</b> Closer than vtracer's default on all seven pictures</summary>
<br>

To check that the speed doesn't cost accuracy, each SVG was drawn again by a separate program, [resvg](https://github.com/linebender/resvg), and compared with the original. About 2.3 is a difference you can just see.

| Colour error, lower is closer | Pincher | vtracer, default | vtracer, finest | CRABHIVE's own |
|---|--:|--:|--:|--:|
| badge | 0.20 | 0.59 | 0.63 | 0.17 |
| glow | 1.76 | 25.31 | 24.98 | 1.75 |
| icon | 0.60 | 1.24 | 1.28 | 0.51 |
| ink | 2.29 | 4.98 | 5.02 | 2.27 |
| portrait | 5.19 | 9.89 | 8.82 | 5.25 |
| poster | 9.21 | 10.42 | 9.75 | 9.78 |
| valley | 1.28 | 4.86 | 1.09 | 1.40 |

On glow, vtracer keeps almost none of the soft light, so its time there buys a very different picture. On valley, its finest setting gets closer than Pincher and takes 15 seconds to do it.

</details>

<details>
<summary><b>How big is the file?</b> Often bigger than vtracer's default</summary>
<br>

| File size | Pincher | vtracer, default | vtracer, finest | CRABHIVE's own |
|---|--:|--:|--:|--:|
| badge | 13 kB | 15 kB | 14 kB | 965 kB |
| glow | 694 kB | 72 kB | 165 kB | 2.4 MB |
| icon | 60 kB | 41 kB | 54 kB | 512 kB |
| ink | 1.9 MB | 1.5 MB | 1.9 MB | 12.1 MB |
| portrait | 11.6 MB | 2.8 MB | 5.0 MB | 21.0 MB |
| poster | 7.0 MB | 1.3 MB | 9.2 MB | 15.1 MB |
| valley | 4.7 MB | 39 kB | 10.3 MB | 8.8 MB |

vtracer's default makes smaller files on every picture except badge. If size matters most, use it.

</details>

<details>
<summary><b>What about black and white?</b> Potrace wins</summary>
<br>

| 2 colours, whole command | Time | Colour error | File |
|---|--:|--:|--:|
| Potrace 1.16 | **8.1 ms** | **0.39** | **27 kB** |
| Pincher | 42.5 ms | 0.49 | 47 kB |

Potrace wins on all three. Pincher also has to decode a PNG here, while Potrace reads raw pixels, but that does not close the gap.

</details>

<details>
<summary><b>Run the race yourself</b></summary>
<br>

```sh
sh bench/run.sh
```

It gets the test pictures ready, runs every tool and writes the tables. It needs Node 22.2 or later, and Python 3 with pip. The full numbers, with the fastest and slowest runs, are in [bench/results.md](bench/results.md).

They come from one machine, a Ryzen 9 5950X running Linux under Windows with 12 threads. The five drawn pictures were timed on 26 December 2026. We ran them all again a day later, after the latest change to the tracing code: the drawings were identical, Pincher's times on 12 threads moved by about 3% at most, and it was 31.9 to 61.1 times faster than CRABHIVE's tracer. The icon and the portrait were added that day. A second run of the icon gave 20 times instead of 21.

Our own script draws the five, so we added two real ones: CRABHIVE's app icon and the portrait from the top of this page. None of the seven is a photo taken with a camera, so try yours too. CRABHIVE's tracer is not public, so you cannot rerun that column.

</details>

## How it works

1. **See.** Shrink the picture to the working size and convert it to a colour space that matches the eye.
2. **Sort.** Find the best N colours once, then give every pixel its nearest. Soft edge pixels go to the side they belong to, so an edge becomes one line and not a stack of slivers.
3. **Clean.** Join touching pixels of one colour into regions. Specks melt into a neighbour unless they stand out, so an eyelash stays.
4. **Pinch.** Neighbours share one edge, held once. It is placed where the soft pixels say it really is, to a tenth of a pixel. A hard-edged staircase becomes the line it stands for.
5. **Write.** Fit each shared edge with lines and cubic curves, always in the same direction, so both neighbours get the very same curve. Fill each region with one colour or a blend, whichever is truly closer.

The work is split the same way however many cores you have, so the same picture gives the same bytes every time.

## What is tested

The tests run on fourteen pictures. Eleven are drawn by our own script. The other three are CRABHIVE's logo, its app icon and the portrait above.

- **No gaps.** `node bench/seams.mjs drawing.svg` proves that every edge is used exactly once by each neighbour, and that the areas add up to exactly 100% of the picture, see-through parts included.
- **Clean outlines.** `node bench/alpha.mjs` paints see-through drawings at their own size and four times larger, and compares the opacity with the picture's. Nothing may be painted outside the outline.
- **Your picture is safe.** `sh bench/cli.sh` tries to make Pincher write over the picture it was given, by its own name, another path or a link. It refuses each time.
- **Same bytes** on 1, 2 and 12 threads, ten runs each.
- **Bad input.** Cut-off, damaged, empty, one-pixel and 52 megapixel files give a drawing or a clear message, never a crash or a hang.
- **The tests are tested.** `blood test` runs them. The rules were broken on purpose, one at a time, and each time a test failed.

## When to use something else

- **You need the smallest file.** Rich pictures at 96 colours can run to several megabytes. [vtracer](https://github.com/visioncortex/vtracer)'s default is usually smaller.
- **Your picture is pure black and white.** Use [Potrace](https://potrace.sourceforge.net).
- **You want a messy logo cleaned up.** Pincher draws what is in the picture, noise included.
- **Your picture has soft shadows or glass over nothing.** Each pixel is either drawn or see-through, so half see-through parts turn solid or disappear.

## License

The code is [MIT](LICENSE). The CRABHIVE name, the crab and the portrait are not part of that license. They are in this repo, in `bench/real` and `art`, so that anyone can run the tests and remake the ad.

Pincher is not affiliated with Blood or Anomaly.
