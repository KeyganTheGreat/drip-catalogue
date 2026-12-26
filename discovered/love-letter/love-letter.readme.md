# A love letter, written in Blood

[![A love letter in dripping red handwriting beside a glossy heart](site/card.png)](https://0xrnp.github.io/love-letter/)

**[Open it](https://0xrnp.github.io/love-letter/)**, type a name, tap the heart, and turn your sound on. Move through the blood to stir it, click to splash it, hold to pull it. It always finds its way back into words.

To send one, press "copy link". The name is in the part of the link after `#`, which browsers do not send to the server.

## How it works

It is written in [Blood](https://blood-lang.org), a very young systems language, and compiles to one WebAssembly file of about 44 KB after gzip. There are no images, fonts, audio files or shaders in it.

| File | What it does |
|---|---|
| `letter.blood` | The words, and where they go on a sheet of any shape |
| `hand.blood` | Turns words into the path of a pen, and picks which letters drip |
| `fluid.blood` | Moves about 5,000 drops: splashing, pulling, and the way home |
| `page.blood` | Lights the blood and draws every pixel, on the CPU |
| `sound.blood` | Makes the heartbeat, pen, splashes and drips from sines and noise |
| `web.blood`, `main.blood` | The browser and the desktop window |

A browser can only start WebAssembly from a script, so `site/index.html` has a little JavaScript that passes in the pointer and the clock, and puts the pixels and sound out.

## Build it

You need [Blood 0.0.22](https://github.com/anomalyco/blood/releases/tag/v0.0.22). The website also needs a `clang` that can target `wasm32`, and `wasm-ld` from LLVM or a Rust toolchain. Blood changes quickly, so other versions may not work.

```sh
blood test
./build-site.sh                                  # writes site/letter.wasm
python3 -m http.server 8000 --directory site     # then open http://localhost:8000

blood build love_letter.main -o love-letter      # the desktop window, without sound
./love-letter "their name"
./love-letter "their name" --png letter.png
```

One of the tests is called "my love for you never decreases". It passes.

## Credits

The handwriting is the Hershey Fonts, originally created by Dr. A. V. Hershey while working at the U. S. National Bureau of Standards. The format of the font data was originally created by James Hurt, Cognition, Inc., 900 Technology Park Drive, Billerica, MA 01821. The data in `glyphs.blood` keeps [its own terms](https://github.com/kamalmostafa/hershey-fonts/blob/master/hershey-fonts/hershey.txt).

The colours and the splash and pull controls are inspired by blood-lang.org. This project is not affiliated with Blood or Anomaly.

The rest of the code is under the [MIT licence](LICENSE).
