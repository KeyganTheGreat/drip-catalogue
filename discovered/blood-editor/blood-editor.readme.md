# vein

A small native text editor for big files, written in [Blood](https://blood-lang.org) 0.0.25, and `cells`, a particle demo.

```sh
export PATH="$HOME/.blood/bin:$PATH"   # fish: fish_add_path ~/.blood/bin
blood build                            # ./vein
blood build vein.cells.main -o cells   # ./cells
./vein FILE [--proportional]
./cells
```

| Key | Does |
| --- | --- |
| Cmd O, Cmd S | open, save |
| Cmd F, Enter, Cmd G, Escape | find, next, next, close |
| Cmd T | monospace or proportional font |
| Cmd +, Cmd - | font size |
| Cmd E | sparks while typing on or off |
| Cmd Z, Cmd Shift Z, Cmd C, X, V, A | as usual |

In `cells`: up and down change the count, pressing the mouse attracts.

## How it works

- `buffer.blood`: the text in chunks of 16 to 32 KB, with the number of newlines of each
- `editor.blood`: caret, selection, undo, without a window
- `face.blood`: widths and kerning pairs, measured once, for the x of a character and the character at an x
- `glide.blood`: springs as a formula of time, for scrolling and the caret
- `paint.blood`: draws only the visible lines
- `app.blood`: what an input does, `main.blood`: the window, files and the clipboard

Not there: soft wrap, vim keys, comments over several lines, right-to-left text, a warning for unsaved changes on quit.

## Measure

```sh
./vein FILE --bench --headless-render out.png --frames 100000
./cells --bench --headless-render out.png --frames 100000
python3 scripts/time_builds.py
```
