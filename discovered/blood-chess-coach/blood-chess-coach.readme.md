<p align="center"><a href="https://handsleyd.github.io/blood-chess-coach/"><img src="docs/banner.png" alt="Blood Chess: a chess game that explains every move you make, and stops you after a bad one." width="100%"></a></p>

<p align="center">
<a href="https://handsleyd.github.io/blood-chess-coach/"><img src="https://img.shields.io/badge/play_now-dc1f3a?style=for-the-badge" alt="Play now"></a>
<a href="https://github.com/HandsleyD/blood-chess-coach/actions/workflows/tests.yml"><img src="https://img.shields.io/github/actions/workflow/status/HandsleyD/blood-chess-coach/tests.yml?branch=main&style=for-the-badge&label=tests&labelColor=1b1113&color=a62a40" alt="Test results"></a>
<a href="https://github.com/anomalyco/blood"><img src="https://img.shields.io/badge/written_in-Blood-a62a40?style=for-the-badge&labelColor=1b1113" alt="Written in Blood"></a>
<a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-a62a40?style=for-the-badge&labelColor=1b1113" alt="MIT licence"></a>
</p>

Blood Chess is a free chess game for learning. It comments on every move you make. After a bad one it stops, explains the
problem and offers to take the move back.

**[Play it in your browser](https://handsleyd.github.io/blood-chess-coach/)**. There's nothing to install and no account, and it works offline.

<table>
<tr>
<td width="25%"><img src="docs/coach.png" alt="The coach explains a blunder: Black can take the knight that just moved."></td>
<td width="25%"><img src="docs/openings.png" alt="The opening guide shows the next move of the Italian Game and the reason for it."></td>
<td width="25%"><img src="docs/puzzles.png" alt="A puzzle: checkmate in two moves, with a hint."></td>
<td width="25%"><img src="docs/endgames.png" alt="An endgame lesson: checkmate with a queen."></td>
</tr>
<tr><td align="center"><b>Coach</b></td><td align="center"><b>Openings</b></td><td align="center"><b>Puzzles</b></td><td align="center"><b>Endgames</b></td></tr>
</table>

## What it does

- **Coaches every move.** Each verdict comes with a reason that was checked on the board, such as a loose piece, a fork or a pin.
- **Teaches 60 openings and 96 branches**, with the reason for every move. The computer varies its replies, and picks lines you haven't learned yet.
- **Plays at four levels**, from Easy to Expert.
- **Reviews your games** with a graph of who was ahead, the key moments and better moves. You can try again from any point.
- **Brings your mistakes back as puzzles** after a day and then three days, until you've got each one right three times.
- **Sets 300 puzzles**: checkmate in one, two or three, and winning material. Stockfish checked that each has one best answer.
- **Teaches 11 endgames** against perfect defence. Blood works out each ending completely, so the move counts are exact.
- **Keeps your progress yours.** It stays in your browser, and you can save it to a file to back it up or move it to another device.

### Install it

On an iPhone, open the site in Safari and choose Share, then Add to Home Screen. On Android and in desktop Chrome, use
Install in the browser's menu. New versions download in the background and appear the next time you open it.

## How it judges a move

The engine looks at least 6 half-moves ahead, and up to 12 in simple positions. It goes further still where there are
captures and checks. The values it gives pieces and squares were fitted to Stockfish's opinion of 92,000 positions. It compares your move with the
best one it found. Losing about 1.5 pawns or more is a mistake, and 2.5 or more is a blunder. Both pause the game.

Reasons are checked on the board: pieces that can be won, forks, pins, threats, protection, open lines and checkmates.
Before calling a move bad, the coach looks one step deeper to confirm it. When none of those reasons fits a slip, it looks deeper too, then follows the likely line and says what is lost.
Small losses are worded as "may". If there is still no clear reason, it says so.

It isn't always right. On the 240 test positions, graded by Stockfish 16, it paused on 54 of 58 moves that lost 2.5
pawns or more, and on 4 of 102 that were fine. Quiet long-term plans are beyond it.

## Written in Blood

The rules, the engine, the coach and the endgame solver are all written in [Blood](https://github.com/anomalyco/blood),
Anomaly's systems language, and compiled to WebAssembly for the page. The page itself is plain HTML, CSS and JavaScript
without a framework. The whole thing is about 240 KB to download, fonts included.

<details>
<summary><b>Play in the terminal</b></summary>

You need Blood 0.0.25 and Clang 16 or newer. On macOS or Linux, see
[Blood's install steps](https://github.com/anomalyco/blood#get-started).

```sh
blood build app.main -o ./blood-chess
./blood-chess
```

| Option | Meaning |
|---|---|
| `--black` | Play Black |
| `--level 1` to `4` | How strong the computer is (default 2) |
| `--fen "POSITION"` | Start from a position in FEN |

Type moves as `e4`, `Nf3`, `O-O` or `g1f3`. The other commands are `hint`, `back`, `moves`, `board`, `help` and `quit`.

</details>

<details>
<summary><b>Build and change it</b></summary>

`web/index.html` works straight from disk. After changing the Blood code, run `./build-web.sh` to rebuild
`web/coach-wasm.js`. That needs `wasm-ld`, which comes with LLVM's `lld`. Pushing to `main` updates the live site.

| File | Purpose |
|---|---|
| `src/chess.blood` | Rules, legal moves, FEN and move notation |
| `src/engine.blood` | Scores positions and picks the computer's moves |
| `src/scores.blood` | What each piece is worth on each square |
| `src/coach.blood` | Rates and explains moves |
| `src/endgame.blood` | Works out simple endings completely |
| `src/game.blood` | A game as text in, text out |
| `src/main.blood` | The terminal program |
| `src/web.blood` | What the browser can ask the coach |
| `web/index.html` | The browser board |
| `web/sw.js`, `web/manifest.json` | Offline use and installing |
| `web/puzzles.js` | The puzzles |
| `web/openings.js` | The openings and their explanations |
| `web/endgames.js` | The endgame lessons |
| `web/backup.js` | Saving progress to a file, and checking files that come back |
| `test.sh`, `test/` | All the tests, described below |

</details>

<details>
<summary><b>Run the tests</b></summary>

`./test.sh` runs everything in under a minute. It needs Blood, Node, and Playwright with Chromium.

| Test | What it checks |
|---|---|
| `blood test --release` | The rules, against [published move counts](https://www.chessprogramming.org/Perft_Results), and the advice |
| `node test/lessons.mjs` | Every puzzle and opening is legal and complete, and every endgame lesson works out as it says |
| `node test/accuracy.mjs` | Verdicts against Stockfish's grades in `test/positions.json`. Add `--list` to see the ones it gets wrong |
| `node test/offline.mjs` | The site without a connection, and updating to a new version |
| `node test/ui.mjs` | The page: moves, drags, keyboard, phone, layout, openings, endgames, review, practice, puzzles, backups and saved games |
| `node test/speed.mjs` | How long the engine takes. Run it with nothing else running |
| `node test/fluid.mjs` | How fast the page responds and how smoothly it moves. Run it on its own too |

The time limits suit an ordinary computer, so a slow one may miss them. `test/make-positions.py` makes a new set of
graded positions, `test/make-puzzles.py` makes new puzzles, and `test/make-scores.py` fits the piece values.
All three need Stockfish.

</details>

## Licence

The code is under the [MIT licence](LICENSE). The fonts have [their own open licence](web/fonts/LICENSE.txt). The drop, the
red and the rough marker style nod to the Blood language, but the artwork is this project's own, and the project isn't
affiliated with Blood's makers.
