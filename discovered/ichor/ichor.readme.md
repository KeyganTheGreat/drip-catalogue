<h1><img src="web/logo.svg" width="32" height="32" alt=""> Ichor</h1>

**Run Python on your own GPUs with one decorator and one binary.**

Ichor is a self-hosted, Modal-style runtime for the GPU machines you already have. Copy a single 7.7 MB file onto a Linux box, start it, and call Python functions on it from your laptop. It hands out GPUs, queues work, builds containers and serves a dashboard. Got more than one machine? The same file turns them into a cluster.

No Docker. No Kubernetes. No YAML. No cloud bill with a surprise in it.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/dashboard-dark.png">
  <img src="docs/img/dashboard-light.png" alt="The Ichor dashboard showing three nodes and 24 GPUs">
</picture>

```python
import ichor

app = ichor.App("hello")

@app.function(gpu=1)
def expensive_math(x):
    import time
    time.sleep(1)  # pretend this is deep learning
    return x * x

@app.local_entrypoint()
def main():
    print(expensive_math.remote(7))
    print(list(expensive_math.map(range(16))))
```

```bash
ichor run hello.py
```

Ichor was written in under two hours by a swarm of AI agents, in a pre-alpha language called Blood. Read [how that went](#built-by-a-swarm) and [what can go wrong](#before-you-trust-it).

[Quick start](#quick-start) · [Features](#what-you-get) · [Tour](#a-quick-tour) · [Clusters](#more-than-one-machine) · [Benchmarks](#benchmarks) · [How it works](#how-it-works) · [The swarm](#built-by-a-swarm) · [Limits](#before-you-trust-it) · [Reference](docs/REFERENCE.md) · [License](#license)

## What you get

- **Plain Python.** Decorate a function and call `.remote()`. Arguments and results can be any picklable object. Exceptions come back with their original type and traceback.
- **Fair sharing.** Each call gets the GPUs, CPU and memory it asked for. When the machine is full, calls wait in line instead of fighting.
- **Containers without Docker.** Ichor pulls images from registries, builds them and isolates each workload itself.
- **Warm workers.** Load a model once and reuse it across calls.
- **The usual plumbing.** Web endpoints, cron schedules, retries, timeouts, volumes, secrets and live logs.
- **Clusters.** One command sets up many machines over SSH, even behind a jump host. `nodes=4, gpu=8` starts a 32-GPU training job.
- **A dashboard** that shows every GPU and every call, live.
- **Tiny footprint.** The daemon starts in about 7 ms and idles at about 8 MB of memory.

## Quick start

You need an x86-64 Linux machine. NVIDIA GPUs are the point, but you can try everything with simulated ones.

### 1. Get it

```bash
curl -fsSL https://github.com/luisbebop/ichor/releases/latest/download/ichor-linux-amd64 -o ichor
sudo install ichor /usr/local/bin/ichor

git clone https://github.com/luisbebop/ichor && cd ichor   # for the examples and the client
```

The prebuilt binary needs glibc 2.35 or newer, such as Ubuntu 22.04+. To compile it yourself, see [Development](#development).

### 2. Start it

```bash
sudo ichor serve                 # uses your real GPUs
sudo ichor serve --fake-gpus 4   # or pretend you have four
```

### 3. Use it

In another terminal:

```bash
export ICHOR_TOKEN=$(sudo cat /var/lib/ichor/token)

ichor status
ichor run --gpu 1 -- nvidia-smi
ichor run examples/hello_world.py --name Ada
ichor dashboard
```

The binary carries the Python SDK inside it, so `ichor run app.py` works right away. To `import ichor` in your own scripts, or to work from a Mac, install the client. It needs Python 3.9+ and has no dependencies.

```bash
pip install ./python
```

To reach a remote machine, open an SSH tunnel and save the token:

```bash
ssh -fN -L 7070:127.0.0.1:7070 you@gpubox
cat > ~/.ichor.toml <<EOF
url = "http://127.0.0.1:7070"
token = "$(ssh you@gpubox sudo cat /var/lib/ichor/token)"
EOF
chmod 600 ~/.ichor.toml
```

## A quick tour

The calls below belong inside an `@app.local_entrypoint()` or a `with app.run():` block.

### Calling functions

```python
@app.function(gpu="A100:2", cpu=8, memory=32768, timeout=3600, retries=2)
def train(lr, epochs=10):
    ...

train.remote(0.01)                    # run and wait
call = train.spawn(0.01)              # run in the background
call.get(timeout=60)                  # collect later, or call.cancel()
list(train.map([0.1, 0.01, 0.001]))   # run many in parallel
```

`gpu` accepts a count (`2`), a model (`"H100"`) or both (`"H100:8"`). `memory` is in MiB and `timeout` is in seconds.

`ichor run app.py` cleans up when your script ends. `ichor deploy app.py` keeps the app running, and any other script can then find it with `ichor.Function.from_name("app", "train")`.

### Images

```python
image = (
    ichor.Image.debian_slim()
    .apt_install("git", "ffmpeg")
    .pip_install("torch", "transformers")
    .env({"HF_HOME": "/models"})
    .run_commands("mkdir -p /models")
)

cuda = ichor.Image.from_registry("nvidia/cuda:12.4.1-base-ubuntu22.04", add_python="3.12")

app = ichor.App("ml", image=image)
```

Images come from Docker Hub, GHCR or any other registry, including private ones. Ichor caches each step, so put the things you change often at the end. Import heavy libraries inside your functions, so your laptop doesn't need them.

### Loading a model once

```python
@app.cls(gpu=1, min_containers=1)
class Model:
    @ichor.enter()
    def load(self):
        self.model = load_my_enormous_model()   # once per container

    @ichor.method()
    def predict(self, text):
        return self.model(text)

Model().predict.remote("is this AGI?")
```

### Web endpoints and schedules

```python
@app.function()
@ichor.web_endpoint(method="POST")
def add(a: int, b: int):
    return {"sum": a + b}

@app.function(schedule=ichor.Cron("0 3 * * *"))
def nightly():
    ...
```

Endpoints live at `/e/<app>/<function>` and need your token unless you set `public=True`. `ichor.Period(minutes=15)` works if cron syntax makes you sad.

### Files and secrets

```python
vol = ichor.Volume.from_name("datasets", create_if_missing=True)
with vol.batch_upload() as batch:
    batch.put_file("train.csv", "/train.csv")

@app.function(volumes={"/data": vol}, secrets=[ichor.Secret.from_name("hf")])
def job():
    token = os.environ["HF_TOKEN"]
    return open("/data/train.csv").read()
```

Create the secret with `ichor secret set hf HF_TOKEN=...`.

### Without Python

```bash
ichor run --gpu 2 --timeout 600 -- ./my_script.sh
ichor ps
ichor logs c_42 -f
ichor cancel c_42
```

Everything is also available through a JSON [HTTP API](docs/REFERENCE.md#http-api), with Prometheus metrics at `/metrics`.

## More than one machine

```bash
ichor up --hosts gpu-01,gpu-02,gpu-03

# Private machines behind a jump host, driven from a laptop
ichor up --binary ./ichor --jump me@jump.example.com \
  --hosts 10.0.0.11,10.0.0.12 --shared-dir /shared/ichor

ichor down
```

`ichor up` copies the binary over SSH, starts everything, opens a tunnel if you need one and saves the connection. It doesn't need root. Run it again to upgrade.

```
you ──▶ coordinator ◀── gpu-01
        queue, API  ◀── gpu-02
        dashboard   ◀── gpu-03
```

The coordinator holds the queue and can live on a small CPU machine. Each GPU machine runs an agent that connects out to it. Your existing code runs unchanged and spreads across all the GPUs.

```python
@app.function(gpu=1, labels={"pool": "train"})   # or node="gpu-01"
def embed(batch): ...

@app.function(nodes=4, gpu=8, timeout=86400)     # 32 GPUs, all at once
def pretrain():
    info = ichor.cluster_info()
    subprocess.run(["torchrun", f"--nnodes={info.world_size}", f"--node-rank={info.rank}",
                    "--nproc-per-node=8", f"--master-addr={info.master_addr}",
                    f"--master-port={info.master_port}", "/shared/train.py"], check=True)
    return info.node

pretrain.remote()   # one result per node
```

- Multi-node jobs start all together or not at all. If one node fails, the rest stop.
- If someone outside Ichor is using a GPU, Ichor leaves it alone.
- If a node dies, calls with `retries` left move to another node.
- Volumes can sit on a shared filesystem, point at an existing directory, or sync through the coordinator.
- `ichor node drain gpu-01` empties a node for maintenance. You can also do it from the dashboard.

![A multi-node job in the dashboard](docs/img/dashboard-call.png)

No cluster handy? Fake one:

```bash
python3 examples/cluster/local_cluster.py -- ichor run examples/cluster/distributed.py
```

The [cluster guide](docs/CLUSTER_GUIDE.md) has the rest.

## Benchmarks

### Overhead

Measured with [`bench/runtime.py`](bench/runtime.py) on an AMD EPYC 9654 cloud VM, with the client on the same machine. The functions do nothing, so these numbers are pure Ichor.

| | One machine, processes | One machine, containers | 4 nodes on one host |
|---|---:|---:|---:|
| Daemon startup | 7 ms | 6 ms | 111 ms |
| Idle memory | 7 MB | 8 MB | 9 MB, plus 7 MB per node |
| Fresh process or container, start to finish | 1.8 ms | 6.8 ms | 3.7 ms |
| Python `.remote()` on a warm worker | 2.0 ms | 2.0 ms | 2.0 ms |
| First Python call, cold worker | 150 ms | 510 ms | 150 ms |
| Python `.map()`, 1,000 calls | 2,400/s | 2,500/s | 2,100/s |
| Raw API calls, 1,000 calls | 2,900/s | 3,000/s | 2,100/s |
| Web endpoint, one request | 1.4 ms | 1.4 ms | 3.4 ms |
| Web endpoint, 8 clients | 1,460/s | 1,420/s | 780/s |
| Send 32 MiB and get it back | 0.5 s | 0.4 s | 0.6 s |
| Memory after about 3,000 calls | 103 MB | 135 MB | 104 MB |

Pulling and unpacking `python:3.12-slim` took 2.3 seconds. Deploying it again from cache took under a millisecond.

### Real GPUs

Measured on 3 machines with 8 NVIDIA B200 GPUs each, linked by 400 Gb/s RDMA, using [`bench/gpu.py`](bench/gpu.py). Ichor ran without root in process mode.

| Test | Result |
|---|---|
| 48 single-GPU jobs, 5 s of work each, warm workers | 10.1 s on the cluster (10 s is the minimum) |
| Same batch from cold, including importing PyTorch | 29.6 s |
| Spread | All 24 GPUs busy, 16 jobs per machine |
| bfloat16 matmul per GPU | 1,470 TFLOPS |
| NCCL all-reduce, 8 GPUs in one machine | 714 GB/s |
| NCCL all-reduce, 24 GPUs across 3 machines | 380 GB/s over RDMA |
| Cancel a 24-GPU job until every GPU is free | 7 s |
| Kill an agent until its job is rerun elsewhere | 23 s, including the 15 s timeout |
| Notice a GPU taken by someone else | 4 s |

All-reduce figures are bus bandwidth for a 1 GiB tensor. Times for the batches are measured on the cluster.

To be fair, the GPUs did the hard work here. Ichor's job was to stay out of the way.

## How it works

- **One binary.** The scheduler, container runtime, registry client, HTTP API, CLI, dashboard and Python SDK all ship in `ichor`. Its only library dependency is libc.
- **Containers.** Ichor creates Linux namespaces directly, gives each container its own writable layer over the image, exposes only the assigned GPUs and enforces memory limits with cgroups.
- **Process mode.** Without root, calls run as ordinary processes and use the software on the host. Images aren't available in this mode.
- **Python.** The SDK bundles your code and turns your decorators into a JSON spec. A small runner inside each worker unpickles arguments and calls your function. Large payloads travel separately.
- **Clusters.** The coordinator is the same daemon with remote backends. Agents ask it for work over long-polling HTTP.
- **Storage.** State lives in plain files in one directory. There's no database to babysit.

## Built by a swarm

Ichor's code was written by AI coding agents working as a team.

| Run | Built | Workers | Tests green | Done |
|---|---|---:|---:|---:|
| 0.1 | Runtime, containers, scheduler, CLI | 40 | 11 min | 29 min |
| 0.2 | Python SDK, registry images, dashboard | 24 | 19 min | 36 min |
| 0.3 | Multi-node clusters | 24 | 20 min | 34 min |
| 0.3 cleanup | Leftover fixes, macOS client | 13 | | 13 min |

That's 111 minutes, 232 merges, about 100,000 lines including tests, and roughly $30 of compute.

Before each run, a supervising agent wrote a spec and a set of acceptance tests, and kept some of the tests secret. Then:

1. A lead agent designed the architecture, landed an empty skeleton and split the work into tasks.
2. Workers claimed tasks from a shared board, each in its own sandbox, and messaged each other to agree on details.
3. A merge gate built and tested every change. Anything that broke a passing test was sent back.
4. Tests on real rented GPUs ran against the latest code in the background.
5. Once the tests passed, the workers turned on each other and tried to break the code.
6. A clean checkout had to pass everything, including the secret tests. It did every time, on the first try.

Some highlights from the chat logs:

- In the first run, one batch of merges took the test suite from 5 passing to all 32.
- An agent discovered that a program in a container could simply recreate the GPU devices Ichor had hidden from it.
- Another found that returning a large result containing the word "train" was 25 times slower if your file was called `train.py`.
- Three agents filed tasks for the same fix while a fourth was already writing it. Four more then showed up to warn everyone about the duplication. Forty agents was too many.
- The lead reviewed dashboard screenshots and asked for "a bit more air."

[Read the full story](docs/SWARM.md), including what went wrong.

## Before you trust it

Ichor is an experiment. It works, and it has sharp edges.

- **Only run code you trust.** Containers keep honest jobs apart. They aren't a security boundary against hostile ones. Anyone with the token can run code on every machine.
- **No TLS.** Traffic is plain HTTP. Keep Ichor on localhost or a private network and connect through SSH.
- **Pickle.** The client unpickles whatever the server returns, so only connect to servers you trust.
- **Restarts hurt.** Restarting the daemon or coordinator fails every running call. There's one coordinator and no backup.
- **It never forgets.** Old calls, logs and uploaded payloads pile up on disk.
- **Synced volumes** are last-writer-wins. Use a shared filesystem for serious data.
- **Cached image tags** such as `latest` aren't refreshed. Pin a digest.
- **In process mode**, each call gets a temporary `HOME` and volumes appear at `$ICHOR_VOLUME_<NAME>` instead of the path you chose.
- **Hardware.** x86-64 Linux and NVIDIA only. Tested on RTX 4090, RTX 5060 Ti and B200.
- **Blood is pre-alpha.** So, in a sense, is everything here.

## Examples and docs

[`examples/`](examples) has runnable apps for [parallel maps](examples/parallel_map.py), [model serving](examples/model_serving.py), [web APIs](examples/web_api.py), [GPU sweeps](examples/gpu_jobs.py), [custom images](examples/custom_image.py), [retries](examples/errors_and_retries.py) and [multi-node PyTorch training](examples/cluster/torch_ddp.py).

| Doc | Contents |
|---|---|
| [Reference](docs/REFERENCE.md) | Every flag, option, command and route |
| [Cluster guide](docs/CLUSTER_GUIDE.md) | Setup, placement, NCCL, storage and troubleshooting |
| [The swarm](docs/SWARM.md) | How the agents built this |
| [Specs](SPEC.md) | The contracts the agents worked from ([0.2](SPEC2.md), [0.3](SPEC3.md)) |
| [Design notes](docs/ARCHITECTURE.md) | [Architecture](docs/ARCHITECTURE.md), [protocol](docs/PROTOCOL.md) and [cluster design](docs/CLUSTER.md), written by agents for agents |

## Development

Building needs [Blood](https://github.com/anomalyco/blood) 0.0.28 and Clang 16 or newer. It takes about 15 seconds on a many-core machine.

```bash
curl -fsSL https://blood-lang.org/install.sh | sh -s -- --version 0.0.28
export PATH="$HOME/.blood/bin:$PATH"

python3 tools/embed.py . && blood build ichor.main -o ichor
BLOOD_TEST_ALL_REACHING=1 blood test
ICHOR_BIN=$PWD/ichor PYTHONPATH=python pytest python/tests
PYTHONPATH=python python3 bench/runtime.py ./ichor
```

| Path | Contents |
|---|---|
| `src/` | Daemon and CLI, in [Blood](https://github.com/anomalyco/blood) |
| `python/` | SDK, worker runner and tests |
| `web/` | Dashboard, in plain HTML, CSS and JavaScript |
| `bench/` | Benchmarks |
| `tools/embed.py` | Packs the SDK and dashboard into the binary |

In Greek myth, ichor is the blood of the gods. This one is written in Blood. We'll see ourselves out.

## License

[MIT](LICENSE).

Ichor is an independent project inspired by [Modal](https://modal.com) and isn't affiliated with it. It bundles [cloudpickle](python/ichor/_vendor/cloudpickle/LICENSE).
