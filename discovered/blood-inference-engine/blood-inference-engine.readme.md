<img src="assets/icon.svg" width="64" height="64" alt="">

# blood-inference-engine

`bie` runs voice models on a CPU: it writes down what you say, thinks of an answer and says it out loud. It is written in
[Blood](https://blood-lang.org), from the matrix kernels to the server, and uses no C, no PyTorch, no llama.cpp and no
other ML library.

- **Hears** with Qwen3-ASR, in 30 languages, or many times faster with [Parakeet](#parakeet) or [Phonon-2.5](#phonon) in 25 languages, or [SpeedASR](#speedasr), in
  English only. Also with [TinyASR](#tinyasr), in 75 languages, [Cohere Transcribe 2](#cohere-transcribe), in 14, and [Whisper](#whisper), in 99. WAV, FLAC and MP3 files of any length up to 20 minutes, text as it is recognized. SpeedASR and TinyASR also write
  [while you talk](#speedasr).
- **Speaks** with Qwen3-TTS, in ten languages, or many times faster with [KittenTTS 2](#kitten-voices), in English, Spanish,
  French, Italian, German and Brazilian Portuguese, or [Kokoro](#kokoro), in the same ones except German. The sound comes as it is made.
- **Chats** with Qwen2.5, Qwen3, Qwen3.5, Gemma 4, Llama 3.2 and SmolLM2 language models.
- Serves all three from one process with OpenAI's API, so the `openai` Python package works with it.
- Runs several requests at once. Each gives the same result as it would alone, on any CPU and thread count.
- **Keeps serving.** `bie serve` runs under a small keeper process, which starts the server again if it ever ends by itself
  ([how](docs/production.md)).
- Reads GGUF files with Q8_0, Q4_0, Q4_1, Q5_0, Q4_K, Q5_K, Q6_K, F16, BF16 and F32 weights.

On the same machine and with the same Qwen files it speaks 1.7 to 4.5 times as fast as qwentts.cpp, and transcribes 1.1 to 1.6 times as fast as
llama.cpp. The small models run far faster still: two minutes of English are written down in about a quarter of a second on 8 vCPUs ([benchmarks](#benchmarks)). It is young software. Read [Limits](#limits) before you depend on it.

```console
$ bie speak qwen-talker-0.6b-customvoice-Q8_0.gguf --codec qwen-tokenizer-12hz-Q8_0.gguf -o hello.wav \
    "Hello! I am a computer, and I can talk now."
3.5 s of speech in 3.6 s (1.0 times real time)
$ bie transcribe Qwen3-ASR-0.6B-Q8_0.gguf hello.wav --mmproj mmproj-Qwen3-ASR-0.6B-Q8_0.gguf
Hello, I am a computer and I can talk now.
English. 3.5 s of sound in 0.5 s (7.2 times real time), first text after 137.6 ms
```

This is real output from a virtual machine with 8 vCPUs (AMD EPYC). Your times will differ, and a server that is already
running is faster, because its models are warm.

## Install

### Download

One archive holds builds for x86-64 with AVX2, x86-64 with AVX-512 VNNI, and arm64 with dot-product instructions. `bie`
starts the one that suits your CPU. They are static, so they run on any 64-bit Linux.

```bash
curl -fLO https://github.com/Conifer-Development/blood-inference-engine/releases/download/v0.5.0/bie-0.5.0-linux.tar.gz
curl -fLO https://github.com/Conifer-Development/blood-inference-engine/releases/download/v0.5.0/bie-0.5.0-linux.tar.gz.sha256
sha256sum -c bie-0.5.0-linux.tar.gz.sha256
tar xzf bie-0.5.0-linux.tar.gz
bie-0.5.0-linux/install.sh          # into ~/.local, or name another directory
```

Then [get the voice models](#voice).

### Build from source

You need 64-bit Linux and about 2.5 GB of disk. These steps start from a bare Ubuntu 24.04 with `sudo`.

**1. Install Clang, LLD and Blood 0.0.23.** Blood compiles through Clang, version 16 or newer.

```bash
sudo apt-get update
sudo apt-get install -y clang lld curl git
curl -fsSLO https://raw.githubusercontent.com/anomalyco/blood/v0.0.23/tools/install/install.sh
sh install.sh --version 0.0.23
export PATH="$HOME/.blood/bin:$PATH"
```

Add the last line to your `~/.profile` to keep it.

**2. Get the source and build it.**

```bash
git clone https://github.com/Conifer-Development/blood-inference-engine
cd blood-inference-engine
blood pkg fetch
BLOOD_CPU=native blood build --release --lto full -o bie
```

The last command takes a few minutes, 2.4 on 4 vCPUs, and prints nothing until it is done.

The examples below say `bie`. For this build, write `./bie`, or copy it to a directory on your `PATH`. Run them all from one
directory: the models are downloaded into the current one, and the commands look for them there.

### Build flags

Both flags in step 2 affect speed, not the output.

- **`BLOOD_CPU=native`** builds for the CPU you are on. Without it, Blood targets any x86-64 CPU with AVX2 and
  can't use AVX-512 VNNI, whose instructions do the 8-bit products that most of the work consists of. A native
  binary may crash on another CPU, so leave the variable out for a binary you want to copy to other machines.
  For a CPU without AVX2, use `BLOOD_CPU=generic`.
- **`--lto full`** optimizes the whole program at once. Without it, small functions in the inner loops stay as
  calls, which slows down generation.

[docs/benchmarks.md](docs/benchmarks.md#build-flags) has measurements of both.

## Voice

A Qwen voice model comes in two files. These four are 2.3 GB together:

```bash
asr=https://huggingface.co/ggml-org/Qwen3-ASR-0.6B-GGUF/resolve/main
tts=https://huggingface.co/Serveurperso/Qwen3-TTS-GGUF/resolve/main
curl -fL --remote-name-all \
  $asr/Qwen3-ASR-0.6B-Q8_0.gguf $asr/mmproj-Qwen3-ASR-0.6B-Q8_0.gguf \
  $tts/qwen-talker-0.6b-customvoice-Q8_0.gguf $tts/qwen-tokenizer-12hz-Q8_0.gguf
```

**Speak** into a file with `-o hello.wav`, or straight into a player. `aplay` plays and `arecord` records. On Ubuntu both come with
`sudo apt-get install alsa-utils`. A machine without a sound device, such as most servers, needs `-o`.

```bash
bie speak qwen-talker-0.6b-customvoice-Q8_0.gguf --codec qwen-tokenizer-12hz-Q8_0.gguf \
  --voice aiden "The meeting starts in five minutes." | aplay
```

The voices are `serena`, `vivian`, `uncle_fu`, `ryan`, `aiden`, `ono_anna`, `sohee`, `eric` and `dylan`. They speak ten
languages, and find out by themselves which one a text is in, though `--language` is safer for a short text.
For Qwen voices, `bie` writes out numbers in English, Spanish, Italian, Portuguese, French and German before speaking.
Without `--language`, it leaves digits alone when the words around them give too few clues.
A Qwen voice sometimes babbles or drops words, so listen before you publish; another `--seed` gives another reading.
Without `--voice`, `aiden` speaks. In English, recognizers got about half as many words wrong with that voice as with `serena`, the default up to version 0.3.0.
In a small test in the nine other languages, four sentences each, it did as well or better in eight, and about the same in Japanese.

`qwen-talker-1.7b-customvoice-Q8_0.gguf` from the same place also takes directions, such as `--instructions "Slowly and
sadly."`, at about half the speed. `bie` can't copy a voice from a recording.

### Kitten voices

[KittenTTS 2](https://huggingface.co/KittenML/kitten-tts-2-pico) by KittenML is far smaller and many times faster than Qwen3-TTS. A
model is a folder:

```bash
kitten=https://huggingface.co/KittenML/kitten-tts-2-pico/resolve/main
for f in config.json vocab.json voices_en.npz kitten_tts_2_pico_en.safetensors \
  g2p/cmu_misaki_us.json g2p/g2p_bart_en_us/config.json g2p/g2p_bart_en_us/model.safetensors; do
  curl -fL --create-dirs -o kitten-tts-2-pico/$f $kitten/$f
done
bie speak kitten-tts-2-pico "The meeting starts in five minutes." | aplay
bie serve --tts kitten-tts-2-pico
```

For Nano, write `nano` instead of `pico` everywhere. `bie serve` keeps running until you press Ctrl-C. For a second server at the same time, add
`--port 8081`.

Spanish (`es`), French (`fr`), Italian (`it`), German (`de`) and Brazilian Portuguese (`pt`) need two more files each, in the same folder. That is 31 MB a language for Pico
and 70 MB for Nano. This gets all five for Pico:

```bash
for l in es fr it de pt; do
  for f in voices_$l.npz kitten_tts_2_pico_$l.safetensors; do curl -fL -o kitten-tts-2-pico/$f $kitten/$f; done
done
bie speak kitten-tts-2-pico --language es "La reunión empieza en cinco minutos." | aplay
bie inspect kitten-tts-2-pico
```

`bie inspect` lists the languages in a folder and their voices.

| | Kitten Pico | Kitten Nano | Qwen3-TTS 0.6B |
|---|---|---|---|
| Speech made in one second, 1 client | 81 s | 45 s | 1.7 s |
| The same with `--fast-voice` | 110 s | 80 s | |
| 16 clients | 195 s | 72 s | 7.4 s |
| The same with `--fast-voice` | 359 s | 150 s | |
| First sound, 1 client | 24 ms | 55 ms | 54 ms |
| The same with `--fast-voice` | 18 ms | 31 ms | |
| First sound, 16 clients | 0.16 s | 0.54 s | 0.17 s |
| The same with `--fast-voice` | 0.08 s | 0.26 s | |
| Peak memory, 1 and 16 clients | 69 and 123 MiB | 141 and 152 MiB | 949 and 1,569 MiB |
| Files | 38 MB | 80 MB | 1.3 GB |
| English voices | `eleanor`, `edith`, `otis`, `frank` | `eleanor`, `martha`, `serena`, `iris`, `grace`, `edith`, `otis`, `vincent`, `max`, `danny` | nine |
| Languages | English, Spanish, French, Italian, German, Brazilian Portuguese | the same | ten |

These are medians over HTTP on a virtual machine with 8 vCPUs (AMD EPYC), with sentences of about 3 seconds
([how to repeat it](docs/benchmarks.md#kitten-voices)). Long texts keep Pico's memory under 200 MB too.

- Take **Nano** if you can: it sounds better, and it has more voices. Take **Pico** for many listeners or a small computer.
- Without `--voice`, Nano speaks as `iris` and Pico as `edith`.
- The models' voices differ by up to 13 dB in loudness, and some distort. `bie` turns each one up or down by a fixed amount, so that they
  are about equally loud ([measurements](src/kitten/MEASUREMENTS.md#loudness-of-the-voices)). `--own-loudness` leaves them as they are.
- Take **Qwen3-TTS** for other languages, or for directions on how to speak.
- Each voice speaks one language. Name the language, the voice, or both: `--voice sofia` is enough for Spanish. Without either, `bie` speaks
  English, whatever the text is in.
- **No native speaker has listened to Spanish, French, Italian, German or Portuguese yet.** We had 300 sentences in each language read by one Pico voice and
  written down by two recognizers. They got 2.9% and 4.7% of the words wrong in Spanish, 2.9% and 9.0% in Italian, 2.3% and 3.0% in
  Portuguese, 6.6% and 6.4% in German, and 6.7% and 8.5% in French. That is close to the model's own way of reading, a little worse in German, and says little about how natural it sounds.
  [How we measured, and what goes wrong](src/phon/LANGUAGES.md).
- A server loads a language when somebody first asks for it. That request took 0.04 s longer with Pico and 0.09 s with Nano. Each language
  then takes 30 to 39 MB of memory with Pico, and 66 to 79 MB with Nano.
- The voices are presets. They can't copy anyone's voice.
- `--fast-voice` uses 8-bit weights. The sound differs a little, and recognizers got as many words wrong as before
  ([measurements](src/kitten/MEASUREMENTS.md#8-bit-filters)). Nobody has compared the two blind yet, so it is off by default.
- `--speed` goes from 0.25 to 4. The same text always gives the same sound, so there is no seed.
- Long texts are cut between sentences, and a long first sentence at a comma, so that the first sound comes soon.

The models are under the Apache 2.0 licence. They aren't part of `bie`.

### Kokoro

[Kokoro-82M](https://huggingface.co/hexgrad/Kokoro-82M) speaks American and British English, Spanish, French, Italian and Brazilian Portuguese. It is
slower than Kitten and has more voices, 37 that `bie` can use. A model is a folder. This gets eight of the voices, 0.3 GB in all:

```bash
kokoro=https://huggingface.co/hexgrad/Kokoro-82M/resolve/main
for f in config.json kokoro-v1_0.pth voices/af_heart.pt voices/am_michael.pt voices/bf_emma.pt voices/bm_george.pt \
  voices/ef_dora.pt voices/ff_siwis.pt voices/if_sara.pt voices/pf_dora.pt; do
  curl -fL --create-dirs -o Kokoro-82M/$f $kokoro/$f
done
bie speak Kokoro-82M "The meeting starts in five minutes." | aplay
bie speak Kokoro-82M --voice ff_siwis "La réunion commence dans cinq minutes." | aplay
bie serve --tts Kokoro-82M
```

- A voice's first letter is its language: `a` American and `b` British English, `e` Spanish, `f` French, `i` Italian, `p` Portuguese. Without `--voice`,
  `af_heart` speaks. `bie` can't read Japanese, Chinese or Hindi out loud, and refuses those voices.
- `--fast-voice` uses 8-bit weights and is two to three times as fast. `--speed` goes from 0.25 to 4. There is no seed.
- `bie` finds the pronunciation itself, with a dictionary made from [CMUdict](https://github.com/cmusphinx/cmudict) and rules of its own. The original uses other
  ones, so some words sound different, names above all. No native speaker has listened to the other languages yet.

The model is under the Apache 2.0 licence. It isn't part of `bie`.

### SpeedASR

[SpeedASR-v1-65M](https://huggingface.co/SpeedAudio261119/SpeedASR-v1-65M) writes down English, far faster than Qwen3-ASR. **It is new and little
known**, so try it on recordings of your own before you rely on it. It is a folder, too. Here and below, `talk.wav` stands for a recording of yours. If you
have none, `bie speak kitten-tts-2-pico -o talk.wav "Hello there."` makes one.

```bash
speedasr=https://huggingface.co/SpeedAudio261119/SpeedASR-v1-65M/resolve/main
for f in model_config.json tokens.txt pretrained.pt; do
  curl -fL --create-dirs -o SpeedASR-v1-65M/$f $speedasr/$f
done
bie transcribe SpeedASR-v1-65M talk.wav
bie serve --asr SpeedASR-v1-65M
```

`pretrained.pt` is a PyTorch checkpoint, a kind of file that can run code when Python opens it. `bie` only reads the numbers in it, and refuses a file
that wants anything else.

| | SpeedASR | Qwen3-ASR 0.6B |
|---|---|---|
| Sound written down in one second, one recording of 2 minutes | 525 s | 18 s |
| The same, 4 recordings of 30 seconds at once | 526 s | 20 s |
| First words of a recording of 5 seconds | 26 ms | 161 ms |
| Peak memory | 310 to 375 MiB | 1,597 MiB |
| Wrong words, of 7,199 | 780 | 805 |
| Files | 263 MB | 1.0 GB |
| Languages | English | 30 |
| Can be told names and terms | no | yes |

These are medians over HTTP on a virtual machine with 8 vCPUs (AMD EPYC). The wrong words are those in 437 clips from audiobooks, speeches and meetings
([how to repeat it](docs/benchmarks.md#speedasr)).

- Take **SpeedASR** for English when speed or memory matters: a voice assistant, a pile of recordings, a small computer.
- Take **[Parakeet](#parakeet)** or **[Phonon](#phonon)** for 24 other languages, or **Qwen3-ASR** for still more, for recordings that mix languages, or if it should know names beforehand. SpeedASR refuses `--language` with another language, and
  `--context`. It can't tell that a recording isn't English, and then misspells what it hears.
- Both make many mistakes when several people talk far from the microphone.

**While someone talks:** `bie serve --asr SpeedASR-v1-65M` also takes sound over a WebSocket as it is spoken, and sends the words back as they are settled. It is the
transcribing part of OpenAI's realtime API, so the `openai` package works with it ([how](docs/api.md#live-transcription)). With
32 people talking at once on 8 vCPUs, a word shows up about 0.4 seconds after it was said and is settled after 1.3 seconds (medians), and the final text comes 28 to 49 ms after the end
of the sound ([more numbers](docs/benchmarks.md#live-transcription)). It also says when somebody begins and stops talking. [TinyASR](#tinyasr) can do this too, and the other models can't.

**In a room with a fan, music or other noise, add `--vad`.** Without it the server goes by loudness, and noise that starts or changes can hide turns, words and all. A small
network, [Silero VAD](https://github.com/snakers4/silero-vad) (MIT licence, 1.2 MB, not part of `bie`), tells speech from noise instead. In one test a loud hiss began partway
through 24 sentences: 210 of 364 words went wrong without it, and 5 with it. In a quiet room it finds the end of a turn about 60 ms later ([more](docs/api.md#when-a-turn-ends)).

```bash
curl -fLO https://raw.githubusercontent.com/snakers4/silero-vad/v6.3/src/silero_vad/data/silero_vad_16k.safetensors
bie serve --asr SpeedASR-v1-65M --vad silero_vad_16k.safetensors
```

The model is under the Apache 2.0 licence. It isn't part of `bie`.

### Parakeet

Use [NVIDIA Parakeet TDT 0.6B v3](https://huggingface.co/nvidia/parakeet-tdt-0.6b-v3/tree/541d1f99c6b0c3cd0b11a95167540bb8edefd82b)
for the same 25 languages as [Phonon](#phonon). On our [English, French and German samples](PARAKEET.md#original-parakeet-accuracy-and-speed)
it made fewer word errors than Phonon. The original weights take a larger download (2.51 GB).
`bie` checks the three files and packs the matrices into 8 bits in memory each time the model loads. It is about as fast as
Phonon. It takes 620 MiB once loaded, and took up to 841 MiB with four recordings at once.

```bash
mkdir -p Parakeet
url=https://huggingface.co/nvidia/parakeet-tdt-0.6b-v3/resolve/541d1f99c6b0c3cd0b11a95167540bb8edefd82b
for file in config.json tokenizer.json model.safetensors; do
  curl -fL "$url/$file" -o "Parakeet/$file" || break
done
bie inspect Parakeet
bie transcribe Parakeet talk.wav --format srt
bie serve --asr Parakeet
```

Keep Parakeet and Phonon in separate folders. Both find the language by themselves, refuse `--context`
and support [word times and subtitles](docs/api.md#word-times-and-subtitles).
The original weights are by NVIDIA Corporation, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
See [PARAKEET.md](PARAKEET.md) for attribution, accuracy and speed.

### Phonon

[Phonon-2.5](https://huggingface.co/FermionResearch/Phonon-2.5) writes down 25 languages: Bulgarian, Croatian, Czech, Danish, Dutch, English,
Estonian, Finnish, French, German, Greek, Hungarian, Italian, Latvian, Lithuanian, Maltese, Polish, Portuguese, Romanian, Russian, Slovak,
Slovenian, Spanish, Swedish and Ukrainian. It is a folder with two files, which come in an archive (163 MB). Unpacking it needs `zstd`, on Ubuntu `sudo apt-get install zstd`:

```bash
mkdir -p Phonon-2.5 && cd Phonon-2.5
curl -fLO https://huggingface.co/FermionResearch/Phonon-2.5/resolve/2af4bb8ccceb66a8ce06c4081bb968f1802c1e58/phonon-2.5.bps.tar.zst
echo '1faa04053a472cabab3bc31d07f30c23f22906f71044ca10eb1f0de36d1f19a9  phonon-2.5.bps.tar.zst' | sha256sum -c - &&
  tar xf phonon-2.5.bps.tar.zst config.json model.fermion
cd ..
bie transcribe Phonon-2.5 talk.wav
bie serve --asr Phonon-2.5
```

`bie` runs exactly this release and refuses any other file by its SHA-256.

| | Phonon | Parakeet | SpeedASR | Qwen3-ASR 0.6B |
|---|---|---|---|---|
| Sound written down in one second, one recording of 2 minutes | 139 s | 129 s | 525 s | 18 s |
| The same, 4 recordings of 30 seconds at once | 127 s | 129 s | 526 s | 20 s |
| First words of a recording of 5 seconds | 58 ms | 71 ms | 26 ms | 161 ms |
| Peak memory | 563 MiB | 841 MiB | 310 to 375 MiB | 1,597 MiB |
| Wrong words in English, of 7,199 | 795 | not tested | 780 | 805 |
| in German, French and Spanish, of 2,849 | 260 | not tested | | 350 |
| Files | 178 MB | 2.51 GB | 263 MB | 1.0 GB |
| Languages | 25 | 25 | English | 30 |
| Can be told names and terms | no | no | no | yes |

On [another set of recordings](PARAKEET.md#original-parakeet-accuracy-and-speed), Parakeet made fewer mistakes than Phonon
([how to repeat it](docs/benchmarks.md#phonon)).

- Take **Phonon** for its other 24 languages when speed or memory matters. We tested German, French and Spanish.
- Take **SpeedASR** for English alone, where it is about four times as fast, and **Qwen3-ASR** for other languages, such as Chinese or Arabic, or for names
  that it should know beforehand. Phonon refuses `--context`.
- **It finds the language by itself and can't be told.** `--language` with one of the 25 changes nothing, and any other is refused. It doesn't say which
  language it heard, so `bie` doesn't either.

The weights are under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), and aren't part of `bie`. Phonon-2.5 is © 2026 Fermion Research, who
retrained and compressed [Parakeet TDT 0.6B v3](https://huggingface.co/nvidia/parakeet-tdt-0.6b-v3) by NVIDIA Corporation
([notice](https://huggingface.co/FermionResearch/Phonon-2.5/blob/2af4bb8ccceb66a8ce06c4081bb968f1802c1e58/NOTICE)). If you pass the weights on, or a
changed version of them, keep these credits. Neither company endorses `bie`.

### TinyASR

[TinyASR](https://huggingface.co/TelegramMessenger/TinyASR) by Telegram knows 75 languages. It comes in packs of one to six related languages, about 260 MB each.
This gets the one for French and German, and TinyLID, which tells languages apart:

```bash
tiny=https://huggingface.co/TelegramMessenger/TinyASR/resolve/main/checkpoints/float32
for f in fr-de/config.json fr-de/tokens.json fr-de/model.dequantized.safetensors tinylid/config.json tinylid/model.safetensors; do
  curl -fL --create-dirs -o tinyasr/$f $tiny/$f
done
bie transcribe tinyasr talk.wav
bie transcribe tinyasr/fr-de talk.wav --language de
bie serve --asr tinyasr
```

- Put as many [packs](https://huggingface.co/TelegramMessenger/TinyASR/tree/main/checkpoints/float32) as you like into one folder. In some, the file with the weights is called
  `model.safetensors`. The small `.tzf.gz` files don't work.
- **Get TinyLID, or say `--language`.** Without either, `bie` takes the first language of the first pack, and writes nonsense for any other.
- It is made for one language per recording. It refuses `--context`.
- It writes [while someone talks](docs/api.md#live-transcription), like SpeedASR, in any of its languages. With TinyLID the first words take
  about 4 seconds longer, because it listens that long to tell the language. So name the language if you know it.

The models are under the Apache 2.0 licence. They aren't part of `bie`.

### Cohere Transcribe

[Cohere Transcribe 2 Nano](https://huggingface.co/CohereLabs/cohere-transcribe-2.0-nano) writes down 14 languages: English, French, German, Italian, Spanish,
Portuguese, Greek, Dutch, Polish, Arabic, Vietnamese, Chinese, Japanese and Korean. It is a folder, too:

```bash
cohere=https://huggingface.co/CohereLabs/cohere-transcribe-2.0-nano/resolve/main
for f in config.json generation_config.json processor_config.json tokenizer.json alignment_tokenizer/tokenizer.json model.safetensors; do
  curl -fL --create-dirs -o cohere-nano/$f $cohere/$f
done
bie transcribe cohere-nano talk.wav --language en --format json
bie serve --asr cohere-nano
```

- It is half to three quarters as fast as Parakeet, and slowest against it on long recordings. On [our samples](docs/benchmarks.md#cohere-transcribe-and-whisper) it made fewer mistakes in English, French, German and Spanish.
- `--clean` leaves out fillers and repetitions. Without it, every word is written down.
- It finds the language if you don't name it, but doesn't say which one it was. It refuses `--context`.
- Sound shorter than 0.15 seconds gives empty text. The larger 2B model has the same design, and we haven't tried its weights.

The model is by Cohere and Cohere Labs, under the Apache 2.0 licence. It isn't part of `bie`.

### Whisper

[Whisper](https://huggingface.co/openai) by OpenAI knows 99 languages and translates into English. `bie` runs the published folders from Tiny to
Large v3 and Large v3 Turbo, but not Large v1 and v2.

```bash
whisper=https://huggingface.co/openai/whisper-large-v3-turbo/resolve/main
for f in config.json generation_config.json preprocessor_config.json tokenizer.json model.safetensors; do
  curl -fL --create-dirs -o whisper-turbo/$f $whisper/$f
done
bie transcribe whisper-turbo talk.wav --format srt
bie serve --asr whisper-turbo
```

- Take it for a language that the others lack, or to translate. It is the slowest folder: a short piece costs as much as 30 seconds of sound.
- **Turbo** is the one to have for anything but English. It needs up to 2.7 GB of memory. **Base** (`openai/whisper-base`) is small and fast, and in
  [our samples](docs/benchmarks.md#cohere-transcribe-and-whisper) got one word in six wrong in German and one in four in French.
- `--translate` writes English for speech in another language. Turbo wasn't trained for that: take Small, Medium or Large v3.
- It gives times for segments, not for words. `--context` works.

The models are under the Apache 2.0 or the MIT licence, as their pages say. They aren't part of `bie`.

### Transcribing and assistants

**Transcribe** a WAV, FLAC or MP3 file, or a microphone. This records 5 seconds:

```bash
arecord -f S16_LE -r 16000 -d 5 | bie transcribe Qwen3-ASR-0.6B-Q8_0.gguf - \
  --mmproj mmproj-Qwen3-ASR-0.6B-Q8_0.gguf
```

`ffmpeg -i talk.m4a -ar 16000 -ac 1 talk.wav` turns other formats, such as M4A, Opus or WebM, into WAV. `--context "Conifer, Qwen"` helps with names.

**A voice assistant** needs a language model in the middle. One server runs all three:

```bash
curl -fLO https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/qwen2.5-0.5b-instruct-q8_0.gguf
bie serve qwen2.5-0.5b-instruct-q8_0.gguf \
  --asr Qwen3-ASR-0.6B-Q8_0.gguf --mmproj mmproj-Qwen3-ASR-0.6B-Q8_0.gguf \
  --tts qwen-talker-0.6b-customvoice-Q8_0.gguf --codec qwen-tokenizer-12hz-Q8_0.gguf
```

Leave it running, and open another terminal. [`examples/assistant.py`](examples/assistant.py) asks the server a recorded question with the
[`openai`](https://pypi.org/project/openai/) package, and saves the spoken answer. On Ubuntu, `python3 -m venv` needs `sudo apt-get install python3-venv`.

```console
$ bie speak qwen-talker-0.6b-customvoice-Q8_0.gguf --codec qwen-tokenizer-12hz-Q8_0.gguf \
    --voice serena -o question.wav "What is the capital of France?"
$ python3 -m venv venv && venv/bin/pip install -q openai
$ venv/bin/python examples/assistant.py question.wav answer.wav ryan
You: What is the capital of France?
bie: Paris.
```

The answer may be worded differently for you, since the server picks its words at random unless told not to. It took
2.5 GB of memory for this, most of it the model files.

**If English is enough**, the two small models answer sooner and take about a quarter of the memory. Stop the other server first, with Ctrl-C:

```bash
bie serve qwen2.5-0.5b-instruct-q8_0.gguf --asr SpeedASR-v1-65M --tts kitten-tts-2-pico
```

`ryan` is a Qwen voice. With this server leave the name out, or give one of [Kitten's](#kitten-voices).

[`examples/assistant_fast.py`](examples/assistant_fast.py) answers sooner and needs no package. With `-` it writes raw sound to a player as it comes:

```bash
python3 examples/assistant_fast.py --early question.wav - | aplay -q -t raw -f S16_LE -r 24000
```

`--early` sends the first clause or sentence of an English answer to the voice while the rest is still being written. That can change the pause and the
melody there. It cuts only after four words or more, at a full stop or at a comma that surely ends a clause, and otherwise waits for the whole answer.

The [benchmark](docs/benchmarks.md#a-voice-assistant) starts speaking at the first full sentence.

| From the end of a question of 5 seconds to | SpeedASR and Kitten Pico | Qwen3-ASR and Qwen3-TTS |
|---|---|---|
| its text | 29 ms | 620 ms |
| the first sentence of the answer | 200 ms | 838 ms |
| the first sound of the answer | **260 ms** | **929 ms** |
| the same with 4 people at once | 536 ms | 1,769 ms |
| Peak memory | 637 MiB | 2,617 MiB |

Both used Qwen2.5-0.5B Q4_0 for the answer, on the machine from above ([how to repeat it](docs/benchmarks.md#a-voice-assistant)).
With Phonon in place of SpeedASR the first sound came about 30 ms later in an earlier run ([numbers](docs/benchmarks.md#phonon)).

Leave out what you don't need: `bie serve --tts ...
--codec ...` alone is a speech server. [docs/api.md](docs/api.md) has every field of `/v1/audio/transcriptions` and
`/v1/audio/speech`.

## Language models

A file must match one entry in each row:

| | Supported |
|---|---|
| Architecture (`general.architecture`) | `qwen2`, `qwen3`, `qwen35`, `gemma4`, `llama`, and the voice models above |
| Tokenizer | `gpt2` with the rules `qwen2`, `smollm`, `llama-bpe` or `smaug-bpe`, and SentencePiece `llama` |
| Weights | `Q8_0`, `Q4_0`, `Q4_1`, `Q5_0`, `Q4_K`, `Q5_K`, `Q6_K`, `F16`, `BF16`, `F32`, mixed in any way |
| Chat template | ChatML, Qwen3, Qwen3.5, Gemma 4, Llama 3, Mistral `[INST]` and Zephyr. With any other, use `--raw` or `/v1/completions` |
| Container | GGUF version 2 or 3, little-endian, one file |

These files are tested against llama.cpp. The scores for the next token (logits) are close to llama.cpp's but not
identical, so a reply can take a different turn:

| Model | File |
|---|---|
| [Qwen2.5-0.5B-Instruct](https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF) | `qwen2.5-0.5b-instruct-q8_0.gguf`, `qwen2.5-0.5b-instruct-q4_0.gguf` |
| [Qwen3-0.6B](https://huggingface.co/Qwen/Qwen3-0.6B-GGUF) | `Qwen3-0.6B-Q8_0.gguf` |
| [Qwen3.5-0.8B](https://huggingface.co/unsloth/Qwen3.5-0.8B-GGUF) | `Qwen3.5-0.8B-Q8_0.gguf`, `Qwen3.5-0.8B-Q4_K_M.gguf` |
| [Gemma 4 E2B](https://huggingface.co/unsloth/gemma-4-E2B-it-GGUF) | `gemma-4-E2B-it-Q4_K_M.gguf`, whose scores are nearer to the unquantized model's than llama.cpp's are |
| [Llama-3.2-1B-Instruct](https://huggingface.co/bartowski/Llama-3.2-1B-Instruct-GGUF) | `Llama-3.2-1B-Instruct-Q8_0.gguf` |
| [Qwen2.5-Coder-0.5B-Instruct](https://huggingface.co/Qwen/Qwen2.5-Coder-0.5B-Instruct-GGUF) | `qwen2.5-coder-0.5b-instruct-q8_0.gguf` |
| [SmolLM2-135M-Instruct](https://huggingface.co/bartowski/SmolLM2-135M-Instruct-GGUF), [360M](https://huggingface.co/bartowski/SmolLM2-360M-Instruct-GGUF) | `SmolLM2-135M-Instruct-Q8_0.gguf`, `SmolLM2-360M-Instruct-Q8_0.gguf` |

`qwen2.5-0.5b-instruct-q4_k_m.gguf` runs too, and its first answers match llama.cpp's, but the full comparison doesn't
cover it. Larger models of these families should load, and we have not tested them. `bie inspect FILE` says whether a file can run, and why not.

## Chat server

```bash
bie serve qwen2.5-0.5b-instruct-q8_0.gguf
```

It prints `Listening on http://127.0.0.1:8080`. Then, from another terminal:

```bash
curl http://127.0.0.1:8080/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{
    "messages": [{"role": "user", "content": "Name three primary colors."}],
    "temperature": 0
  }'
```

The reply, with line breaks added:

```json
{
  "id": "chatcmpl-28c3bd105e8c4f0c00000001",
  "object": "chat.completion",
  "created": 1798274875,
  "model": "qwen2.5-0.5b-instruct-q8_0",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "Three primary colors are red, blue, and yellow.",
        "refusal": null
      },
      "logprobs": null,
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 34,
    "completion_tokens": 12,
    "total_tokens": 46
  }
}
```

`"stream": true` sends the reply as it is written. The model's name is the file's name without `.gguf`, unless you set `--id`. [docs/api.md](docs/api.md) lists
every endpoint, field and error.

The server listens on `127.0.0.1` unless you pass `--host`. `--api-key-file` makes clients send a key, but there is
no TLS, and one address can take half of the connections. Put a reverse proxy in front of it before you open it to a network, and read
[docs/SECURITY.md](docs/SECURITY.md).

## Commands and options

```text
usage: bie <command> MODEL [text] [options]

MODEL is a .gguf file. For speak, serve --tts and inspect it can also be the folder of a Kitten or Kokoro
model, and for transcribe, serve --asr and inspect that of SpeedASR, TinyASR, Phonon-2.5,
Parakeet TDT 0.6B v3, Whisper or Cohere Transcribe 2.

commands
  speak      say a text with a speech model
  transcribe write down what is said in a WAV, FLAC or MP3 file
  chat       type with the model
  generate   answer one text and exit
  serve      run an OpenAI-compatible HTTP server for text and speech
  bench      measure prompt processing and generation
  inspect    say what is in the file
  tokenize   print the token ids of a text
  quantize   convert a model's weight matrices to Q4_0, Q5_K or Q4_K
  help       print this
  version    print the version

speak MODEL.gguf --codec FILE [text]
speak KITTEN-FOLDER [text]
speak KOKORO-FOLDER [text]
  --codec FILE      the decoder that makes sound of what the model says; the folders have their own
  -o FILE           write a WAV file; without it, the sound goes to standard output as it is made
  --voice NAME      a wrong name lists them all (aiden for Qwen, iris or edith for Kitten,
                    af_heart for Kokoro)
  --language NAME   (the model tells by the text); Kitten and Kokoro voices speak English unless
                    this or the voice says otherwise. Kitten needs the files of each language
  --speed X         from 0.25 to 4, for Kitten and Kokoro voices (1)
  --own-loudness    leave each Kitten voice as loud as its model makes it, and don't make
                    them about equally loud; also for serve --tts
  --fast-voice      Kitten and Kokoro voices in 8 bits: faster, and a slightly different sound;
                    also for serve --tts
  --instructions T  how to say it, for the 1.7B model
  --seed N          the same seed gives the same speech (0); the folders have none
  --slots N         parts of a long text that are made at once (4); the folders use all threads

transcribe MODEL.gguf SOUND --mmproj FILE
transcribe SPEEDASR-FOLDER SOUND
transcribe TINYASR-FOLDER SOUND
transcribe PHONON-FOLDER SOUND
transcribe PARAKEET-FOLDER SOUND
transcribe WHISPER-FOLDER SOUND
transcribe COHERE-FOLDER SOUND
  SOUND             a WAV, FLAC or MP3 file; - is standard input
  --mmproj FILE     the audio encoder that belongs to the model; the folders have their own
  --language NAME   the language spoken, such as English or en (the model tells); SpeedASR only
                    knows English. Phonon and Parakeet find the language among their 25, and TinyASR
                    needs to be told unless TinyLID is in its folder
  --clean           omit fillers and repetitions (Cohere Transcribe; verbatim by default)
  --format FORMAT   text (default), srt, vtt or json with segment times (folders only)
                    JSON includes word times except with Whisper
  --context TEXT    names and terms that may come up (Qwen3-ASR and Whisper)
  --translate       translate to English with multilingual Whisper
  --slots N         parts of a long recording that run at once (4); the folders use all threads

the text of speak, generate and tokenize
  Words after the model. Without any, or where a word is -, standard input.
  --file PATH       read it from a file, after any words
  --                everything after it is text, also words that start with -

chat and generate
  -n N              most tokens in an answer (generate 256, chat no limit)
  --system TEXT     the system message (the model's own)
  --stop TEXT       end the answer before this text; may be repeated
  --temperature X   0 always takes the likeliest token (0)
  --top-k N         sample among the N likeliest tokens, 0 for all (0)
  --top-p X         sample among the likeliest tokens that add up to X (1)
  --seed N          the same seed gives the same answer (0)
  --think           think first, for models that can (Qwen3 does it unless told not to)
  --no-think        answer at once
  --raw             generate: continue the text instead of answering it
  --stats           chat: report the speed of each answer

bench
  --prompt N        tokens in the prompt (512)
  -n N              tokens to generate (256)
  --parallel N      sequences generated at once (1)
  --repeat N        measurements of each (5)
  --seed N          picks the made-up tokens (0)
  --json            print one JSON object

serve [MODEL.gguf]
  --asr MODEL       also transcribe, with this model and its --mmproj FILE, or with a SpeedASR,
                    TinyASR, Phonon, Parakeet, Whisper or Cohere folder alone
  --tts MODEL       also speak, with this model and its --codec FILE, or with a Kitten or
                    Kokoro folder alone
  --vad FILE        find the turns of live speech in noisy rooms too, with silero_vad_16k.safetensors;
                    needs SpeedASR or TinyASR as --asr
  --max-audio N     largest recording in MiB (25)
  --host ADDRESS    0.0.0.0 for all IPv4 networks, :: for IPv6 too (127.0.0.1)
  --port N          0 picks a free one (8080)
  --slots N         requests that run at once (4)
  --queue N         requests that may wait (64)
  --isolate         don't reuse cached prompts between requests, so response times give nothing away
  --id NAME         the model's name in the API (the file's name)
  --api-key-file F  clients must send the key in this file (no key)
  --cors ORIGIN     let web pages of this origin use the API, * for all (none)
  --max-body N      largest request in MiB (1)
  --per-address N   most connections from one address, or one /64 network of IPv6; 0 for any number
                    (half of all, which is at least one for each of --slots and --queue)
  --no-restart      end when the server crashes or hangs, instead of starting it again

inspect
  --all             list every key and tensor too

quantize IN.gguf OUT.gguf
  --to FORMAT       Q4_0, Q5_K or Q4_K (Q4_0; use Q5_K for speech)
  --only TEXT       only quantize tensors whose name contains TEXT

every command that runs the model
  --ctx N           chat, generate, serve, bench: positions per sequence (4096, or the model's own limit if lower)
  --batch N         most tokens in one forward pass (512)
  --threads N       CPU threads (one per CPU)
  --lookup          chat, generate, serve: guess ahead from repeated text when one sequence runs alone

In a chat, Ctrl-C stops the answer, and at the prompt it leaves. So does Ctrl-D, or /exit.
/clear starts over. End a line with \ to go on with the next.
```

- The command line defaults to temperature 0. The API defaults to 1, as OpenAI's does.
- `--threads` sets the number of threads, and `taskset -c 0-3 ./bie ...` also picks the CPUs.
- `--ctx` and `--slots` set the size of the KV cache. Each position of each slot takes
  `layers × kv_heads × head_dim × 8` bytes. For Qwen2.5-0.5B that is 24 KiB, so a full slot of 4096 positions
  takes 96 MiB. Memory is only used once a position is.

## How it works

![A request goes from the server thread to the engine thread. The engine repeats five steps: admit, batch, forward pass, sample, text. The text returns to the server thread.](assets/how-it-works.svg)

1. **Load.** The GGUF file is mapped into memory. `bie` checks the metadata and the place and shape of every tensor. A
   damaged file gives an error. The large matrices are then copied into tiles, 16 rows interleaved, so that one vector
   instruction works on many rows, and the file's own pages are given back.
2. **Admit.** A request becomes token ids and waits for a free slot, which is its part of the KV cache. If a
   slot still holds an earlier prompt with the same start, that part is not computed again.
3. **Batch.** Each round runs one batch. Every sequence that is generating puts in one token. Prompts fill the
   rest, up to `--batch` tokens. So a long prompt doesn't stop the replies that are already running.
4. **Forward pass.** The batch goes through the layers together. Activations are rounded to 8 bits and
   multiplied with the 8-bit or 4-bit weights as integers. Threads split the rows, and each keeps to the same ones, which
   often are still in its core's own cache.
5. **Sample and send.** Each sequence that is past its prompt gets its next token. Its text goes to the client
   as soon as it is complete UTF-8 and can't be the start of a stop string.

**A recording** first goes through an audio encoder, which makes one row of numbers for every 80 ms. The rows stand in a
prompt, and the text comes out of the loop above. **A text to speak** goes through a similar loop: each round makes 16
codes for the next 80 ms of every text, and a decoder turns them into sound.

`bie generate` runs the same loop with one slot and no server. [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
has the modules and their interfaces.

## Benchmarks

### Voice

The engines in a table run on the same machine with the same model files, and take turns every few sentences. The machines are
virtual ones with 8 vCPUs of a Zen 5 AMD EPYC, which have AVX-512 VNNI and are shared with other customers. All builds are for the
CPU they ran on.

**Speech**, against [qwentts.cpp](https://github.com/ServeurpersoCom/qwentts.cpp) at `f7e9ad5` with OpenBLAS. "Times real
time" is seconds of speech made in one second. Each cell has `bie` first, then qwentts.cpp. It uses 4 threads unless its code is
changed, so it ran with 4 and with 8, and the table has the faster of the two.

| Qwen3-TTS 0.6B Q8_0, bie / qwentts.cpp | Server-class EPYC | EPYC built like a desktop CPU |
|---|---|---|
| 1 client, times real time | **2.71** / 0.75 | **1.34** / 0.77 |
| 1 client, first sound | **0.11 s** / 0.29 s | **0.09 s** / 0.22 s |
| 4 clients together, times real time | **3.43** / 0.73 | **3.65** / 1.04 |
| 4 clients, first sound | **0.61 s** / 1.11 s | **0.22 s** / 0.74 s |
| Peak memory, 1 and 4 clients | **1.4 GiB** / 3.3 and 6.0 GiB | **1.0 and 1.2 GiB** / 3.3 and 6.2 GiB |
| Words that a transcriber got wrong, of 262 | 4 / **0 and 2** | 4 / **0 and 2** |

bie was faster in all 40 turns. Going by the median turn, qwentts.cpp took 3.6 and 4.5 times as long on the first machine, and
1.7 and 3.6 times on the second. There memory is the limit for one client: every 80 ms of a voice read 1.7 GB of weights, and several
voices share that work. Another machine of the second kind gave 1.9 and 3.4 times.

The first column is from a build before the last changes, since we had no machine of that kind to repeat it on. It still took 1.4 GiB.
Against v0.2.0, which makes the same samples bit for bit, that build was 1.8 and 2.3 times as fast there, and 1.3 and 1.5 times in
quieter runs, as other customers share these machines. On the two machines of the second kind the present version is 1.1 to 1.2 times as
fast as v0.2.0 for one client and 1.2 to 1.3 times for four, in no more memory. A speech server is ready after 0.2 s, where v0.2.0 took 0.6 s.

A text of more than about 60 words is made in parts side by side. A text of 45 seconds took about 1.7 times as long before that,
in three rounds on the second machine.

**Transcription**, against llama.cpp v1.2.0 on [LibriSpeech](https://www.openslr.org/12): one sentence from each of 40
speakers, and eight recordings of two minutes, those on a server-class EPYC.

| Qwen3-ASR 0.6B Q8_0 | bie | llama.cpp |
|---|---|---|
| 1 client, times real time | **10.3** | 9.4 |
| 1 client, wait for a sentence | **0.71 s** | 0.82 s |
| 4 clients together, times real time | **19.1** | 14.3 |
| Long recordings, times real time | **16.1** | 9.9 |
| Peak memory, 1 and 4 clients | **1.1 and 1.4 GiB** | 1.4 and 1.8 GiB |
| Wrong words, of 932 in the sentences | 17 | 17 |
| Wrong words, of 2,730 in the long recordings | 33 | 35 |

Qwen's own code (PyTorch, bfloat16) got 19 of the 932 words wrong, at 5.9 times real time. For one client, bie was faster in
68 of 80 turns; for four in 15 of 15; for long recordings in 8 of 8. On an EPYC built like a desktop CPU, the lead on long
recordings was 1.1 times. The rows with sentences are from an earlier version of bie.

bie cuts a long recording into parts, which keeps its memory the same for any length. That costs no words: over 16 recordings
(5,346 words) it got 76 wrong with cuts and 77 without, and llama.cpp got 80.

**The small models**, each against the fastest other engine we found for the same model. The numbers say how many times as fast `bie` is, in
medians of rounds taken in turns:

| 8 threads | Other engine | 5 seconds | 2 minutes | 8 recordings of 15 seconds at once |
|---|---|---|---|---|
| SpeedASR | sherpa-onnx 2.0.4, 8 bits | 2.1 | 7.0 | 6.9 |
| Parakeet | sherpa-onnx 2.0.4 or onnx-asr 0.13.0, 8 bits | 2.1 | 7.8 | 2.9 |
| Phonon | Fermion Research 0.3.44 | 1.4 | 1.6 | 1.9 |

On one thread `bie` leads by less, 1.1 to 3.1 times.

| One sentence of about 3 seconds, ms | `bie` | `bie --fast-voice` | KittenML's `multimodal.cpp` 0.1.5 |
|---|---|---|---|
| Kitten Pico, 8 threads | 30 | **20** | 44 |
| Kitten Nano, 8 threads | 70 | **37** | 64 |
| Kitten Pico, 1 thread | 110 | **50** | 96 |
| Kitten Nano, 1 thread | 289 | **96** | 194 |

**There `bie` loses without `--fast-voice`,** on one thread with both voices and on eight with Nano.

[docs/benchmarks.md](docs/benchmarks.md#voice) and [PARAKEET.md](PARAKEET.md) say how to repeat this.

### Language models

Both engines run on the same machine with the same files, threads and requests, taking turns. "Clients" are programs
that send chat requests over HTTP, each sending the next one when the last is answered. The first number is `bie`,
the second llama.cpp v1.2.0. **Bold** won in every one of at least four rounds. Without bold, the rounds disagreed.

| bie / llama.cpp | Qwen2.5-0.5B Q8_0 | Qwen2.5-0.5B Q4_0 | Llama-3.2-1B Q8_0 |
|---|---|---|---|
| Prompt of 512, tokens/s | **1,903** / 1,077 | **1,776** / 1,641 | **726** / 351 |
| One reply, tokens/s | **209** / 188 | 243 / 212 | 80 / 93 |
| 1 client, tokens/s | **127** / 92 | **125** / 113 | **53** / 37 |
| 4 clients, tokens/s | **141** / 76 | **125** / 116 | **66** / 40 |
| 16 clients, tokens/s | **213** / 110 | **210** / 139 | **103** / 44 |
| 32 clients, tokens/s | **258** / 89 | **238** / 119 | **112** / 42 |
| 1 client, first text, ms | **116** / 188 | 122 / 125 | **299** / 509 |
| 32 clients, first text, ms | **1,429** / 4,033 | **1,235** / 2,751 | **3,492** / 9,869 |
| 1 client, peak memory, MB | **657** / 779 | **481** / 734 | 1,479 / **1,471** |
| 32 clients, peak memory, MB | **1,035** / 1,622 | **853** / 1,578 | **2,374** / 3,542 |

8 vCPUs of a server-class AMD EPYC with AVX-512 VNNI, 7 engine threads, `bie` at `04793da`. Both engines are built for
that CPU, and llama.cpp has the batch settings that served 16 clients fastest in our trials. Since then `bie` keeps a rearranged
copy of the weights in place of the file's pages, and one reply is about a tenth faster. The peak is the same as before, but the
copy belongs to one process, so two servers with the same file no longer share its memory.

**A build that runs on any x86-64 CPU with AVX2** can't use VNNI. Against the same llama.cpp, it loses most Q4_0 rows:

| Portable bie / llama.cpp for this CPU | Qwen2.5-0.5B Q8_0 | Qwen2.5-0.5B Q4_0 |
|---|---|---|
| Prompt of 512, tokens/s | 1,004 / 1,057 | 1,320 / **1,662** |
| One reply, tokens/s | **197** / 174 | 184 / **234** |
| 1 client, tokens/s | **92** / 84 | 92 / **111** |
| 16 clients, tokens/s | **121** / 106 | 135 / **144** |
| 1 client, first text, ms | 224 / 209 | 201 / **127** |
| 1 client, peak memory, MB | **664** / 779 | **516** / 734 |

**On arm64**, with 4 cores of a Neoverse N2, `bie` wins except for one reply on a single thread. Median tokens per second of 5 rounds,
without a server:

| bie / llama.cpp | Qwen2.5-0.5B Q8_0 | Qwen2.5-0.5B Q4_0 |
|---|---|---|
| Prompt of 512, 4 threads | 218 / 162 | 219 / 176 |
| One reply, 4 threads | 51 / 46 | 51 / 48 |
| Prompt of 512, 1 thread | 112 / 83 | 111 / 90 |
| One reply, 1 thread | 28 / 37 | 27 / 39 |

These are small models on a CPU, with temperature 0, and other setups will differ.
[docs/benchmarks.md](docs/benchmarks.md) says how to repeat them, and [bench/README.md](bench/README.md) what favours
which side. Every run is in [bench/results](bench/results).

## Limits

- **CPU only.** There is no GPU support.
- **Linux only, for now.** CI runs every test on x86-64 and arm64. macOS is untested.
- **Few models.** See [Voice](#voice) and [Language models](#language-models). There is no mixture of experts, and no RoPE scaling except linear and
  the factors stored in the file.
- **Goes by silence to tell when you have finished.** Only SpeedASR and TinyASR transcribe while someone talks. A turn ends after half a second of silence, whatever was said, and in a noisy
  place often [not at all](docs/api.md#when-a-turn-ends) without `--vad`. An assistant answers whole recordings: there are no realtime conversations.
- **Reads WAV, FLAC and MP3, writes WAV.** No M4A, Opus or WebM, no copying of voices, and translation only by Whisper, into English. SpeedASR, TinyASR, Phonon, Parakeet and Cohere Transcribe give [word times and subtitles](docs/api.md#word-times-and-subtitles), Whisper those of segments.
- **Three to seven Qwen voices at once in real time** on 8 vCPUs, depending on the machine. More clients at once wait longer than the speech lasts. Kitten voices don't have this limit.
- **SpeedASR is English only,** new and little known, and our own test of it is small. Phonon was tested in English,
  German, French and Spanish, and Parakeet in English, French and German. Neither can say which language it heard. No native speaker has listened to the Kitten voices in
  Spanish, French, Italian, German or Portuguese.
- **One model of each kind per process,** loaded from local files. `bie` doesn't download models.
- **Chat is text only.** No tools, JSON mode, log probabilities, embeddings or images. The server refuses a
  request that asks for one of these, instead of ignoring it.
- **No TLS.**
- **Context defaults to 4096 positions** per request, prompt and reply together. Raise it with `--ctx`, up to
  the model's own limit. A prompt that doesn't fit is refused, not cut.
- **Small test models.** Most language models we test have 1.2 billion parameters or fewer. They often get facts wrong.

## Contributing

```bash
scripts/setup.sh   # Clang, Blood and the test models (1.2 GB)
blood test
```

[docs/contributing.md](docs/contributing.md) has the rules, the checks to run and how the tests work.

## License

[MIT](LICENSE)
