<div align="center">

<img src="assets/icon.svg" width="64" height="64" alt="">
<h1>bloodsoup</h1>

</div>

bloodsoup is a drop-in replacement for [mediasoup](https://mediasoup.org)'s media worker, written in [Blood](https://blood-lang.org). It used less CPU and memory in our loopback tests. Your app, mediasoup's Node library and your clients stay the same.

> [!WARNING]
> Blood is pre-alpha. Nobody has audited bloodsoup, and it has never carried production traffic. Use it only for calls you can afford to lose.

[Build the worker](#build), then start your app with it from the repo root.

```sh
MEDIASOUP_WORKER_BIN=$PWD/build/bloodsoup-worker node your-app.js
```

To switch just one worker, use `mediasoup.createWorker({ workerBin: "…/bloodsoup-worker" })`.

bloodsoup runs on Linux x86-64 and ARM64. On ARM64 it has passed the tests, but no browser has called through it. mediasoup's Rust crate links its worker into the app, so it can't use this binary.

## Results

We ran the same traffic through mediasoup 3.32.1 on loopback with AES-GCM, changing only the worker. Packets arrive one at a time, about as browsers send them. We divided each worker's CPU time by the number of packets received.

| Publishers × subscribers | mediasoup | bloodsoup | CPU reduction | Slowest 1% of packets | Memory |
| --- | --- | --- | --- | --- | --- |
| 4 × 4, video | 54.7 µs | 39.1 µs | 1.4× less | 0.7 → 1.5 ms | 19.2 → 9.2 MB |
| 10 × 10, video | 38.9 µs | 28.8 µs | 1.4× less | 2.5 → 2.5 ms | 42.3 → 10.7 MB |
| 10 × 10, audio | 41.0 µs | 27.3 µs | 1.5× less | 1.8 → 1.5 ms | 22.8 → 9.1 MB |
| 1 × 60, video | 33.7 µs | 26.0 µs | 1.3× less | 4.5 → 3.4 ms | 44.8 → 10.7 MB |
| 20 × 30, video | 15.8 µs, lost 22% | 13.5 µs, lost none | 1.2× less | 1,315 → 4.8 ms | 136 → 14.7 MB |
| 1 × 300, video | 19.2 µs, lost 36% | 12.3 µs, lost none | 1.6× less | 735 → 19 ms | 125 → 15.8 MB |

The last two columns read mediasoup → bloodsoup. "Slowest 1%" is the time from publisher to subscriber that 99% of packets stay under.

bloodsoup saves the most when a whole video frame arrives at once, as from another server. That is its best case:

| Whole frames at once | mediasoup | bloodsoup | CPU reduction |
| --- | --- | --- | --- |
| 4 × 4 | 45.1 µs | 16.5 µs | 2.7× less |
| 10 × 10 | 37.8 µs | 12.8 µs | 3.0× less |
| 1 × 60 | 32.4 µs | 7.6 µs | 4.3× less |
| 20 × 30 | 16.2 µs, lost 14% | 9.1 µs, lost none | 1.8× less |
| 1 × 300 | 18.0 µs, lost 31% | 6.4 µs, lost none | 2.8× less |

These are medians of seven rounds, alternating workers on a shared x86-64 machine with 8 virtual cores. Trust the ratios more than the times. With a dedicated core, mediasoup would lose fewer packets. Both tables are from loopback.

### On ARM64

The same traffic on an Apple M4 running Linux, against mediasoup 3.34.1:

| Publishers × subscribers | One at a time | CPU reduction | Whole frames at once | CPU reduction |
| --- | --- | --- | --- | --- |
| 4 × 4, video | 3.18 → 2.55 µs | 1.2× less | 2.58 → 1.10 µs | 2.3× less |
| 10 × 10, video | 2.71 → 2.12 µs | 1.3× less | 2.46 → 0.90 µs | 2.7× less |
| 10 × 10, audio | 2.34 → 1.70 µs | 1.4× less | | |
| 1 × 60, video | 2.49 → 2.00 µs | 1.2× less | 2.38 → 0.65 µs | 3.6× less |
| 20 × 30, video | 2.52 → 2.18 µs | 1.2× less | 2.33 → 0.74 µs | 3.1× less |
| 1 × 300, video | 2.24 → 2.11 µs | 1.1× less | 1.93 → 0.67 µs | 2.9× less |

All cells read mediasoup → bloodsoup. These are medians of five rounds, seven for 1 × 300 one at a time, where an earlier run of five showed a gain of only 1%. Every worker ran on the same fast core. No worker used more than a fifth of it and none lost packets, so this does not show where either reaches its limit. The slowest 1% of packets took about as long or less with bloodsoup, except one at a time in 4 × 4: 50 → 81 µs. bloodsoup used 9–16 MB under load, mediasoup 19–136 MB.

### Over a real network

The same M4 on Wi-Fi, with the traffic coming from and going to a Raspberry Pi 5 on wired gigabit:

| Publishers × subscribers | One at a time | CPU reduction | Whole frames at once | CPU reduction |
| --- | --- | --- | --- | --- |
| 4 × 4, video | 3.85 → 2.82 µs | 1.4× less | 3.14 → 1.91 µs | 1.6× less |
| 10 × 10, video | 2.90 → 1.95 µs | 1.5× less | 2.58 → 1.41 µs | 1.8× less |
| 10 × 10, audio | 4.02 → 2.64 µs | 1.5× less | | |
| 1 × 60, video | 3.53 → 2.39 µs | 1.5× less | 2.35 → 1.16 µs | 2.0× less |

These are medians of five rounds against mediasoup 3.34.1. Neither worker lost a packet. Delay was that of the Wi-Fi, 2 ms at the median and 5–13 ms for the slowest 1%, with no steady difference between the two. This is one Wi-Fi card at light load, at most 6% of a core. Wired server cards are still unmeasured.

### At full load

How many subscribers one M4 core serves before 1 packet in 1000 is lost or the slowest 1% take 50 ms, over loopback:

| Publishers | mediasoup | bloodsoup | | Memory there |
| --- | --- | --- | --- | --- |
| 10, video | 280 | 920 | 3.3× more | 624 → 62 MB |
| 10, audio | 620 | 3,120 | 5× more | 592 → 189 MB |
| 1, video | 960 | 3,360 | 3.5× more | 497 → 79 MB |

A busy bloodsoup finds more packets waiting and sends them together, so it saves more than at light load. Each figure is the best of three searches against mediasoup 3.34.1. Other programs disturbed some of them, two of the three for audio, where the lowest were 390 and 2,480.

Over the Wi-Fi link both workers stopped at about 90 subscribers for video and 270 for audio, because the network was full, not the core.

bloodsoup uses 5.0 MB at idle versus mediasoup's 11.2 MB. Its binary is 1.1 MB versus 9.7 MB. bloodsoup uses the system's OpenSSL for DTLS and SRTP. mediasoup ships its own.

## How it works

bloodsoup reads the packets already waiting on a socket and stores them once per stream. It then sends each subscriber's packets together using UDP segmentation offload (GSO). It never waits for a batch to fill, so a lightly loaded worker saves less.

[Design and benchmark method](docs/design.md)

## Compatibility

bloodsoup passed all of mediasoup's Node tests for 3.32.2 (215 of 215) and 3.34.1 (216 of 216).

- WebRTC, plain, pipe and direct transports, and `WebRtcServer`, over UDP and TCP, IPv4 and IPv6
- Simulcast and SVC for VP8, VP9, H.264 and AV1, and bandwidth estimation both ways
- SRTP with AES-GCM and AES-CM, DTLS 1.2, ICE-lite, SCTP data channels
- Audio level and active speaker observers, stats, dumps and trace events

The workers differ in how they pick video layers, pace packets and recover from loss. See [differences from mediasoup](docs/design.md#differences-from-mediasoup).

## Build

Needs Blood 0.0.19, Clang 16 or newer, `ld.lld`, and OpenSSL 3 or 4 with its headers.

```sh
. tools/env.sh
blood test
blood build soup.main -o build/bloodsoup-worker
```

## Check it yourself

`$MS` is a `node_modules` directory with `mediasoup` in it.

```sh
# mediasoup's own tests. MEDIASOUP_SRC is a checkout of it with generated FlatBuffers code.
MEDIASOUP_SRC=path/to/mediasoup tools/upstream.sh

# Test a call under attack, then check for leaks.
node tools/hostile.cjs $MS/mediasoup build/bloodsoup-worker 60
node tools/soak.cjs $MS/mediasoup build/bloodsoup-worker 10

# A call between two Chromium pages; add browser=firefox for Firefox. $MS also needs
# mediasoup-client, esbuild and playwright.
node tools/browser.cjs $MS build/bloodsoup-worker codec=vp9 mode=svc

# Compare CPU, delay and memory over five rounds per worker. room:burst sends whole frames at once.
clang -O2 -o build/load bench/load.c -lcrypto -lpthread
node bench/run.cjs $MS/mediasoup "$PWD/build/load" room 5 \
  mediasoup=$MS/mediasoup/worker/out/Release/mediasoup-worker bloodsoup="$PWD/build/bloodsoup-worker"
```

## License

[ISC](LICENSE), like mediasoup.
