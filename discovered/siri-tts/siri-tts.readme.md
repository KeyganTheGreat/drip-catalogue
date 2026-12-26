# siri-tts

Turn text into speech with the voices on your Mac. Save a WAV or CAF file, pipe raw PCM into another program, or call a local HTTP API. Siri voices that support word timings can also tell you where each word starts in the recording.

[Download for Apple silicon](https://github.com/harsh2204/siri-tts/releases/download/0.1.0/siri-tts-0.1.0-arm64.zip) · [CLI guide](docs/cli.md) · [HTTP API and Swift client](docs/http.md) · [Development and testing](docs/development.md)

## Requirements

Use an Apple silicon Mac running macOS 15.6 or later. This build was tested on macOS 27.2.1. The Siri engine uses Apple’s private `SiriTTSService` framework, so compatibility depends on the OS and installed voices. The `av` engine uses Apple’s public speech API.

## Try it

Download the [ZIP and SHA-256 checksum](https://github.com/harsh2204/siri-tts/releases/tag/0.1.0) into the same directory. Open Terminal there and run the following commands.

```sh
shasum -a 256 -c siri-tts-0.1.0-arm64.zip.sha256
unzip siri-tts-0.1.0-arm64.zip
cd siri-tts-0.1.0-arm64
./siri-tts --version
./siri-tts voices
./siri-tts -o hello.wav "Hello from my Mac."
afplay hello.wav
```

Keep `siri-tts` and `libSiriBridge.dylib` together. The ZIP is ad hoc signed and unnotarized. If macOS blocks the download, [build from source](#build-from-source). The prebuilt CLI runs without a compiler, Python or a network service.

## Choose a voice and get word timings

Replace `Nora` with a voice from `./siri-tts voices`. Use a legacy Siri voice for timings. The offsets in `words.json` refer to the original text in UTF-16 units.

```sh
./siri-tts capabilities -v Nora --probe --json
./siri-tts -v Nora -o narration.wav --timings words.json "The train arrives at noon."
```

Omit `-o` for direct playback. To use a system voice when Siri is unavailable, run `./siri-tts --engine av -l en-US -o hello.wav "Hello from my Mac."`

## Work with longer text

```sh
./siri-tts -v Nora -f chapter.txt -o chapter.wav --progress
printf '%s\n' '{"text":"A quiet "}' '{"text":"morning."}' '{"end":true}' |
  ./siri-tts stream -v Nora -o stream.wav
```

The [CLI guide](docs/cli.md) covers stdin, batch jobs, SSML, voice management, raw audio and exit codes. Run `./siri-tts COMMAND --help` for the options on any command.

## Serve speech locally

Run `./siri-tts serve` in one terminal. In another, request a WAV file.

```sh
curl --fail http://127.0.0.1:8080/v1/audio/speech \
  -H 'Content-Type: application/json' \
  -d '{"model":"tts-1","voice":"Nora","input":"The train arrives at noon.","response_format":"wav"}' \
  -o train.wav
```

The server listens on loopback by default. See the [HTTP guide](docs/http.md) for authentication, request limits, all nine routes and the Swift client.

## Build from source

Install [Blood 0.0.22](https://github.com/anomalyco/blood/releases/tag/v0.0.22) on your `PATH` and Apple developer tools with Swift 6.2 or later, Clang and a macOS SDK containing `SiriTTSService`.

```sh
git clone https://github.com/harsh2204/siri-tts.git
cd siri-tts
make
./build/siri-tts doctor --json
make install PREFIX="$HOME/.local"
export PATH="$HOME/.local/bin:$PATH"
siri-tts --version
```

Remove the installation with `make uninstall PREFIX="$HOME/.local"` from the checkout. The [development guide](docs/development.md) explains the Blood CLI, Swift bridge, optional Swift libraries and reproducible comparison tests.

## License and credits

[MIT](LICENSE). This project builds on [Max Romer’s siri-tts-cli](https://github.com/maximilianromer/siri-tts-cli). See the [acknowledgments](ACKNOWLEDGMENTS.md) for upstream contributions and third-party notices. Apple supplies the voices and frameworks separately through macOS.
