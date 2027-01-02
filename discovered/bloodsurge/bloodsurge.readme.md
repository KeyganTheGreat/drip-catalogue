<div align="center">

# bloodsurge

**Self-hosted, agent-first tensor and numerical compute compiler in [Blood](https://github.com/anomalyco/blood).**

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Language: Blood](https://img.shields.io/badge/language-Blood%200.0.23%E2%80%930.0.30-crimson.svg)](https://github.com/anomalyco/blood)
[![Zero Heap](https://img.shields.io/badge/runtime-zero%20heap%20%40budget-brightgreen.svg)](#architecture)

</div>

> [!WARNING]
> **[Blood](https://github.com/anomalyco/blood) is early pre-alpha and will change a lot, with no backward compatibility before 1.0.**
> Its ownership checker has [known gaps](https://github.com/anomalyco/blood/blob/main/.github/SECURITY.md#what-blood-does-and-doesnt-protect). `bloodsurge` targets Blood 0.0.23–0.0.30 and may break across Blood toolchain releases.

`bloodsurge` is a pure-Blood static compiler for **GPU-first machine learning and scientific computing**. It lowers static and parametric tensor graphs into statically scheduled **CUDA/PTX GPU kernels** orchestrated by zero-heap (`@budget(max_heap_allocs: 0)`) Blood host code, alongside optimal-C `std.simd` Blood kernels for CPU and edge targets.

- **Self-hosted in Blood (66 modules, 465 `blood test` tests):** zero Python required to build, test, verify, or compile compute graphs. Emitted Blood source can be compiled with `blood`'s LLVM backend (recommended for peak AVX2/FMA throughput) or [Forge](https://github.com/0xtlt/forge) for fast non-LLVM CPU builds.
- **Tightly complementary to [BloodSpark](https://github.com/gl00mt1t4n/bloodspark):** sits alongside/below BloodSpark's eager runtime with `src/io/bloodspark_bridge.blood` (`ModelLayers`, `pack_params`, `unpack_params`, and `Checkpoint` interop).
- **GPU-first lowering:** tiled shared-memory GEMM with epilogue fusion, vertical elementwise/reduction fusion, FlashAttention-2, grouped MoE GEMM, blockwise FP8/BF16, static arena liveness planning, and overlapped 5D distributed collectives.
- **Scientific computing & tensor ops:** first-class `f64` SIMD (`std.simd.f64x4` + FMA), LU/QR/Cholesky/SVD/Jacobi `eigh`, SPD manifold ops, differentiable RK4/Verlet ODEs, PDE stencils, sparse CSR/BSR + Krylov, forward-mode JVP/HVP, L-BFGS/Levenberg-Marquardt, radix-2 FFT/STFT, complex tensors, and implicit differentiation.

## Performance

**CPU parity** — 100k training steps (30-parameter tied residual network, `f32`, Intel Xeon AVX2, 7-trial median):

| Implementation | ns / step | vs C | vs eager |
|---|---:|---:|---:|
| BloodSpark eager | 8,601.6 | 0.008× | 1× |
| C (`-O3 -march=native`) | 68.0 | 1.00× | 126× |
| Handwritten Blood | 65.5 | 1.04× | 131× |
| C (`-O3 -ffast-math`) | 53.6 | 1.27× | 160× |
| **`bloodsurge` SIMD Blood** | **45.9** | **1.48×** | **187×** |
| Handwritten AVX2 C | 45.7 | 1.49× | 188× |

**Build time (Blood 0.0.23):** `0.27 s` (`--dev`), `0.28 s` (`--opt 3`), `1.08 s` (`--opt 3 --lto full`).

**GPU verification (Tesla T4, CUDA 13.0):** 15/15 emitted sample and transformer CUDA kernels passed (including Tensor Core `wmma`, max error `3.2e-9`). cuBLAS/FlashAttention throughput benchmarks and device runs for Milestone 3 emitters are pending.

## Quick start

```bash
# Run all 465 self-hosted Blood tests
blood test

# Build the bloodsurge CLI binary
blood build --opt 3 bloodsurge.cli.main.main -o bloodsurge

# Compile a model spec to zero-heap SIMD Blood
./bloodsurge compile examples/model.json out.blood --target blood --namespace bloodsurge_model

# Verify gradients (central finite differences, JVP-vs-VJP adjoint, NaN/Inf, @budget)
./bloodsurge verify examples/model.json

# Lower a model spec to CUDA + Blood FFI host wrapper
./bloodsurge compile examples/model.json out_gpu.blood --target cuda

# Emit a self-contained CUDA test harness (compile & run with bash scripts/test_gpu.sh)
./bloodsurge test-gpu examples/model.json --out out_test.cu

# Emit a drop-in BloodSpark interop bridge
./bloodsurge compile examples/model.json out_bridge.blood --target bridge

# Run the static arena memory planner
./bloodsurge plan-mem
```

## Architecture

| Directory | Modules | Role |
|---|---|---|
| `src/ir/` | `ir`, `validate`, `arena_planner`, `dispatcher` | Unified static IR, JSON/`bloodsurge.toml` parsers, fail-closed validator, liveness arena & 5D sharding planner |
| `src/codegen/` | `gen_simd`, `gpu_backend`, `gpu_fusion`, `gpu_harness`, `gpu_tensorcore`, `gpu_autotune` | Optimal-C `std.simd.f32x4`+FMA emitter, CUDA/PTX GEMM & vertical fusion, Tensor Core `wmma` kernels, tile/warp autotuner, `nvcc` test harness |
| `src/ml/` | `batch_optim`, `acts_losses`, `conv_norm`, `rnn_ssm`, `flash_moe`, `quant_fp8`, `muon_orth`, `rl_rollout`, `grad_ctrl`, `attention_variants`, `diffusion`, `mamba2_ssd`, `peft_adapters`, `sampling_decode`, `sparse_attn` | Batched SIMD, AdamW/Muon, Conv/Norm/Dropout, GRU/LSTM/SSM/Mamba-2, FlashAttention-2/GQA/MLA/sparse attention/MoE, FP8/BF16/LoRA/DoRA, diffusion/flow matching, speculative/top-p decoding, GAE/PPO, checkpointing |
| `src/ops/` | `tensor_ops`, `sort_topk`, `scan_reduce`, `window_layout`, `matrix_decomp`, `vision_spatial`, `complex`, `bit_quant`, `graph_scatter`, `distance_metric`, `tensor_net`, `loss_sched`, `implicit_diff`, `elemwise_math`, `conv3d_nd`, `stat_reduce`, `sinkhorn_ot`, `image_ops`, `audio_mel` | Zero-copy views & einsum, elementwise math, sort/topk, scans, reductions & stats, unfold/fold, 3D/ND conv, SVD/pinv/kron, image & audio mel ops, optimal transport, complex Wirtinger, INT8/NF4, GNN scatter, distances, Tucker/MPS, CTC/focal/dice, implicit diff |
| `src/sci/` | `linalg`, `ode_fft`, `pde`, `sparse`, `spd`, `dsp`, `optimize`, `prob`, `approx`, `autodiff_jvp`, `fft_nd`, `geometry_3d`, `fem_mesh`, `kalman_filter`, `control_lqr`, `poly_algebra` | `f64` LU/QR/Cholesky/Jacobi `eigh`, Philox PRNG, RK4/Verlet adjoints, 1D/2D/3D FFT/STFT/Biquad, PDE & FEM meshes, CSR/BSR + PCG, SPD manifold, 3D geometry/SE(3), Kalman/UKF, LQR/MPC, polynomial algebra, L-BFGS/LM, HMC, quadrature/splines, JVP/HVP |
| `src/io/` | `bloodspark_bridge`, `io_formats`, `data_loader` | BloodSpark `Linear`/`TensorPool`/`Checkpoint` bridge, native `.safetensors`/`.npy`, O(1) Feistel shuffler |
| `src/cli/` | `main`, `oracle`, `verify_cli` | CLI entry point (`compile`, `verify`, `test-gpu`, `plan-mem`), `f64` oracle, JVP/VJP & `@budget` verifier |

`benchmarks/` holds reproducible Blood and C timing harnesses (`hand.blood`, `runtime_bench.blood`, `reference.c`, `ref_best.c`). `examples/` holds sample specs (`examples/model.json`). `scripts/test_gpu.sh` compiles and runs emitted CUDA harnesses with `nvcc`.

## Sources and attribution

- **BloodSpark** (`gl00mt1t4n/bloodspark`, https://github.com/gl00mt1t4n/bloodspark, MIT License): reference Blood tensor and autograd library used for runtime baseline comparison, drop-in interoperability (`src/io/bloodspark_bridge.blood`, `benchmarks/runtime_bench.blood`), and adapted SIMD math/exponentiation helpers (`simd_exp_f32x8`, `simd_tanh_f32x8`, `pow_u64` in `src/ml/acts_losses.blood` and `src/ml/batch_optim.blood`). See [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
- **Blood programming language** (`anomalyco/blood`, https://github.com/anomalyco/blood, Blood 0.0.23–0.0.30 toolchain): host and target language, `std.simd` intrinsics, and `@budget` primitives.
- **FlashAttention-2:** Tri Dao, *FlashAttention-2: Faster Attention with Better Parallelism and Work Partitioning* (2023), https://arxiv.org/abs/2307.08691 (`src/ml/flash_moe.blood`).
- **Philox counter-based PRNG:** John K. Salmon, Mark A. Moraes, Ron O. Dror, and David E. Shaw, *Parallel Random Numbers: As Easy as 1, 2, 3* (SC '11, 2011), https://doi.org/10.1145/2063384.2063405 (`src/sci/linalg.blood`).
- **Interop & target ecosystems:** NumPy `.npy`/`.npz`, NVIDIA CUDA/PTX, Safetensors, GGUF, [Forge](https://github.com/0xtlt/forge), and optional PyTorch parity references.

## License

MIT — see [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
