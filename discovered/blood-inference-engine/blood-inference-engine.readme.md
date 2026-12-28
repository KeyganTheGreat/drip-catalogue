<img src="assets/icon.svg" width="64" height="64" alt="">

# blood-inference-engine

`bie` runs voice models on a CPU: it writes down what you say, thinks of an answer and says it out loud. It is written in
[Blood](https://blood-lang.org), from the matrix kernels to the server, and uses no C, no PyTorch, no llama.cpp and no
other ML library.

- **Hears** with Qwen3-ASR: 30 languages, WAV files of any length up to 20 minutes, text as it is recognized.
- **Speaks** with Qwen3-TTS: nine built-in voices, sound as it is made, first sound after about 0.1 s.
- **Chats** with Qwen2.5, Qwen3, Llama 3.2 and SmolLM2 language models.
- Serves all three from one process with OpenAI's API, so the `openai` Python package works with it.
- Runs several requests at once. Each gives the same result as it would alone, on any CPU and thread count.
- Reads GGUF files with Q8_0, Q4_0, Q5_0, Q4_K, Q5_K, Q6_K, F16 and F32 weights.

On the same machine and files it speaks 1.7 to 4.5 times as fast as qwentts.cpp, and transcribes 1.1 to 1.6 times as fast as
llama.cpp ([benchmarks](#benchmarks)). It is young software. Read [Limits](#limits) before you depend on it.

```console
$ bie speak qwen-talker-0.6b-customvoice-Q8_0.gguf --codec qwen-tokenizer-12hz-Q8_0.gguf -o hello.wav \
    "Hello! I am a computer, and I can talk now."
4.6 s of speech in 3.8 s (1.2 times real time)
$ bie transcribe Qwen3-ASR-0.6B-Q8_0.gguf hello.wav --mmproj mmproj-Qwen3-ASR-0.6B-Q8_0.gguf
Hello, I am a computer and I can talk now.
English. 4.6 s of sound in 0.5 s (9.2 times real time), first text after 213.2 ms
```

This is real output from a virtual machine with 8 vCPUs (AMD EPYC). Your times will differ, and a server that is already
running is faster, because its models are warm.

## Install

### Download

One archive holds builds for x86-64 with AVX2, x86-64 with AVX-512 VNNI, and arm64 with dot-product instructions. `bie`
starts the one that suits your CPU. They are static, so they run on any 64-bit Linux.

```bash
curl -fLO https://github.com/Conifer-Development/blood-inference-engine/releases/download/v0.3.0/bie-0.3.0-linux.tar.gz
curl -fLO https://github.com/Conifer-Development/blood-inference-engine/releases/download/v0.3.0/bie-0.3.0-linux.tar.gz.sha256
sha256sum -c bie-0.3.0-linux.tar.gz.sha256
tar xzf bie-0.3.0-linux.tar.gz
bie-0.3.0-linux/install.sh          # into ~/.local, or name another directory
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

The examples below say `bie`. For this build, write `./bie`, or copy it to a directory on your `PATH`.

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

A voice model comes in two files. These four are 2.3 GB together:

```bash
asr=https://huggingface.co/ggml-org/Qwen3-ASR-0.6B-GGUF/resolve/main
tts=https://huggingface.co/Serveurperso/Qwen3-TTS-GGUF/resolve/main
curl -fL --remote-name-all \
  $asr/Qwen3-ASR-0.6B-Q8_0.gguf $asr/mmproj-Qwen3-ASR-0.6B-Q8_0.gguf \
  $tts/qwen-talker-0.6b-customvoice-Q8_0.gguf $tts/qwen-tokenizer-12hz-Q8_0.gguf
```

**Speak** into a file, or straight into a player:

```bash
bie speak qwen-talker-0.6b-customvoice-Q8_0.gguf --codec qwen-tokenizer-12hz-Q8_0.gguf \
  --voice aiden "The meeting starts in five minutes." | aplay
```

The voices are `serena`, `vivian`, `uncle_fu`, `ryan`, `aiden`, `ono_anna`, `sohee`, `eric` and `dylan`. They speak ten
languages, and find out by themselves which one a text is in, though `--language` is safer for a short text.
`qwen-talker-1.7b-customvoice-Q8_0.gguf` from the same place also takes directions, such as `--instructions "Slowly and
sadly."`, at about half the speed. `bie` can't copy a voice from a recording.

**Transcribe** a WAV file, or a microphone:

```bash
arecord -f S16_LE -r 16000 -d 5 | bie transcribe Qwen3-ASR-0.6B-Q8_0.gguf - \
  --mmproj mmproj-Qwen3-ASR-0.6B-Q8_0.gguf
```

`ffmpeg -i talk.mp3 -ar 16000 -ac 1 talk.wav` turns other formats into WAV. `--context "Conifer, Qwen"` helps with names.

**A voice assistant** needs a language model in the middle. One server runs all three:

```bash
curl -fLO https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/qwen2.5-0.5b-instruct-q8_0.gguf
bie serve qwen2.5-0.5b-instruct-q8_0.gguf \
  --asr Qwen3-ASR-0.6B-Q8_0.gguf --mmproj mmproj-Qwen3-ASR-0.6B-Q8_0.gguf \
  --tts qwen-talker-0.6b-customvoice-Q8_0.gguf --codec qwen-tokenizer-12hz-Q8_0.gguf
```

[`examples/assistant.py`](examples/assistant.py) asks it a recorded question with the
[`openai`](https://pypi.org/project/openai/) package, and saves the spoken answer:

```console
$ bie speak qwen-talker-0.6b-customvoice-Q8_0.gguf --codec qwen-tokenizer-12hz-Q8_0.gguf \
    --voice serena -o question.wav "What is the capital of France?"
$ python3 -m venv venv && venv/bin/pip install -q openai
$ venv/bin/python examples/assistant.py question.wav answer.wav
You: What is the capital of France?
bie: Paris.
```

The server took 2.5 GB of memory for this, most of it the model files. Leave out what you don't need: `bie serve --tts ...
--codec ...` alone is a speech server. [docs/api.md](docs/api.md) has every field of `/v1/audio/transcriptions` and
`/v1/audio/speech`.

## Language models

A file must match one entry in each row:

| | Supported |
|---|---|
| Architecture (`general.architecture`) | `qwen2`, `qwen3`, `llama`, and the voice models above |
| Tokenizer | `gpt2` with the rules `qwen2`, `smollm`, `llama-bpe` or `smaug-bpe`, and SentencePiece `llama` |
| Weights | `Q8_0`, `Q4_0`, `Q5_0`, `Q4_K`, `Q5_K`, `Q6_K`, `F16`, `F32`, mixed in any way |
| Chat template | ChatML, Qwen3, Llama 3, Mistral `[INST]`, SmolLM3 and Zephyr. With any other, use `--raw` or `/v1/completions` |
| Container | GGUF version 2 or 3, little-endian, one file |

These files are tested against llama.cpp. The scores for the next token (logits) are close to llama.cpp's but not
identical, so a reply can take a different turn:

| Model | File |
|---|---|
| [Qwen2.5-0.5B-Instruct](https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF) | `qwen2.5-0.5b-instruct-q8_0.gguf`, `qwen2.5-0.5b-instruct-q4_0.gguf` |
| [Qwen3-0.6B](https://huggingface.co/Qwen/Qwen3-0.6B-GGUF) | `Qwen3-0.6B-Q8_0.gguf` |
| [Llama-3.2-1B-Instruct](https://huggingface.co/bartowski/Llama-3.2-1B-Instruct-GGUF) | `Llama-3.2-1B-Instruct-Q8_0.gguf` |
| [Qwen2.5-Coder-0.5B-Instruct](https://huggingface.co/Qwen/Qwen2.5-Coder-0.5B-Instruct-GGUF) | `qwen2.5-coder-0.5b-instruct-q8_0.gguf` |
| [SmolLM2-135M-Instruct](https://huggingface.co/bartowski/SmolLM2-135M-Instruct-GGUF), [360M](https://huggingface.co/bartowski/SmolLM2-360M-Instruct-GGUF) | `SmolLM2-135M-Instruct-Q8_0.gguf`, `SmolLM2-360M-Instruct-Q8_0.gguf` |

`qwen2.5-0.5b-instruct-q4_k_m.gguf` runs too, and its first answers match llama.cpp's, but the full comparison doesn't
cover it. Larger models of these families should load, and we have not tested them. Some `Q4_0` files hold a few
`Q4_1` tensors, which aren't supported. `bie inspect FILE` says whether a file can run, and why not.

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
no TLS and no limit per client. Put a reverse proxy in front of it before you open it to a network, and read
[docs/SECURITY.md](docs/SECURITY.md).

## Commands and options

```text
usage: bie <command> MODEL.gguf [text] [options]

commands
  speak      say a text with a speech model
  transcribe write down what is said in a WAV file
  chat       type with the model
  generate   answer one text and exit
  serve      run an OpenAI-compatible HTTP server for text and speech
  bench      measure prompt processing and generation
  inspect    say what is in the file
  tokenize   print the token ids of a text
  quantize   convert a model's weight matrices to Q4_0
  help       print this
  version    print the version

speak MODEL.gguf --codec FILE [text]
  --codec FILE      the decoder that makes sound of what the model says
  -o FILE           write a WAV file; without it, the sound goes to standard output as it is made
  --voice NAME      a wrong name lists them all (the first)
  --language NAME   (the model tells by the text)
  --instructions T  how to say it, for the 1.7B model
  --seed N          the same seed gives the same speech (0)
  --slots N         parts of a long text that are made at once (4)

transcribe MODEL.gguf SOUND.wav --mmproj FILE
  --mmproj FILE     the audio encoder that belongs to the model
  --language NAME   the language spoken, such as English or en (the model tells)
  --context TEXT    names and terms that may come up
  --slots N         parts of a long recording that run at once (4)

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
  --no-think        answer at once, for models that can also think first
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
  --asr FILE        also transcribe, with this model and its --mmproj FILE
  --tts FILE        also speak, with this model and its --codec FILE
  --max-audio N     largest recording in MiB (25)
  --host ADDRESS    (127.0.0.1)
  --port N          0 picks a free one (8080)
  --slots N         requests that run at once (4)
  --queue N         requests that may wait (64)
  --isolate         don't reuse cached prompts between requests, so response times give nothing away
  --id NAME         the model's name in the API (the file's name)
  --api-key-file F  clients must send the key in this file (no key)
  --cors ORIGIN     let web pages of this origin use the API, * for all (none)
  --max-body N      largest request in MiB (1)

inspect
  --all             list every key and tensor too

quantize IN.gguf OUT.gguf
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

[docs/benchmarks.md](docs/benchmarks.md#voice) says how to repeat this.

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

**On arm64**, with 4 cores of a Neoverse N2, `bie` wins except on a single core. Median tokens per second of 5 rounds,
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
- **Takes turns, doesn't listen live.** A recording has to end before it is transcribed. `bie` can't tell by itself when a
  speaker has finished, and there is no realtime (WebSocket) API.
- **WAV only,** in and out. No MP3 or Opus, no timestamps, no translation, no copying of voices.
- **Three to four voices at once in real time** on 8 vCPUs. More clients at once wait longer than the speech lasts.
- **One model of each kind per process,** loaded from local files. `bie` doesn't download models.
- **Chat is text only.** No tools, JSON mode, log probabilities, embeddings or images. The server refuses a
  request that asks for one of these, instead of ignoring it.
- **No TLS, IPv4 only.**
- **Context defaults to 4096 positions** per request, prompt and reply together. Raise it with `--ctx`, up to
  the model's own limit. A prompt that doesn't fit is refused, not cut.
- **Small test models.** The language models we test have 1.2 billion parameters or fewer. They often get facts wrong.

## Contributing

```bash
scripts/setup.sh   # Clang, Blood and the test models (1.2 GB)
blood test
```

[docs/contributing.md](docs/contributing.md) has the rules, the checks to run and how the tests work.

## License

[MIT](LICENSE)
