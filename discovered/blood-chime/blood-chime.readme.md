# Blood Chime

[![An engraved eye gives the cursor a sideways glance after three taps. The cursor strums glowing strings and fifteen red beads land together.](docs/demo.gif)](docs/demo.mp4)

**A haunted music box written in [Blood](https://github.com/anomalyco/blood).**

[Play Blood Chime](https://bloodchime.christianrotzoll.com/) · [Watch with sound · 12 seconds](docs/demo.mp4)

Tap the eye to start, then drag up or down across the strings to play along. Tap the eye three times in four seconds and watch where it looks.

## Play

Fifteen beads travel at different speeds. Each one rings a bell when it hits the rail. After ten seconds they split between the two sides. After twenty they all land on the left together. Listen for the heartbeat.

| Action | Control |
| --- | --- |
| Play or pause | Space or tap the eye |
| Switch between Vespers, Crypt and Glass | S |
| Change speed | T |
| Mute | M |
| Restart | 0 |
| Step through the score | ← and → |
| Play live notes in the browser | Tap a string or sweep vertically across several |
| Scrub in the browser | Drag sideways |

In the browser, open the voice menu to change the sound, tempo or volume. Keys 1 through 8 toggle individual visual effects. Reload to restore them. On Mac, clicking the engraving toggles playback and clicking the voice name cycles through the voices. The Mac app focuses on playback. Strumming and drag seeking are browser features.

## How it works

The outer bead makes four round trips per loop and the innermost makes eighteen. [The score](engine/score.blood) schedules all 330 impacts to the nearest sample at 48 kHz. Each glass bell has six damped partials. The mix adds dry taps, stereo reflections and a double pulse. Bell tails wrap across the loop boundary.

[Blood draws the engraving](engine/ink.blood) and [computes the motion](engine/motion.blood) of the beads, trailing arcs, sparks and eyelid from the audio playhead. Dropped frames never slow the music.

- **Browser** — Blood compiles to WebAssembly. A worker renders three scores. The foreground instance renders live notes, tests which arc the pointer hit and blends four pixels at a time with SIMD. JavaScript handles gestures, Web Audio and presenting the pixels.
- **Mac** — [Blood UI](native/src/app.blood) handles the window, controls and texture presentation. A [Metal bridge](native/metal.m) sends the motion data to a [compute shader](native/engraving.metal). The same software renderer as the browser is available as a fallback. An [AVFoundation bridge](native/output.m) plays the audio.

## Run locally

Open the included `index.html` in a recent browser. The file works offline. You can also run `node serve.mjs` with Node 24 or newer and visit [localhost](http://127.0.0.1:5184/).

To rebuild the page with the checked-in [WebAssembly module](web/chime.wasm) and run the tests, use the following commands.

```sh
npm ci
npm run build
npm test
npx playwright install --only-shell chromium webkit
npm run test:browser
```

The tests check the stereo samples, strike timing, rendered frames, controls, compressed HTML and sharing assets. The browser suite uses Chromium and a mobile WebKit viewport.

### Rebuild the engine

Use Blood 0.0.23 with LLVM and LLD 22 on your PATH. The build script also checks the Homebrew locations on Apple Silicon.

```sh
blood pkg fetch
blood check .
blood test .
./build.sh
npm test
```

After editing the Blood engine, commit the rebuilt `web/chime.wasm` and `index.html` with the source. The static site build needs only Node.

### Build the Mac app

With the locked Blood packages and Xcode Command Line Tools installed on macOS, run these commands from the repository root.

```sh
./scripts/bundle.sh
CHIME_VERIFY_GPU=1 target/nocturne
open "target/Blood Chime.app"
```

The verification run compares 40 Metal frames with the software renderer. Set `CHIME_CPU=1` to use software drawing. The bundle is signed locally for development.

## Remake the demo

The [film](scripts/launch/perform.cjs) choreographs taps and strums with the actual renderer. The camera, cursor and mix are arranged for the cut. With npm dependencies installed, run `node scripts/launch/perform.cjs` on macOS with FFmpeg and Impact available. It writes the demo, poster and PCM master to `target/launch/`. Add `--stills` for the storyboard.

After replacing `docs/demo.mp4`, run `sh scripts/launch/gif.sh` with FFmpeg and Gifsicle installed to refresh the looping README preview.

Run `node scripts/launch/social.cjs` to render the [sharing image](web/public/social.jpg) from the engraving and a slice of Vespers. The same script builds the ICO and Apple touch icon from the SVG. Run `npm run build` afterward.

## Hosting

Serve `dist/` on a static host. The site includes just the standalone page, icons and sharing image. On Cloudflare, run `npm run build && npm test`, then `npm run deploy -- --dry-run` to review the upload. For a fork, change the Worker name and domain in [cloudflare.config.ts](cloudflare.config.ts) and the canonical and social URLs in [the page](web/page.html) and [tests](test.mjs).

## Credits and license

[MIT](LICENSE) © 2026 Christian Rotzoll. See the [runtime notices](THIRD_PARTY_NOTICES.txt). The taps and clicks come from [Anomaly’s Blood website](https://github.com/anomalyco/blood/tree/a750efa75aa87f02aeb7d52b3772e3a576e198c6/site) under its [MIT license](sounds/LICENSE). To regenerate the sample bank, run `node sounds/render.mjs` with Chrome and Playwright installed. The browser embeds a subset of OpenMono under the [SIL Open Font License](web/OpenMono-OFL.txt).
