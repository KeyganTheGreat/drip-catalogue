# Heme

Heme is an MIT-licensed tensor and neural network library for
[Blood](https://github.com/anomalyco/blood). Use eager tensors for calculations
or record a graph once and reuse it for inference, reverse-mode differentiation
and training. The same graph runs on the CPU or an optional CUDA backend
[verified on Tesla T4, L4 and A100 GPUs](#cuda-verification-and-benchmarks).

## Try it

Install Blood **0.0.26** and Clang 16 or later. The CPU implementation is
pure Blood with SIMD matrix kernels. It needs no Python, GPU or external
BLAS library.

```sh
git clone https://github.com/Cameron-Lyons/heme.git
cd heme
blood pkg fetch
blood test
blood run
```

The [XOR example](examples/xor.blood) trains a two-layer classifier from a
fixed seed. A CPU run gives the following output.

```text
step 0    loss 0.71928614
step 50    loss 0.0045820987
step 100    loss 0.0010848565
step 150    loss 0.0006637146
step 200  loss 0.000454086
predicted [0, 1, 1, 0]
```

| Example | Run from this checkout |
| --- | --- |
| [Train XOR with Adam](examples/xor.blood) | `blood run` |
| [Learn stripe orientation from noisy mini-batches](examples/stripes.blood) | `blood run demo.stripes.main` |
| [Save and resume a SafeTensors checkpoint](examples/checkpoint.blood) | `blood run demo.checkpoint.main` |
| [Train XOR on an NVIDIA GPU](examples/cuda.blood) | `make cuda && blood run demo.cuda.main` |

## Add Heme to a project

In a Blood project, add the CPU library from its workspace directory.

```sh
blood pkg add github:Cameron-Lyons/heme@v0.1.1 --path heme
```

This complete program differentiates the sum of squares. Replacing the input
and running the graph again evaluates the same derivative at a new point.

```blood
namespace example

pub fn main() fails { heme.Error } {
    let g = heme.Graph.new()
    let x = g.input(heme.Tensor.new([3], [1.0, -2.0, 3.0])?)
    let squares = g.square(x)?
    let loss = g.sum(squares)?
    let dx = g.backward(loss)?.get(x)?

    g.forward()?
    assert g.read(loss)?.item()? == 14.0
    assert g.read(dx)?.data().eq([2.0, -4.0, 6.0])

    g.assign(x, heme.Tensor.ones([3])?)?
    g.forward()?
    assert g.read(dx)?.data().eq([2.0, 2.0, 2.0])
}
```

## Train a model

```blood
let g = heme.Graph.new()
let x = g.data(heme.Tensor.new([4, 2], [
    0.0, 0.0,  0.0, 1.0,  1.0, 0.0,  1.0, 1.0,
])?)
let y = g.data(heme.Tensor.one_hot([0, 1, 1, 0], 2)?)
let rng = std.rand.seeded(7)
let hidden = heme.Linear.new(mut g, 2, 8, mut rng)?
let output = heme.Linear.new(mut g, 8, 2, mut rng)?
let model = heme.Sequential { layers: [.Linear(hidden), .Tanh, .Linear(output)] }
let logits = model.forward(mut g, x)?
let loss = g.cross_entropy(logits, y)?
g.minimize(loss, .Adam { lr: 0.05 })?

for _ in 0..200 { let _ = g.train_step()? }
g.forward_to(logits)?
assert g.read(logits)?.argmax()? == [0, 1, 1, 0]
```

Call `minimize` once. Each step evaluates the recorded gradient and optimizer
operations, checks the proposed updates for finite values and returns the
pre-update loss. `forward_to` stops at the requested output so inference can
skip the training operations.

## What is included

| Area | Operations |
| --- | --- |
| [Tensors](docs/guide.md#tensors) | Dense row-major `f32`, scalars, broadcasting, reshape, permutations, dot products, batched matrix multiplication, reductions and stable softmax |
| [Differentiation](docs/guide.md#differentiation) | Reverse mode, explicit vector–Jacobian products, higher derivatives, gradient accumulation on shared paths and detachment |
| [Networks](docs/guide.md#layers-and-losses) | Linear layers, NHWC convolutions, average pooling, layer normalization, full and causal multi-head attention, activations and losses |
| [Training](docs/guide.md#training) | Seeded initialization, SGD with momentum, Adam, decoupled weight decay and SafeTensors checkpoints |
| [CUDA](docs/cuda.md) | Device-resident sessions, cuBLAS matrix products and custom kernels for the other graph operations |

Graphs have fixed shapes with positive axis lengths. The CPU allocates
results on first use and reuses them across steps. CUDA supports up to 16
axes and shares device storage across reshapes.

Run `make bench` to time nine CPU workloads on your machine. See the
[benchmark results and methodology](docs/performance.md), [API guide](docs/guide.md)
and [CUDA setup](docs/cuda.md).

## Repository layout

```text
heme/                     Core pure-Blood library (`heme` package)
├── error.blood           Unified recoverable error taxonomy
├── tensor/               Dense f32 storage, strides, elementwise, reductions, SIMD GEMM, sliding windows
├── graph/                Static graph IR, op builders, reverse-mode autodiff, CPU plan/fusion/runtime, SIMD fused kernels
├── nn/                   Linear, LayerNorm, Conv2d, AvgPool2d, SelfAttention, Sequential, losses
├── train/                SGD/Adam/AdamW optimizers and SafeTensors checkpoints
└── property_tests.blood  Randomized cross-subsystem property tests

cuda/                     Optional NVIDIA GPU backend (`heme.cuda` package)
├── abi.blood             Blood mirror of native/api.h status codes, opcodes and FFI service
├── plan.blood            Physical device slot assignment and reshape aliasing
├── lower.blood           Graph-to-HemeSpec schedule lowering
├── session.blood         Linear GPU session lifecycle and host transfers
├── bridge.c              Thin C11 dlopen/dlsym loader
├── native/               CUDA runtime, cuBLAS/cuBLASLt dispatch, DAG scheduler, Graph cache, fusion/ and kernels/
└── tests/                Host-side reference backend, cuBLAS layout and C++20 kernel tests

examples/                 Runnable demos, CPU benchmarks and CPU–GPU parity harness
docs/                     API guide, CUDA architecture/setup and CPU benchmark methodology
```

## Verification

Run `make verify` for strict lint checks, release tests, CPU examples, and
host-side native checks. A C++20 compiler and POSIX threads are needed for the
host kernel test.

| Command | Coverage |
| --- | --- |
| `make check-lint` | Zero Blood lint errors, warnings, and advice findings under [`blood-lint.json`](blood-lint.json) (`"lexicon": true`) |
| `blood test --release` | Tensor math, finite differences, model training, checkpoint validation, and allocation budgets |
| `blood test heme/property_tests.blood --release --seeds 1024` | Randomized products, broadcasts, permutations, and sliding windows |
| `make check-budgets` | Zero heap allocations and zero buffer copies across all nine CPU benchmarks |
| `make test-native` | Native interface comparisons and host checks of cuBLAS arguments |
| `make test-kernels` | CUDA kernel bodies with synchronized C++20 host threads |
| `make test-sanitizers` | Blood VM, guard, ASan, UBSan, TSan, and native C/C++ sanitizer lanes |
| `make check-cuda` | Multi-architecture (`sm_75`–`sm_120`) `-Werror` and zero-spill `ptxas` checks |
| `make test-cuda` | Native comparisons on a real NVIDIA device, with a nonzero exit if unavailable |

### CUDA verification and benchmarks

On December 28, 2026, Heme passed all 54 CPU tests, the
[CPU–GPU comparisons](examples/parity.blood), 258 double-precision reduction and
log-softmax shape checks, transpose/broadcast/graph-capture semantics checks and
the [CUDA XOR example](examples/cuda.blood) (`loss 0.7192862 → 0.00045408073`,
`predicted [0, 1, 1, 0]`) on three NVIDIA GPU architectures in Google Colab with
Blood 0.0.25, CUDA 13.0 (`nvcc 13.0.88`) and NVIDIA driver `580.82.07`:

- **NVIDIA Tesla T4** (`sm_75`, 15 GB)
- **NVIDIA L4** (`sm_89`, 23 GB)
- **NVIDIA A100-SXM4-40GB** (`sm_80`, 40 GB)

The CUDA backend also compiles cleanly for Hopper (`sm_90`) and Blackwell
(`sm_120`) with zero register spills across all kernels.

Paired 10-round alternating benchmarks (31 warmed samples per round, 27,900
verified timings total) comparing the optimized CUDA backend (CUDA Graph replay,
zero-spill kernel fusion, warp-shuffle/two-stage/coalesced reductions, tiled 2D
transposes and `float4` vectorized ops) against the initial CUDA implementation:

| Workload | Tesla T4 (µs) | NVIDIA L4 (µs) | NVIDIA A100 (µs) |
| --- | ---: | ---: | ---: |
| `matmul_128` | 16.33 → 10.37 (1.57×) | 18.07 → 11.93 (1.51×) | 19.58 → 13.31 (1.47×) |
| `matmul_1024` | 343.54 → 335.56 (1.02×) | 154.90 → 151.85 (1.02×) | 141.62 → 137.01 (1.03×) |
| `matmul_2048` | 3,640.13 → 3,625.66 (1.00×) | 928.18 → 935.24 (0.99×) | 989.44 → 981.24 (1.01×) |
| `batched_32x128` | 57.52 → 48.77 (1.18×) | 31.68 → 27.88 (1.14×) | 41.96 → 36.47 (1.15×) |
| `shared_32x128` | 49.86 → 41.79 (1.19×) | 32.15 → 24.86 (1.29×) | 30.42 → 23.94 (1.27×) |
| `bias_4096x1024` | 167.25 → 148.31 (1.13×) | 87.07 → 22.07 (3.95×) | 66.25 → 31.01 (2.14×) |
| `transpose_8x512x512` | 121.82 → 78.23 (1.56×) | 58.96 → 14.87 (3.97×) | 36.59 → 14.82 (2.47×) |
| `mean_4096x1024` | 193.39 → 131.63 (1.47×) | 104.63 → 72.93 (1.43×) | 24.18 → 14.76 (1.64×) |
| `softmax_4096x64` | 483.61 → 16.36 (29.6×) | 263.54 → 10.84 (24.3×) | 38.08 → 12.90 (2.95×) |
| `softmax_4096x1024` | 697.75 → 237.65 (2.94×) | 336.80 → 67.76 (4.97×) | 88.37 → 49.74 (1.78×) |
| `layernorm_1024x1024` | 319.80 → 205.79 (1.55×) | 153.79 → 63.37 (2.43×) | 110.20 → 33.93 (3.25×) |
| `conv3x3_backward` | 1,234.52 → 233.69 (5.28×) | 709.20 → 89.65 (7.91×) | 447.81 → 83.19 (5.38×) |
| `attention_4x128x256` | 734.66 → 252.22 (2.91×) | 397.40 → 103.08 (3.86×) | 199.16 → 125.08 (1.59×) |
| `adam_batch32` | 425.17 → 147.73 (2.88×) | 330.11 → 84.89 (3.89×) | 412.94 → 100.48 (4.11×) |
| `adam_batch512` | 665.40 → 330.32 (2.01×) | 431.38 → 166.83 (2.59×) | 558.21 → 174.23 (3.20×) |

At batch 512, Adam training throughput rose to **1.55M examples/s** on Tesla T4,
**3.07M examples/s** on NVIDIA L4, and **2.94M examples/s** on NVIDIA A100.

With the [CUDA toolkit installed](docs/cuda.md#build-and-run-on-linux),
run these commands to repeat the checks on your GPU.

```sh
blood test --release
make -B test-cuda CUDA_ARCH=native
blood run demo.cuda.main
```

[MIT license](LICENSE)
