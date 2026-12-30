<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/vloodx.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/brand/vloodx-light.svg">
    <img src="docs/brand/vloodx-light.svg" alt="Vloodx" width="420">
  </picture>

  **Every pixel is matter.**

  [Website](https://enzovezzaro.github.io/vloodx/) · [Get started](#get-started) · [Matter Lab](#matter-lab) · [Guide](docs/README.md) · [Benchmarks](benchmarks/README.md) · [Roadmap](ROADMAP.md)
</div>

![Vloodx — the physical-pixel engine](docs/brand/banner.png)

> [!WARNING]
> **Vloodx is experimental pre-alpha software built on Blood 0.0.26.** The compiler, native APIs and simulation model can change without compatibility guarantees. Physics modules use different numerical approximations; they are not yet a fully coupled, validated scientific or engineering solver. Do not use Vloodx for safety-critical predictions. GPU simulation, a stable SDK/ABI (experimental ABI 1 is available), and complete cross-material coupling remain work in progress. Benchmark results describe the named fixtures and hardware, not guaranteed game frame rates.

Vloodx is a reusable physical-pixel engine written in [Blood](https://github.com/anomalyco/blood). Build interactive worlds from addressable matter rather than static scenery. The simulation owns the state: renders, tools and agents read the same native world. The current development source has several explicitly scoped authorities, not one universal coupled solver.

- **Addressable matter.** Stable cell identities, material state, gravity, contact, support and individual edits.
- **Native worlds.** Bounded 2D cellular and 3D voxel models, independent physical cubes, native sparse regions and separate oriented/continuous authorities. Sparse microcells and active scheduling keep local detail tractable.
- **Natural phenomena.** Native surface waves, granular materials, atmospheric water transport, [bounded mixed soil/steel/quartz and water phases](docs/NATIVE-MIXED-MATERIALS.md), with explicit numerical contracts.
- **Interactive editing.** Matter Lab exposes native state, diagnostics, topology and scene controls. Only supported native operations mutate the world.
- **Agent-ready.** CLI, local stdio MCP, native C ABI, documented capability discovery and reproducible scenarios.

## Install Vloodx

Vloodx is an **agent-first engine SDK**, with native CLI, MCP and verified skills included in the distribution. Matter Lab is an optional developer testing interface, not part of the product runtime.

Download the [v0.7.5 pre-alpha distribution](https://github.com/EnzoVezzaro/vloodx/releases/tag/v0.7.5) for macOS ARM64 or Linux x64, or use the versioned checksum-verifying user-local installer:

```sh
curl -fLO https://github.com/EnzoVezzaro/vloodx/releases/download/v0.7.5/install.sh
bash install.sh
export PATH="$HOME/.local/bin:$PATH"
vloodx doctor
vloodx simulate 48 32 120
```

### Agent-first

```sh
vloodx-agent config      # standard MCP JSON (any MCP client)
vloodx-agent setup codex # opt-in: register MCP + integration skill
# or: vloodx-agent setup claude
```

For headless native 3D automation, pipe a bounded JSON world batch into `vloodx world`; see [CLI world workflow](docs/HEADLESS-WORLD-CLI.md).

Agents can call the bundled native MCP tools `vloodx_simulate` and `vloodx_world` to create, edit, step and inspect isolated state. Development source declares 16 native tools, including `vloodx_stream` for bounded empty regions, isolated sleeping-stone pages and strictly inactive cold-liquid paging, and `vloodx_regionized` for bounded native cold regional ownership and checkpoint restart. Consult capability discovery rather than assuming the published pre-alpha package has these additions. Always query `vloodx_capabilities` for the actual version and supported world operations. See the [agent-first integration guide](docs/INTEGRATE.md) and [MCP contract](agent/mcp/README.md). Registration is explicit; the installer does not change your agent settings. Use `vloodx-agent teardown codex|claude` to remove only a registration created by the helper and left unchanged.

### Embed Vloodx in your application

Link the experimental native ABI 1 via the generated `include/vloodx-sdk.h` and `lib/libvloodx` shared library. The [actual C consumer](examples/sdk/native_consumer.c) proves create, put/erase, fixed-step, stable identity, material-buffer transfer and handle teardown. Other languages can wrap this ABI; stable bindings and package registries are future work. Vloodx can supply the native RGB and owner framebuffer; your application owns presentation, game logic and input. The SDK and local MCP use the same core, not the developer showcase.

[Read the integration and build guide →](docs/INTEGRATE.md)

## Optional developer playground: Matter Lab

Open the [hosted Matter Lab](https://enzovezzaro.github.io/vloodx/lab/): it runs the Blood engine itself in the page, compiled to WebAssembly (`scripts/build-web-engine.sh`), so there is nothing to install or connect. The page only loads the module; it is not a browser physics reimplementation. WebAssembly runs on one thread. For the multi-threaded native engine, launch the bundled testing interface with `vloodx-agent lab`, which first updates an installed engine to the latest published release (skip with `--no-update`). From source:


```sh
blood build vloodx.lab.main --release -o build/vloodx-lab
python3 studio/serve.py --port 4193
```

Open [localhost:4193](http://127.0.0.1:4193/). The local HTTP adapter forwards bounded commands to the compiled native Blood process. The UI presents simulation results, not a second physics engine.

The v0.7.0 developer preview includes the five-world/thirteen-lab library, actual Blood-rendered thumbnails, accessible tools, live resolution, and a reproducibly verified [same-world integration test](docs/evidence/2026-12-29-v070-integrated/README.md). This is still a bounded experimental engine.

Explore the native voxel scenes, granular and liquid fixtures, gravity and supports, island landscapes, hand editing, sparse fine detail, graphical diagnostics and weather controls. Every live view (including the planar rigid workshop and microscope) uses Blood for scene rasterization. The browser displays native pixel packets and forwards controls; there is no legacy renderer fallback. Live and paused rendering retain the same selected native raster resolution and detail (up to true 1920×1080 native pixels). Physical cube edge editing is available in solid-only workshops and large aligned dry landscapes. Development source also supports eligible bounded ordinary wet grids: native migration to mixed authority and subsequent 20–400 mm physical resizing retain stable IDs, centers, domain and tick. Camera zoom and fine subdivision are separate; active ocean/river hydrology, unsupported topology/phases and general large wet landscapes still reject. See [wet resize contract](docs/NATIVE-WET-RESIZE.md). The [engine-first acceptance gates](docs/ENGINE-ACCEPTANCE.md) separate reusable engine verification from the Matter Lab showcase. See the [measured render performance contract](docs/NATIVE-RENDER-PERFORMANCE.md); full-HD 60 FPS is a target, not a shipped guarantee. See [Matter Lab contract](docs/VOXEL-LAB.md) for the exact supported details.

![Native Matter Lab with the coastal plaza](docs/evidence/native/fine-fit.png)

In **Settings → Fine cubes · live**, change subdivision without resizing the landscape. At 16×, the plaza represents 599,461,888 material cells in 146,353 occupied parent records. Uniform surfaces select a level of detail. Up to 256 edited blocks are meshed at their exact pitch through 16×. This counts addressable subdivisions, not independently simulated active bodies. The 28-entry material catalogue discloses actual solver admission; sparse storage and fine-cell physics are bounded separately from coarse contact.

## Development engine qualification

Source audit: PR21 [`693ce28`](https://github.com/EnzoVezzaro/vloodx/commit/693ce284a98d3b967978e0d0eb10d23256d83a9e), not a new published release. Current native work includes:

- **Physical matter:** all 16 admitted dry solids qualified against ordinary analytical gravity and metric scaling on Linux and M2. Density-preserving resize is an external mass/energy edit, not compression. Bounded mixed water/ice/vapor, retained soil moisture and thermal ledgers remain distinct from general CFD.
- **World ownership:** exact native clocks, checkpoints and consuming authority transitions. Managed C/MCP spatial residency handles bounded empty regions, up to eight isolated sleeping-stone pages, or one strictly isolated cold floor-liquid page, with caller-owned exact packet readback. Active interacting-fluid paging is not qualified.
- **Constraints:** dry oriented owning and standalone OBB contact with bounded center/local-anchor links, angular cones and explicit tensile connector failure. Native small-strain axial elastic bars via C/SDK and MCP for four material profiles have analytical evidence; no public axial-bar C/MCP API or general continuum/plasticity/fracture claim.
- **Natural fluid research:** a separate native conservative VOF/cut-cell pressure stage now applies common pressure to actual fluid and rigid body velocity; it does not advance moving geometry/thermal state or replace the current mixed solver. Full native mixed hydrostatic qualification still fails.
- **Measured native performance:** two target-M2 runs of six actual fixed-HD native landscape fixtures pass combined p95 ≤16.667 ms (max 14.115 ms, 720 measured transactions). Latest exact 5,120-element sustained mixed 600-tick Jacobi comparison has median p95 18.511 ms, above 8.333 ms. These are specific native measurements, not delivered game FPS.

See [production readiness](docs/PRODUCTION-READINESS.md), [scientific conformance](docs/SEEDED-SCIENTIFIC-CONFORMANCE.md), [stream contract](docs/NATIVE-MIXED-STREAM-HOST.md), [axial elasticity](docs/NATIVE-AXIAL-MATERIAL-ELASTICITY.md), and [measured performance](docs/PERFORMANCE-120-PLAN.md).

Ordinary lattice water supports conservative [connected surface refill](docs/NATIVE-WATER-REFILL.md) and bounded [finite gravity-driven spillway flow](docs/NATIVE-SPILLWAY-HYDRAULICS.md). General dry fractional wetting and free-body flotation remain open [material qualification gates](docs/MATERIAL-WORLD-GATE.md). The [native high-zoom coverage contract](docs/NATIVE-HIGH-ZOOM-COVERAGE.md) documents physical geometry, exact ownership and optional SI material shading; no sustained 120 FPS claim is made. See the [measured M2 camera-motion benchmark](docs/M2-HIGH-ZOOM-CAMERA-BENCHMARK.md) for current native latency and exact fixture. The [exact demand-filled material sampling](docs/NATIVE-DEMAND-MATERIAL-SAMPLING.md) follow-up includes full-detail and lower-detail native comparisons.

## Physics

| System | Current implementation |
|---|---|
| Continuous world | Native independent cubes, owning/standalone bounded dry OBB contacts, elastic links and angular constraints |
| Discrete world | Native cellular rules, stable IDs and conservation tests |
| 3D voxels | Authored bonds, support changes, gravity/contact, cached traversal |
| Fine detail | Sparse local subdivisions and active microcells |
| Fluids | Bounded native surface waves, shallow-water and continuous solid/liquid contact; separate conservative VOF/cut-cell research, not yet owning coupled hydrostatics |
| CFD | Separate periodic 2D and native conservative 3D water reference stages; not a qualified general world CFD solver |
| Weather and thermal | Native weather, thermal/moisture ledger and bounded mixed water/ice/vapor with retained soil moisture; generalized atmosphere/phase coupling open |

The [world contract](docs/WORLD-CORE.md) and [reference solvers](docs/physics/REFERENCE-PORTS.md) describe equations, units, limitations and reproducible tests.

## Measure, don't guess

Run the native benchmark:

```sh
blood build vloodx.benchmark.main --release -o build/vloodx-bench
./build/vloodx-bench
```

100× speedup is an ambitious research objective only, not a result or release promise. Only equivalent matched workloads, physical quality, hardware and measured p50/p95/p99 may support such a claim. The next development milestones and their acceptance checks are tracked in the [native world runtime plan](docs/NATIVE-WORLD-RUNTIME.md).

See [benchmarks and methodology](benchmarks/README.md) and [independent verification of the two CI artifacts](docs/evidence/benchmarks/2026-12-29-ci-artifact-verification.md). On the AWS runner at `62752b3`, the granular median was 0.598 ms in Blood and 0.703 ms in Rust. Blood filled the sparse fixture faster, while Rust completed reads, edits and scans faster. These results describe individual kernels. The earlier Azure run is reported separately.

## Build an integration

- [Installation and SDK integration](docs/INTEGRATE.md)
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
