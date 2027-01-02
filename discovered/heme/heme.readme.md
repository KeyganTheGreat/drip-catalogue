<div align="center">

<a href="https://cameron-lyons.github.io/heme/">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/public/logo-dark.svg">
    <img src="docs/public/logo.svg" alt="Heme" width="180">
  </picture>
</a>

# Heme

Tensors, autodiff, neural networks, and pluggable GPU compute for
[Blood](https://github.com/anomalyco/blood).

[![CI](https://github.com/Cameron-Lyons/heme/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Cameron-Lyons/heme/actions/workflows/ci.yml)
[![Docs](https://github.com/Cameron-Lyons/heme/actions/workflows/docs.yml/badge.svg?branch=main)](https://github.com/Cameron-Lyons/heme/actions/workflows/docs.yml)
[![Release](https://img.shields.io/github/v/release/Cameron-Lyons/heme?color=9b111e)](https://github.com/Cameron-Lyons/heme/releases/latest)
[![License: MIT](https://img.shields.io/badge/license-MIT-9b111e)](LICENSE)
[![Blood 0.0.30](https://img.shields.io/badge/Blood-0.0.30-9b111e)](https://github.com/anomalyco/blood/releases/tag/v0.0.30)

**[Documentation](https://cameron-lyons.github.io/heme/) |
[API guide](docs/guide.md) |
[API reference](https://cameron-lyons.github.io/heme/api/) |
[GPU & HAL](docs/cuda.md) |
[Limits](docs/project/limits.md)**

</div>

Heme is an MIT-licensed tensor and neural network library written in Blood. Use
eager tensors (and define-by-run `Tape` / `GpuTape` autograd) for interactive
calculations, or record a `Graph` once and reuse it for zero-allocation
inference, reverse- and forward-mode differentiation, training, and model
export. The same graph runs on single- or multi-threaded CPU or through Heme's
pluggable **ABI v4** HAL — NVIDIA CUDA
([verified on Tesla T4, L4 and A100 GPUs](#cuda-verification-and-benchmarks)),
Apple Metal + MPS, AMD ROCm (HIP + rocBLAS), Vulkan 1.1+ compute, OpenCL 1.2+,
WebGPU, and a multi-threaded SIMD CPU HAL.

## Try it in 5 minutes

Install Blood **0.0.30** and Clang 16 or later. On ARM64 Linux and macOS, use
Clang 18 or Apple Clang 17 or later. The core CPU package (`heme`) is pure Blood
with SIMD matrix kernels, `caps: []`, zero FFI, and zero `unsafe`. It needs no
Python, GPU, or external BLAS library.

```sh
git clone https://github.com/Cameron-Lyons/heme.git
cd heme
blood pkg fetch
blood test --release
blood run
```

The [XOR example](examples/xor.blood) trains a two-layer classifier from a
fixed seed with zero heap allocations inside the warmed loop:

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
| [Stream SafeTensors, GGUF, and CSV files out of core](examples/streaming_io.blood) | `blood run demo.streaming_io.main` |
| [Train XOR on an NVIDIA GPU](examples/cuda.blood) | `make cuda && blood run demo.cuda.main` |

### CLI, foreign bindings & standalone starter

- **Command-line tool (`apps/heme/`)**: Build the `heme` CLI from the workspace
  (`make cli` → `build/heme`) with 15 subcommands:
  - **Model & format tools** (out-of-core OS `mmap` / streaming `ByteRangeSource`,
    sharded SafeTensors `index.json`, and split GGUF support): `inspect`, `verify`
    (CRC32 checkpoints, SafeTensors, GGUF, real `heme.import_onnx` ONNX graph
    validation, PyTorch `.pt`/`.pth`, NumPy `.npy`/`.npz`), `convert` (with
    `--from`, `--to`, `--quant <f32|f16|bf16|q4_0|q8_0>`, `--shard-size`, and
    ONNX/PyTorch/NPZ extraction), and `quantize` (`Q4_0`, `Q8_0`, `NF4`, `W8A8`,
    `F16`, `BF16` to GGUF or SafeTensors).
  - **LLM inference, chat & serving**: `run` / `generate` (GGUF & SafeTensors
    Llama/GPT-2, `--quantized`, `--backend PATH`, `--json-schema` & `--grammar`
    GBNF constrained decoding), `chat` (`ChatTemplate` single-turn & REPL), and
    `serve` (OpenAI-compatible HTTP/1.1 + SSE streaming server for
    `/v1/chat/completions`, `/v1/completions`, `/v1/models`, and `/health` backed
    by `LlmEngine` + `ContinuousBatchScheduler`).
  - **Training, diagnostics & Hub**: `train` / `eval` (CSV, JSONL, Parquet,
    JSON configs, checkpoint save/resume, optional `--backend`), `bench`,
    `doctor` (toolchain & HAL library auto-discovery + device probing),
    `download` (HuggingFace Hub client + SHA-256 verified local cache), `demo`
    (with optional `--backend`), and `info`.
- **Embeddable C11 & Python bindings (`bindings/c/`, `bindings/python/`)**:
  Load any Heme ABI v4.1 HAL shared library from C/C++/Rust/Go (`libheme_c` via
  `make c-bindings` or `CMakeLists.txt`) or Python (`heme` package with NumPy
  interop, full DLPack v1.0 `__dlpack__`/`from_dlpack`, eager ops, sessions,
  streams/events, and IPC handles via `make test-python`).
- **Cross-platform CMake & fuzzing (`CMakeLists.txt`, `fuzz/`)**: Build native
  HAL libraries and `heme_c` on Windows (MSVC/ClangCL `.dll`), Linux, and macOS
  with CMake, and exercise all 16 pure-Blood binary parsers plus the ABI v4.1
  C++ boundary with `make test-fuzz` (see [fuzz/README.md](fuzz/README.md)).
- **Standalone starter (`examples/starter/`)**: Copy-pasteable external Blood
  project outside the workspace manifest showing how to depend on
  `github:Cameron-Lyons/heme@v0.2.0`.

## Add Heme to a project

In a Blood project, add the pure-Blood CPU library from its workspace directory:

```sh
blood pkg add github:Cameron-Lyons/heme@v0.2.0 --path heme
```

For optional GPU/HAL execution, also add `heme.cuda` with explicit FFI opt-in:

```sh
blood pkg add github:Cameron-Lyons/heme@v0.2.0 --path cuda --name heme.cuda --allow-ffi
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

## Train a model: Blood (Heme) vs PyTorch

Call `minimize` once. Each `train_step()` evaluates the recorded gradient and
optimizer operations in place, checks proposed updates atomically for finite
values, and returns the pre-update loss. `forward_to` stops at the requested
output so inference skips the training suffix.

<table>
<tr>
<th>Blood (Heme)</th>
<th>Python (PyTorch)</th>
</tr>
<tr>
<td>

```blood
let g = heme.Graph.new()
let x = g.data(heme.Tensor.new([4, 2], [
    0.0, 0.0,  0.0, 1.0,  1.0, 0.0,  1.0, 1.0,
])?)
let y = g.data(heme.Tensor.one_hot([0, 1, 1, 0], 2)?)
let rng = std.rand.seeded(7)

let hidden = heme.Linear.new(mut g, 2, 8, mut rng)?
let output = heme.Linear.new(mut g, 8, 2, mut rng)?
let model = heme.Sequential {
    layers: [.Linear(hidden), .Tanh, .Linear(output)],
}

let logits = model.forward(mut g, x)?
let loss = g.cross_entropy(logits, y)?
g.minimize(loss, .Adam { lr: 0.05 })?

for _ in 0..200 { let _ = g.train_step()? }
g.forward_to(logits)?
assert g.read(logits)?.argmax()? == [0, 1, 1, 0]
```

</td>
<td>

```python
import torch
import torch.nn as nn

torch.manual_seed(7)
x = torch.tensor([
    [0.0, 0.0], [0.0, 1.0], [1.0, 0.0], [1.0, 1.0],
])
y = torch.tensor([0, 1, 1, 0])

model = nn.Sequential(
    nn.Linear(2, 8),
    nn.Tanh(),
    nn.Linear(8, 2),
)
opt = torch.optim.Adam(model.parameters(), lr=0.05)

for _ in range(200):
    opt.zero_grad()
    loss = nn.functional.cross_entropy(model(x), y)
    loss.backward()
    opt.step()

with torch.no_grad():
    assert model(x).argmax(dim=-1).tolist() == [0, 1, 1, 0]
```

</td>
</tr>
</table>

Prefer define-by-run autograd? Heme also provides eager `Tape` on CPU and
`GpuTape` on GPU with full layer, loss, and optimizer parity.

## Architecture

```mermaid
flowchart LR
    subgraph pure["Pure Blood core — heme (caps: [], zero FFI, zero unsafe)"]
        T["heme/tensor<br/>Dense f32 · Views · 11 DTypes<br/>Linalg · FFT · Sparse · Quant"]
        G["heme/graph<br/>Static IR · VJP/JVP · Fusion<br/>Pooled/Parallel CPU · Tape"]
        N["heme/nn & train<br/>Vision · Transformers · LLMs<br/>Optimizers · Data · Metrics"]
        IO["heme/io<br/>SafeTensors · GGUF v3 · ONNX 18"]
    end

    subgraph hal["Optional GPU & Native HAL — heme.cuda (allow_ffi: true)"]
        S["cuda/ (ABI v4)<br/>Session · GpuTape · GpuTrainer<br/>DP · ZeRO/FSDP · TP · CP · PP"]
        B["backends/ (libheme_*.so/.dylib/.dll)<br/>CUDA · Metal · ROCm · Vulkan<br/>OpenCL · WebGPU · CPU · Ref"]
        F["bindings/c & bindings/python<br/>libheme_c · NumPy · DLPack v1.0"]
    end

    T --> G --> N --> IO
    G -. "lower to HemeSpec" .-> S
    S <-->|"C ABI v4 (HEME_ABI == 4)"| B
    F <-->|"C ABI v4"| B
```

See the [Architecture map](docs/architecture.md),
[Limits](docs/project/limits.md),
[Testing](docs/project/testing.md),
[Roadmap](docs/project/roadmap.md),
[Website](docs/project/website.md), and
[Scripts](https://cameron-lyons.github.io/heme/reference/scripts) for full details.

## What is included

| Area | Capabilities |
| --- | --- |
| [Tensors, math & dtypes](docs/guide.md#tensors) | Dense `f32`, zero-copy strided `TensorView` compute (`unary`, `binary`, reductions, `matmul`), `IndexTensor`, `MaybeEmptyTensor`, 11-dtype `TypedTensor` (adding FP8 `F8E4M3`/`F8E5M2`) with native typed compute, NF4 + double quantization (`Nf4QuantizedTensor`), GPTQ/AWQ `GroupQuantizedTensor`/`GroupQuantizedLinear`, quantized GEMM (`W8A8`, `W4A16`, `Q4_0`/`Q8_0`, `QuantizedLinear`, QAT `fake_quantize_ste`), `linalg` (`svd`, `qr`, `cholesky`, `eigh`, `lu`, `solve`, `triangular_solve`, `inv`, `pinv`, `det`/`slogdet`, norms, `diag`/`trace`/`outer`/`kron`), `ComplexTensor` (`C64`/`C128`) + FFT/RFFT/STFT/ISTFT, `CooTensor`/`CsrTensor`/`CscTensor`/`Structured24Tensor` sparse matrices, `einsum`/`tensordot`, sorting/scan/mask/trig/logic/bitwise ops, and full eager NN parity |
| [Differentiation & distributions](docs/guide.md#differentiation) | Multi-dtype/integer/bool/quantized `Graph` IR (`quantized_matmul`, differentiable `linalg`/`fft`/`spmm`/`structured24_matmul`), static reverse-mode (`backward`/`vjp`), forward-mode (`jvp`/`jvp_one`), higher derivatives, `detach`, parameter freezing, persistent `.State` buffers (`Graph.buffer`), manual & automatic activation checkpointing (`checkpoint_segment`, `auto_checkpoint_plan`/`apply_auto_checkpoint`/`backward_auto_checkpointed`), complete define-by-run eager autograd (`Tape`/`Var` with full NN ops & all 21 losses, `Tape.jvp`, higher-order AD/`hvp`, `Tape.checkpoint`, and complete eager optimizers `EagerSgd`–`EagerMuon`/`EagerOptimizer`/`EagerGradScaler`/`EagerEma`), in-graph stochastic ops, and `NormalDist`/`BernoulliDist`/`CategoricalDist`/`UniformDist`/`DirichletDist` + analytical KL divergences |
| [Networks, LLM & vision](docs/guide.md#layers-and-losses) | `Linear`, `Sequential` & `Layer` enum with auto-naming/inspection, `LayerNorm`/`RMSNorm`/`BatchNorm1d`–`3d`/`GroupNorm`/`InstanceNorm`, `Dropout`/`Dropout2d`/`DropPath`, native `Conv3d` + `Conv1d`/`2d` & `ConvTranspose1d`–`3d`, 1D–3D & adaptive pools, `Upsample2d`, `PixelShuffle`/`PixelUnshuffle`, `grid_sample`, NCHW helpers, `Embedding`, ALiBi & RoPE (`Linear`/`Ntk`/`Yarn`), `SwiGLU`, `MultiHeadAttention`, `TransformerBlock`/`DecoderBlock`, `KvCache`/`StaticKvCache`/`SlidingWindowKvCache`/`QuantizedKvCache`, `PagedKvCache` (CoW) + `PrefixCache` + `ContinuousBatchScheduler`, `LoraLinear`, in-graph compressed `QloraLinear`, true sparse token-routed `MoeLayer`, bidirectional/masked `RNN`/`GRU`/`LSTM`, real-world tokenizer & model loaders (HF `tokenizer.json`, `vocab.json`+`merges.txt`, SentencePiece `.model`, GGUF tokenizer, HF `config.json`/SafeTensors/GGUF weight mapping), JSON Schema & regex FSM constrained decoding, `generate`/`generate_static` on `LlamaModel`/`Gpt2Model`, `ResNet`, `VisionTransformer`, `MambaBlock`/`LinearAttention`/`RwkvBlock`, `DiTBlock`/`UNet2d`/DDPM/DDIM/Flow-Matching, `ClipModel`/`RoPE2d`, `WeightNorm`/`SpectralNorm`/`DeformConv2d`/`SparseConv2d`, 10 activations, and 21 losses |
| [Training, data & metrics](docs/guide.md#training) | `Sgd` (Nesterov), `Adam`/`AdamW` (AMSGrad), `Rmsprop`, `Adagrad`, `Lion`, `Muon`, `Lbfgs`, mutable LR (`lr >= 0.0`), `LrSchedule`/`ExtendedLrSchedule`/`SequentialLrSchedule`/`ReduceOnPlateau`, `GradClip`, `ParamGroup`, gradient accumulation, `MultiOptimizerStep`, `Ema`, `Swa`, `AmpTrainer`/`GradScaler` (all with CRC32 state serialization), RLHF (`DpoTrainer`, `GrpoTrainer`, `PpoTrainer`, `compute_gae`, `AdaptiveKlController`), backend-agnostic `Trainer` (`TrainStepHooks`, `fit_custom`, `EarlyStopping`, `BestCheckpointTracker`, JSONL/CSV loggers, TensorBoard `tfevents` `TensorBoardWriter`, Chrome/Perfetto `ChromeTraceBuffer`), out-of-core `ByteRangeSource` + `StreamingChunkReader`, pure-Blood Parquet/Arrow IPC/WebDataset TAR/PNG/BMP/PPM/PGM/WAV codecs, double-buffered `AsyncPrefetchDataLoader`, `IndexedDataset`/`SequenceDataset`/`PrefetchDataLoader` (`LoaderCursor`), samplers, transforms, and classification/regression/NLP/vision metrics + `Running*` accumulators |
| [Runtime & inspection](docs/guide.md#runtime-and-inspection) | `DynamicGraph`, `DynamicTrainer`, `SymbolicGraph`/`ShapeBucketCache`, `RaggedTensor`/`NestedTensor`/`varlen_attention`, true runtime subgraph control flow (`cond`/`cond_lazy`, `while_loop`/`while_loop_dynamic`, `scan`/`scan_compact`), lifetime CPU buffer pooling (`plan_memory`, `forward_pooled`, `train_step_pooled`), full parallel CPU op coverage (`forward_parallel`/`train_step_parallel`/`DataParallelCpu`), `Graph.summary()`, `Graph.to_dot()`, and `Graph.profile()` (with `to_chrome_trace_json()`) |
| [Checkpoints & I/O](docs/guide.md#checkpoints-and-interchange) | CRC32 Heme checkpoints & `weights()` preserving persistent `.State` buffers, scoped `StateDict`, SafeTensors v1 (all 11 `DType`s incl. FP8) + out-of-core `ByteRangeSource` streaming on `SafeTensorsHeader`/`SafeTensorsIndex`, GGUF v3 (all 22 GGML formats) + out-of-core `GgufIndex`, and ONNX opset 18 export/import (`OnnxExportOptions`, quantized `QuantizeLinear`/`DequantizeLinear`/`MatMulInteger`/`QLinearMatMul`/`QLinearConv`, FP8/multi-dtype, `dynamic_axes`, `Conv3d`, `ConvTranspose` 1D–3D, training `Dropout`, `import_onnx_with_shapes`) |
| [GPU & HAL backends](docs/cuda.md) | ABI v4 (`HEME_ABI == 4`) device-resident `Session` (plus scoped `Session.with_open`/`Comm.with_init`) with native `storage_dtype` (13 dtypes incl. FP16/BF16/FP8/int/bool/Q4_NF4/Q4_0/Q8_0) and native `Cast`/`QMatmul`/`Conv3d`/`GroupedGemm`/`PagedAttn`/`Custom` ops, CUDA 156 zero-spill kernels (FP16/BF16 WMMA FlashAttention up to `Dh=256` + dropout/varlen/paged, FP8/W4A16/NF4/W8A8/Q4_0/Q8_0 GEMM, native Conv3d, MoE grouped GEMM), full fusion/replay/collectives parity across Apple Metal + MPS (63 kernels), AMD ROCm (HIP Graphs + cached RCCL), and Vulkan 1.1+ (11 SPIR-V shaders, 64-bit addressing, register-blocked GEMM, command-buffer replay), multi-node `ProcessGroup`, `DistributedSession`, ZeRO-1/ZeRO-2/ZeRO-3 (`FsdpSession`), Tensor/Sequence Parallelism, Ring Attention Context Parallelism, Expert Parallelism, 1F1B/Interleaved/P2P `PipelineSession` + `download`, `GpuTrainer`, and eager `GpuDevice`/`GpuTensor`/`GpuTape` |

Graphs have fixed shapes with positive axis lengths (with `DynamicGraph` /
`DynamicTrainer` / `DynamicSession`, `SymbolicGraph` / `ShapeBucketCache`, and
`RaggedTensor` for variable shapes, `Tape` / `GpuTape` for eager autograd, and
`MaybeEmptyTensor` for zero-length interchange). The CPU allocates results on
first use and reuses them across steps, or packs live intervals via
`forward_pooled` / `train_step_pooled`. Native GPU backends support up to 16
axes and share device storage across reshapes.

Run `make bench` to time nine CPU workloads on your machine. See the
[architecture map](docs/architecture.md), [API guide](docs/guide.md),
[GPU & HAL guide](docs/cuda.md), and [CPU benchmark methodology](docs/performance.md).

## API reference

The published [API reference](https://cameron-lyons.github.io/heme/api/) is
generated straight from live `blood map --docs` output on every build, organized
by subsystem (`tensor`, `graph`, `nn`, `train`, `io`, `cuda`, `cli`), so it
never drifts from the compiler. In a local checkout, query the exact same live
documentation directly from your terminal:

```sh
blood map heme/tensor/tensor.blood cuda/session.blood --docs
blood show --docs heme.Graph.minimize
blood show --docs heme.cuda.Session.open_with
```

## Repository layout

```text
heme/                        Core pure-Blood library (`heme` package, `caps: []`)
├── error.blood              Unified recoverable error taxonomy (`Error.message`)
├── property_tests.blood     Randomized cross-subsystem property tests
├── tensor/                  Dense f32 & MaybeEmptyTensor, strided TensorView compute, layout, elementwise, reduce, structural, index, sort, window, matmul, SIMD GEMM, einsum, linalg, fft, sparse, 11-dtype TypedTensor, typed_compute, quant (NF4/GPTQ/AWQ/W8A8/W4A16)
├── graph/                   Static Graph IR, multi-dtype/linalg/FFT/sparse/quant special_ops, VJP, JVP, subgraph control_flow, symbolic/bucketing, ragged/varlen, auto_checkpoint, dynamic shapes, inspect
│   ├── runtime/             CPU schedule planner, fusion matcher & fused kernels, CPU executor, pooled forward/training, full parallel CPU ops
│   └── tape/                Complete eager autograd (`Tape`/`Var`, backward VJP, JVP, higher-order AD/HVP, checkpoint, full NN ops, all 21 losses, full eager optimizers/AMP/EMA)
├── nn/                      Init, activations, Linear/Layer/Sequential, norm, dropout, eager parity
│   ├── losses/              Core losses, metric/segmentation/NLL losses, and CTC loss
│   ├── vision/              Conv 1d–3d (native 3d), ConvTranspose 1d–3d, Pool 1d–3d/adaptive, spatial resampling & NCHW helpers
│   ├── transformer/         Embeddings/RoPE/ALiBi, attention/SDPA, KvCache/Static/Sliding/Quantized, PagedKvCache/PrefixCache/ContinuousBatchScheduler, TransformerBlock/Decoder, LoRA/compressed QLoRA/sparse MoE
│   ├── rnn/                 Shared options and RNN / GRU / LSTM cells & sequence modules
│   ├── text/                BPE, WordPiece, Unigram tokenizers, HF/SentencePiece/GGUF loaders, decoding (sampling, beam, speculative), regex/JSON Schema FSM constrained decoding
│   ├── models/              ResNet, VisionTransformer, GPT-2 & Llama (HF/GGUF + generate), Mamba/LinearAttention/RWKV, DiT/UNet2d/DDPM/DDIM/Flow-Matching, CLIP/RoPE2d, WeightNorm/SpectralNorm/DeformConv2d/SparseConv2d
│   └── distributions/       Special functions/stochastic ops and differentiable probability distributions + KL
├── train/                   LR schedulers, StateDict, CRC32 checkpoints
│   ├── optimizer/           Core optimizers & minimize/MultiOptimizerStep, L-BFGS, EMA, SWA, AMP/GradScaler, RLHF (DPO/GRPO/PPO), CRC32 state codecs
│   ├── data/                Datasets/loaders, sequences/collation, out-of-core ByteRangeSource streaming, Parquet, Arrow IPC, PNG/BMP/PPM/PGM/WAV/WebDataset TAR decoders, samplers, transforms, double-buffered AsyncPrefetchDataLoader
│   ├── metrics/             Classification/regression, NLP/vision metrics, and streaming Running* accumulators
│   └── trainer/             Callbacks (EarlyStopping/BestCheckpointTracker), JSONL/CSV loggers, TensorBoard tfevents & Chrome/Perfetto exporters, backend-agnostic Trainer loop
└── io/                      Model interchange codecs grouped by format
    ├── safetensors/         SafeTensors v1 codec + out-of-core ByteRangeSource SafeTensorsHeader and sharded SafeTensorsIndex
    ├── gguf/                GGUF v3 container, all 22 GGML quant codecs (legacy/K/IQ), and out-of-core GgufIndex
    └── onnx/                Pure-Blood Protobuf codec and ONNX opset 18 export/import (quant_ops, FP8/multi-dtype, dynamic_axes, Conv3d/ConvTranspose, training Dropout)

cuda/                        Optional GPU & pluggable HAL package (`heme.cuda`)
├── api.h                    Canonical versioned C ABI v4 contract (`HEME_ABI == 4`)
├── bridge.c                 Cross-platform C11 ABI v4 loader (`dlopen` / `LoadLibraryA`)
├── abi.blood                Blood mirror of `api.h` (`Error.message`) and `extern service Native`
├── hal.blood                Pluggable HAL device discovery & `HalRegistry`
├── plan.blood               Physical device slot assignment and reshape aliasing
├── lower.blood              Graph-to-HemeSpec lowering (multi-dtype, QMatmul, Conv3d, control flow)
├── session.blood            Linear GPU `Session` (`with_open`), typed I/O, custom ops, `GpuCond`/`While`/`Scan`, `CommId`/`Comm` (`with_init`)
├── training/                `GpuAmpTrainer`, `GpuEma`, `GpuMultiStep`, `DynamicSession`, `GpuTrainer`, and eager `GpuDevice`/`GpuTensor`/`GpuTape`/`GpuSgd`/`GpuAdam`
└── distributed/             `ProcessGroup`, `DistributedSession`, `Zero1`/`Zero2DistributedSession`, `FsdpSession`, Tensor/Sequence Parallelism, Ring Attention CP, Expert Parallelism, and 1F1B/Interleaved/P2P `PipelineSession`

backends/                    Native ABI v4 implementations & host C++ tests
├── common/                  Shared C++17 schedule engine, math helpers, and lifetime buffer pool (`engine.hpp`, `math.hpp`, `pool.hpp`)
├── cuda/                    NVIDIA CUDA runtime (156 zero-spill kernels), cuBLAS/cuBLASLt FP16/BF16/FP8, DAG/Graph cache, multi-node NCCL, `fusion/`, and `kernels/` (`cast`, `conv`, `quant`, `moe`, `attention`, ...)
├── metal/                   Apple Metal + MPS ABI v4 backend (`backend.mm`, 63-kernel `kernels.metal`, plan cache, collectives)
├── rocm/                    AMD ROCm HIP + rocBLAS ABI v4 backend (`backend.hip`, wavefront-agnostic fusion, HIP Graphs, cached RCCL)
├── vulkan/                  Vulkan 1.1+ compute ABI v4 backend (`backend.cpp`, `vk_abi.h`, 11 SPIR-V `shaders/*.comp`, 64-bit addressing, replay cache)
└── tests/                   Host-side ABI v4 reference (`reference.cpp`), `abi_v4.cpp`, `vulkan_v4.cpp`, cuBLAS layout (`gemm.cpp`), and C++20 `kernels.cpp`

apps/heme/                   Subcommand CLI binary (`inspect`, `verify`, `convert`, `demo`, `info`)
examples/                    Runnable demos (incl. `streaming_io.blood`), standalone `starter/`, CPU benchmarks, and CPU–GPU parity harness (`demo` package)
scripts/                     Hygiene, ABI parity, type-rejection probes, numerical oracle, shader/MSL build helpers, lint, budget, and CUDA `ptxas` checks
docs/                        VitePress site (`docs/api/` is compiler-generated and gitignored), guides, project limits/roadmap/testing, and script reference
```

## Verification

Run `make verify` for strict lint checks, release tests, CPU examples, and
host-side native checks. A C++20 compiler and POSIX threads are needed for the
host kernel test. See [Testing](docs/project/testing.md) and
[Scripts](https://cameron-lyons.github.io/heme/reference/scripts) for what each
layer proves.

| Command | Coverage |
| --- | --- |
| `make check-hygiene` | Toolchain pin, C/Blood ABI v4 parity, Blood style, docs links, and CI workflow checks |
| `make check-lint` | Zero Blood lint errors, warnings, and advice findings under [`blood-lint.json`](blood-lint.json) (`"lexicon": true`) |
| `sh scripts/check-types.sh` | Compile-time negative probes (linear `Session`/`Comm` drop, type mismatches, capability & FFI boundaries) |
| `python3 scripts/check_oracle.py` | External Python 3 numerical and SafeTensors interchange cross-checks |
| `blood test --release` | Tensor math, linalg/FFT/sparse, finite differences, autograd, models, I/O, training, CLI (`MemFs`), and GPU reference tests |
| `blood test heme/property_tests.blood --release --seeds 1024` | Randomized products, broadcasts, permutations, and sliding windows |
| `make check-budgets` | Zero heap allocations and zero buffer copies across all nine CPU benchmarks |
| `make test-native` | Native ABI v4 conformance (`abi-v4-test`), reference parity, and host checks of cuBLAS arguments |
| `make test-kernels` | CUDA kernel bodies with synchronized C++20 host threads |
| `make test-sanitizers` | Blood VM, guard, ASan, UBSan, TSan, and native C/C++ sanitizer lanes |
| `make check-cuda` | Multi-architecture (`sm_75`–`sm_120`) `-Werror` and zero-spill `ptxas` checks across all 156 CUDA kernels |
| `make test-cuda` | Native comparisons on a real NVIDIA device, with a nonzero exit if unavailable |
| `make test-metal` / `test-rocm` / `test-vulkan` | Build and run ABI v4 & CPU–GPU parity on Apple Metal + MPS, AMD ROCm, or Vulkan 1.1+ (`vulkan-v4-test` + `demo.parity.main`) |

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
(`sm_120`) with zero register spills across all 156 kernels.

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
run these commands to repeat the checks on your GPU:

```sh
blood test --release
make -B test-cuda CUDA_ARCH=native
blood run demo.cuda.main
```

[MIT license](LICENSE)
