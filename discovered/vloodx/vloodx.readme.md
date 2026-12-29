<div align="center">
  <img src="docs/brand/vloodx.svg" alt="Vloodx" width="380">

  **Every pixel is matter.**

  [Website](https://enzovezzaro.github.io/vloodx/) · [Get started](#get-started) · [Matter Lab](#matter-lab) · [Guide](docs/README.md) · [Benchmarks](benchmarks/README.md) · [Roadmap](ROADMAP.md)
</div>

![Vloodx — the physical-pixel engine](docs/brand/banner.png)

> [!WARNING]
> **Vloodx is experimental pre-alpha software built on Blood 0.0.26.** The compiler, native APIs and simulation model can change without compatibility guarantees. Physics modules use different numerical approximations; they are not yet a fully coupled, validated scientific or engineering solver. Do not use Vloodx for safety-critical predictions. GPU simulation, a stable SDK/ABI, and complete cross-material coupling remain work in progress. Benchmark results describe the named fixtures and hardware, not guaranteed game frame rates.

Vloodx is a reusable physical-pixel engine written in [Blood](https://github.com/anomalyco/blood). Build interactive worlds from addressable matter rather than static scenery. The simulation owns the state: renders, tools and agents read the same native world.

- **Addressable matter.** Stable cell identities, material state, gravity, contact, support and individual edits.
- **Native worlds.** Bounded 2D cellular and 3D voxel models, plus a separate scalar continuous-motion prototype. Sparse microcells and active scheduling keep local detail tractable.
- **Natural phenomena.** Native surface waves, granular materials, atmospheric water transport and thermal phase-change reference kernels, with explicit numerical contracts.
- **Interactive editing.** Matter Lab exposes native state, diagnostics, topology and scene controls. Only supported native operations mutate the world.
- **Agent-ready.** CLI, stdio MCP, documented capabilities and reproducible scenarios.

## Get started

Install [Blood](https://github.com/anomalyco/blood#get-started) and use the project-pinned toolchain. Then:

```sh
git clone https://github.com/EnzoVezzaro/VLOODX.git
cd VLOODX
blood --version
./scripts/validate.sh
./build/vloodx doctor
./build/vloodx simulate 48 32 120
```

The checked-in pin is Blood `0.0.26`. The current validation workflow also uses Python 3 and Node.js for test transport and replay checks. Read the [toolchain decision](docs/decisions/0001-blood-toolchain.md) before changing compiler versions.

Or paste into your coding agent:

```text
Read VLOODX/AGENTS.md and docs/README.md. Use the pinned Blood toolchain.
Build, run the native tests, and open Matter Lab. Verify an actual
simulation before claiming a feature or performance result.
```

## Matter Lab

```sh
blood build vloodx.lab.main --release -o build/vloodx-lab
python3 studio/serve.py --port 4193
```

Open [localhost:4193](http://127.0.0.1:4193/). The local HTTP adapter forwards bounded commands to the compiled native Blood process. The UI presents simulation results, not a second physics engine.

The v0.7.0 developer preview includes the five-world/thirteen-lab library, actual Blood-rendered thumbnails, accessible tools, live resolution, and a reproducibly verified [same-world integration test](docs/evidence/2026-12-29-v070-integrated/README.md). This is still a bounded experimental engine.

Explore the native voxel scenes, granular and liquid fixtures, gravity and supports, island landscapes, hand editing, sparse fine detail, graphical diagnostics and weather controls. The default 3D view uses Blood for projection, shading, depth, picking and rasterization. The browser displays the frame and forwards controls. The legacy reference views, grain microscope and rigid workshop use separate presentation paths. See [Matter Lab contract](docs/VOXEL-LAB.md) for the exact supported details.

![Native Matter Lab with the coastal plaza](docs/evidence/native/fine-fit.png)

In **Settings → Fine cubes · live**, change subdivision without resizing the landscape. At 16×, the plaza represents 599,461,888 material cells in 146,353 occupied parent records. Uniform surfaces select a level of detail. Up to 256 edited blocks are meshed at their exact pitch through 16×. The sparse chunk prototype and 24-material catalog are separate from the lab's coarse contact solver.

## Physics

| System | Current implementation |
|---|---|
| Continuous world | Scalar SoA storage, material-aware free contacts |
| Discrete world | Native cellular rules, stable IDs and conservation tests |
| 3D voxels | Authored bonds, support changes, gravity/contact, cached traversal |
| Fine detail | Sparse local subdivisions and active microcells |
| Fluids | Native bounded surface-wave and hydro reference models |
| CFD | Separate periodic 2D incompressible reference solver |
| Weather and thermal | Native atmosphere/phase reference models; partial voxel coupling |

The [world contract](docs/WORLD-CORE.md) and [reference solvers](docs/physics/REFERENCE-PORTS.md) describe equations, units, limitations and reproducible tests.

## Measure, don't guess

Run the native benchmark:

```sh
blood build vloodx.benchmark.main --release -o build/vloodx-bench
./build/vloodx-bench
```

The next development milestones and their acceptance checks are tracked in the [native world runtime plan](docs/NATIVE-WORLD-RUNTIME.md).

See [benchmarks and methodology](benchmarks/README.md) and [independent verification of the two CI artifacts](docs/evidence/benchmarks/2026-12-29-ci-artifact-verification.md). On the AWS runner at `62752b3`, the granular median was 0.598 ms in Blood and 0.703 ms in Rust. Blood filled the sparse fixture faster, while Rust completed reads, edits and scans faster. These results describe individual kernels. The earlier Azure run is reported separately.

## Build an integration

- [Architecture](ARCHITECTURE.md) and [engine platform plan](docs/ENGINE-PLATFORM-PLAN.md)
- [Material contract](docs/physics/MATERIAL-CONTRACT.md) and [port attribution](docs/physics/PORT-ATTRIBUTION.md)
- [Reference engine comparison](docs/ALTERNATIVE-ENGINE-COMPARISON.md)
- [CLI and agent integration](agent/README.md)
- [MCP quickstart and schema](agent/mcp/README.md)
- [Agent skills](agent/skills/README.md)
- [Roadmap](ROADMAP.md)
- [Contributing](CONTRIBUTING.md)

## Sponsorship

[![Sponsor Vloodx — advertising placement available](docs/brand/sponsor-banner.png)](https://github.com/EnzoVezzaro)

This is an available sponsorship placement, not a paid endorsement or current sponsor. Contact the maintainer to discuss supporting future open-source development.

## License

[MIT](LICENSE). Dependencies retain their own licenses. See [third-party notices](THIRD-PARTY-NOTICES.md).

Vloodx is an independent project built using Blood. It is not affiliated with or endorsed by Anomaly.
