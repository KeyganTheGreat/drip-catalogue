# ◆ Pulse

**The web, stripped to the signal.**

Pulse is a **2.5 MB** native terminal web browser written from scratch in [Blood](https://github.com/anomalyco/blood) `0.0.25`. No Chromium. No Electron. No C. No garbage collector. No runtime bloat.

Just a single sharp binary that pulls live HTTPS pages straight into your terminal, parses HTML5 and CSS in pure Blood, keeps network telemetry humming in real time, and lets you surf the whole web without your fingers ever leaving the home row.

```text
╭─ ◆ PULSE 0.3 ───────────────────────────────────────────────────────────────────────────────────────────── [BLOOD] ╮
│  1:Hacker News   [+t]                                                                                  ▁▁▁▁▁▁▁▁▁█  │
│  HTTPS  ▸ https://news.ycombinator.com/                                                   200 OK · 980ms · 5.2 KB  │
╰────────────────────────────────────────────────────────────────────────────────────────────── l edit URL · / find ─╯
╭─ Page ─ Hacker News ─────────────────────────────────────── 778 nodes · 39 css ╮╭─ Net ───────────────────── 980ms ╮
│  Hacker News[1] new[2] | past[3] | comments[4] | ask[5] | show[6] | jobs[7]   █││ LAT  ▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁█ │
│                                                                               ░││ HTTP 200 OK                      │
│  1. OpenSSH 10.7 Released[10] ( openssh.org[11] )                             ░││ DOM     ━━━━━━━━━━━━━━━━ 778     │
│  151 points by hellcow[12] 1 hour ago[13] | 18 comments[14]                   ░││ CSS     ━━━━━━━───────── 39      │
│                                                                               ░││ Links   ━━━━━━━━━━━━━━━━ 166     │
│  2. SomebodyGPT – Humans Replace AI[15] ( somebodygpt.com[16] )               ░││ Bytes   ━─────────────── 5.2 KB  │
│  151 points by djbonka[17] 2 hours ago[18] | 78 comments[19]                  ░││ Ext CSS: 1  Pages: 1             │
╰─────────────────────────────────────────────────────────────────── 0% · 1/154 ─╯╰──────────────────── Tab · Enter ─╯
 [l] URL [j/k] Scroll [Tab] Link [/] Find [b/]] Hist [t/x] Tabs [i] Info [s] Src [c] Theme [?] Help [q] Quit
```

---

## Install

On Apple Silicon macOS:

```bash
brew install ashuwuin/tap/pulse
```

One command. 1.3 MB download. Installed in a second.

---

## Take It for a Spin

```bash
pulse                                    # boot into about:home
pulse https://news.ycombinator.com/      # live HTTPS, links numbered and ready
pulse https://example.com/               # fast, clean, zero distractions
pulse --theme tokyo about:demo           # see the HTML5 + CSS engine flex
pulse --dump --plain https://example.com/ # snapshot any page straight to stdout
```

Type a domain (`example.com`), a full URL (`https://...`), a local server (`localhost:8080`), or plain words (automatically searches via DuckDuckGo Lite).

---

## Why Pulse Feels Different

- **Built like an instrument panel.** Every page renders inside crisp, rounded 24-bit TrueColor panes with live HTTP status readouts, Braille activity spinners, proportional DOM/CSS/Link/Payload meters, a live latency sparkline (`▁▂▃▄▅▆▇█`), and a scrollbar thumb that tracks where you are on the page.
- **Hands never leave the keyboard.** Every hyperlink gets a compact number (`[1]`, `[2]`, `[3]`) mirrored in the right-hand Links panel. Hit `Tab` to glide between links, `Enter` to jump, `/` to slice through a page, and `1`–`9` to flip between tabs. Mouse wheel works too.
- **Never freezes mid-load.** Networking runs on a dedicated background worker thread woken through a native terminal wake channel. Your screen stays fluid while TLS 1.3, redirects, external stylesheets, and decompression finish—and drops back to 0% idle CPU the instant it's done.
- **Untrusted web text stays caged.** Page content passes through `terminal.sanitize` before hitting your screen, blocking malicious escape sequences, clipboard hijacks, and BiDi tricks.
- **Five mood rings built in.** Tap `c` anytime (or pass `--theme`) to snap between:
  - `blood` — obsidian slate with crimson, cyan, emerald, amber, and violet panes
  - `dracula` — high-contrast midnight neon
  - `tokyo` — cool indigo city lights
  - `gruvbox` — warm retro amber terminal
  - `nord` — frosted arctic calm
- **Small enough to live anywhere.** Over SSH, inside `tmux`, in Ghostty, Kitty, iTerm2, Alacritty, or macOS Terminal—no GPU or window server required.

---

## Built-In Pages

| Address | What's inside |
| :--- | :--- |
| `about:home` | Start deck with quick-launch links, recent history, and engine snapshot |
| `about:demo` | Live HTML5 & CSS cascade showcase (specificity, entities, lists, tables, code blocks) |
| `about:engine` | Architecture map and capability isolation breakdown |
| `about:bookmarks` | Your saved pages for the session |
| `about:history` | Chronological trail of everything you've visited |

---

## Under the Hood

Every stage of the pipeline is pure, modular Blood with strict capability boundaries—the parser, cascade, layout, and state machine carry **zero** `needs` side effects.

```text
Address / Link
     │
     ▼
url.blood          RFC 3986 parser, dot-segment normalizer, relative resolver
     │
     ▼
net.blood          HTTP/1.1, HTTP/2, TLS 1.3, redirects, external CSS, gzip/deflate/zstd
     │
     ▼
html.blood         Tokenizer, named/numeric entity decoder, implicit closes, flat arena DOM
     │
     ▼
css.blood          Selectors, specificity cascade, inline overrides, var(), gradients, font shorthand
     │
     ▼
render.blood       Typed DocBlock / InlineRun tree with nested layout-table unwrapping
     │
     ▼
layout_term.blood  Word wrapping, ANSI sanitization, numbered links, tables, code frames
     │
     ▼
tui_view.blood     24-bit TrueColor panes, sparklines, meters, modals, overlays (pkg/tui)
```

---

## Flight Controls

| Keys | Action |
| :--- | :--- |
| `l` / `o` / `Ctrl+L` | Edit address bar or run a search query |
| `j` / `k`, `↑` / `↓` | Scroll one line |
| `d` / `u`, `Space` / `PgDn` / `PgUp` | Scroll half / full page |
| `g` / `Home`, `G` / `End` | Jump to top / bottom |
| `Tab` / `Shift+Tab`, `Enter` | Highlight and open numbered links `[1]`..`[N]` |
| `/`, `n` / `N` | Find in page, jump next / previous match |
| `b` / `[` / `Backspace`, `f` / `]` | History back / forward |
| `t` / `x` / `1`–`9` | New tab / close tab / switch tab |
| `r` · `H` · `h` · `m` · `B` | Reload · Home · History · Bookmarks · Toggle bookmark |
| `i` · `s` · `c` · `?` | Telemetry sidebar · View source · Cycle theme · Help overlay |
| `q` / `Ctrl+C` | Quit cleanly and restore your terminal |

---

## CLI Flags

```text
--theme NAME     blood | dracula | tokyo | gruvbox | nord
--no-sidebar     start with telemetry & links sidebar collapsed
--source         open straight into line-numbered view source
--find TEXT      open with a search term highlighted
--dump           render one 24-bit ANSI frame to stdout and exit
--plain          with --dump, emit plain UTF-8 without escape codes
--cols N         column width for --dump (default: 120)
--rows N         row height for --dump (default: 34)
-V, --version    print version
-h, --help       print help
```

---

## Build from Source

Requires [Blood](https://blood-lang.org) `0.0.25`:

```bash
git clone https://github.com/ashuwuin/pulse.git
cd pulse
blood pkg lock --frozen
blood test
blood lint
blood build -o pulse
```

---

## Honest Caveats

Blood `0.0.25` and its bundled `pkg/tls` / `std.crypto` are pre-alpha and unaudited. Pulse intentionally does **not** run JavaScript or implement full browser origin sandboxing. Use it to read, explore, inspect, and enjoy a blisteringly fast terminal web—not for banking or sensitive logins.

---

## License

MIT — see [LICENSE](LICENSE).
