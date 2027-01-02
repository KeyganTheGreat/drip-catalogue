<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/vloodx.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/brand/vloodx-light.svg">
    <img src="docs/brand/vloodx-light.svg" alt="Vloodx" width="420">
  </picture>

  **Every pixel is matter.**

  [Website](https://enzovezzaro.github.io/vloodx/) · [Get started](#install-vloodx) · [Matter Lab](#optional-developer-playground-matter-lab) · [Guide](docs/README.md) · [Benchmarks](benchmarks/README.md) · [Roadmap](ROADMAP.md)
</div>

![Vloodx — the physical-pixel engine](docs/brand/banner.png)

> [!WARNING]
> **Vloodx is experimental pre-alpha software built on Blood 0.0.30.** The compiler, native APIs and simulation model can change without compatibility guarantees. Physics modules use different numerical approximations; they are not yet a fully coupled, validated scientific or engineering solver. Do not use Vloodx for safety-critical predictions. GPU simulation, a stable SDK/ABI (experimental ABI 1 is available), and complete cross-material coupling remain work in progress. Benchmark results describe the named fixtures and hardware, not guaranteed game frame rates.

Vloodx is a reusable physical-pixel engine written in [Blood](https://github.com/anomalyco/blood). Build interactive worlds from addressable matter rather than static scenery. The simulation owns the state: renders, tools and agents read the same native world. The current development source has several explicitly scoped authorities, not one universal coupled solver.

- **Addressable matter.** Stable cell identities, material state, gravity, contact, support and individual edits.
- **Native worlds.** Bounded 2D cellular and 3D voxel models, independent physical cubes, native sparse regions and separate oriented/continuous authorities. Sparse microcells and active scheduling keep local detail tractable.
- **Natural phenomena.** Native surface waves, granular materials, atmospheric water transport, [bounded mixed soil/steel/quartz and water phases](docs/NATIVE-MIXED-MATERIALS.md), with explicit numerical contracts.
- **Interactive editing.** Matter Lab exposes native state, diagnostics, topology and scene controls. Only supported native operations mutate the world.
- **Agent-ready.** CLI, local stdio MCP, native C ABI, documented capability discovery and reproducible scenarios. Development source adds [ordinary-grid native perspective frame and pick](docs/INTEGRATE.md#native-perspective-view-ordinary-3d-grid), an optical camera over the same physical world, with [corrected native selection evidence](docs/evidence/benchmarks/2026-12-29-native-perspective/independent-qualification.md) and [direct-output evidence](docs/evidence/benchmarks/2026-12-29-native-perspective/reusable-output-qualification.md).

## Install Vloodx

Vloodx is an **agent-first engine SDK**, with native CLI, MCP and verified skills included in the distribution. Matter Lab is an optional developer testing interface, not part of the product runtime.

Download the versioned [v0.9.0 pre-alpha distribution](https://github.com/EnzoVezzaro/vloodx/releases/tag/v0.9.0) for Linux x64 and Apple Silicon macOS, or see [all releases](https://github.com/EnzoVezzaro/vloodx/releases). Packages contain the native SDK, CLI and MCP; query capabilities rather than assuming an older binary has current source features.

**Linux x64 or Apple Silicon macOS (v0.9.0):**

```sh
curl -fLO https://github.com/EnzoVezzaro/vloodx/releases/download/v0.9.0/install.sh
VLOODX_VERSION=v0.9.0 bash install.sh
```

Then, on either platform:

```sh
export PATH="$HOME/.local/bin:$PATH"
vloodx doctor
vloodx simulate 48 32 120
```

For clients that support MCP bundles, the [v0.8.0 native MCPB](https://github.com/EnzoVezzaro/vloodx/releases/download/v0.8.0/vloodx-v0.8.0-native.mcpb) is available with its [SHA-256 checksum](https://github.com/EnzoVezzaro/vloodx/releases/download/v0.8.0/SHA256SUMS.mcpb.txt).

### Tidefall Earth preview

Vloodx 0.9 includes the native Tidefall developer preview for Apple Silicon. Its first two measured Earth charts cover part of Manhattan and a region in the Dominican Republic's Cordillera Central. A separate coarse global relief archive provides geographic reference, not a fully playable planet. Each private pilot player keeps a local save and can reconcile completed dry material transfers with a nearby paired player. Read the [Earth Peers guide](docs/TIDEFALL-EARTH-PEERS.md) and [actual native gameplay evidence](docs/evidence/earth-initial/README.md). No public matchmaking, unrestricted planetary terrain or Internet-scale physics is claimed.

### Agent-first

```sh
vloodx-agent config      # standard MCP JSON (any MCP client)
vloodx-agent setup codex # opt-in: register MCP + integration skill
# or: vloodx-agent setup claude
```

For headless native 3D automation, pipe a bounded JSON world batch into `vloodx world`; see [CLI world workflow](docs/HEADLESS-WORLD-CLI.md).

Agents can call the bundled native MCP tools `vloodx_simulate` and `vloodx_world` to create, edit, step and inspect isolated state. Development source declares 17 native tools (93 declared operations in the owning `vloodx_world` tool; actual operations depend on the current authority), including `vloodx_stream` for bounded empty regions, isolated sleeping-stone pages and strictly inactive cold-liquid paging, and `vloodx_regionized` for bounded native cold regional ownership, actual intra-tile fluid support, guarded ranked pre-contact union with actual v3 compression histories only when final native rows remain exact, and checkpoint restart (not arbitrary coupled halos). The new `vloodx_seeded` tool exposes a native seed-generated sparse world, real cell edits, player operations, bounded diagnostic frames and exact picking and bounded caller-owned region/checkpoint transport. These seeded operations are included in the v0.9.0 Linux package; older builds expose fewer capabilities. Always query `vloodx_capabilities` for the actual version and supported world operations. See the [agent-first integration guide](docs/INTEGRATE.md) and [MCP contract](agent/mcp/README.md). Registration is explicit; the installer does not change your agent settings. Use `vloodx-agent teardown codex|claude` to remove only a registration created by the helper and left unchanged.

### Embed Vloodx in your application

Link the experimental native ABI 1 via the generated `include/vloodx-sdk.h` and `lib/libvloodx` shared library. The [actual C consumer](examples/sdk/native_consumer.c) proves create, put/erase, fixed-step, stable identity, material-buffer transfer and handle teardown. Other languages can wrap this ABI; stable bindings and package registries are future work. Vloodx can supply the native RGB and owner framebuffer; your application owns presentation, game logic and input. The SDK and local MCP use the same core, not the developer showcase.

[Read the integration and build guide →](docs/INTEGRATE.md)

## Tidefall: a native game built with Vloodx

Tidefall uses the engine for terrain, player contacts, material state, water, and physical fragments. The current source includes persistent seeded regions and bounded physical interactions for soil, vegetation, rain, and dry bonded wood. It is a game preview, not a claim that all matter shares one universal solver.

![Tidefall native gameplay: actual fractured material and world rendering](docs/screenshots/tidefall/native-angular-tree-bending.png)

[Gameplay evidence, limitations and reproducible tests](docs/TIDEFALL-LIVING-MATTER.md) · [Open-world architecture](docs/TIDEFALL-OPEN-WORLD.md)

## Optional developer playground: Matter Lab

Open the [hosted Matter Lab](https://enzovezzaro.github.io/vloodx/lab/): it runs the Blood engine itself in the page, compiled to WebAssembly (`scripts/build-web-engine.sh`), so there is nothing to install or connect. The page only loads the module; it is not a browser physics reimplementation. WebAssembly runs on one thread. For the multi-threaded native engine, launch the bundled testing interface with `vloodx-agent lab`, which in development source first checks for the newest published engine (skip with `--no-update` or `VLOODX_NO_UPDATE=1`). From source:


```sh
blood build vloodx.lab.main --release -o build/vloodx-lab
python3 studio/serve.py --port 4193
```

Open [localhost:4193](http://127.0.0.1:4193/). The local HTTP adapter forwards bounded commands to the compiled native Blood process. The UI presents simulation results, not a second physics engine.

The v0.7.0 developer preview includes the five-world/thirteen-lab library, actual Blood-rendered thumbnails, accessible tools, live resolution, and a reproducibly verified [same-world integration test](docs/evidence/2026-12-29-v070-integrated/README.md). This is still a bounded experimental engine.

Explore the native voxel scenes, granular and liquid fixtures, gravity and supports, island landscapes, hand editing, sparse fine detail, graphical diagnostics and weather controls. Every live view (including the planar rigid workshop and microscope) uses Blood for scene rasterization. The browser displays native pixel packets and forwards controls; there is no legacy renderer fallback. Live and paused rendering retain the same selected native raster resolution and detail (up to true 1920×1080 native pixels). Physical cube edge editing is available in solid-only workshops and large aligned dry landscapes. Development source also supports eligible bounded ordinary wet grids: native migration to mixed authority and subsequent 20–400 mm physical resizing retain stable IDs, centers, domain and tick. Camera zoom and fine subdivision are separate; active ocean/river hydrology, unsupported topology/phases and general large wet landscapes still reject. See [wet resize contract](docs/NATIVE-WET-RESIZE.md). The [engine-first acceptance gates](docs/ENGINE-ACCEPTANCE.md) separate reusable engine verification from the Matter Lab showcase. See the [measured render performance contract](docs/NATIVE-RENDER-PERFORMANCE.md); full-HD 60 FPS is a target, not a shipped guarantee. See [Matter Lab contract](docs/VOXEL-LAB.md) for the exact supported details.

![Native Matter Lab with the coastal plaza](docs/evidence/native/fine-fit.png)

In **Settings → Fine cubes · live**, change subdivision without resizing the landscape. At 16×, the plaza represents 599,461,888 material cells in 146,353 occupied parent records. Uniform surfaces select a level of detail. Up to 256 edited blocks are meshed at their exact pitch through 16×. This counts addressable subdivisions, not independently simulated active bodies. The 28-entry material catalogue discloses actual solver admission; sparse storage and fine-cell physics are bounded separately from coarse contact.

## Native engine qualification

Current development source includes the following independently reviewed, scoped native capabilities. They are not a guarantee that an older pre-alpha binary has the same features.

- **Physical matter:** all 16 admitted dry solids qualified against ordinary analytical gravity and metric scaling on Linux and M2. Density-preserving resize is an external mass/energy edit, not compression. Bounded mixed water/ice/vapor, retained soil moisture and thermal ledgers remain distinct from general CFD.
- **World ownership:** exact native clocks, checkpoints and consuming authority transitions. Managed C/MCP spatial residency handles bounded empty regions, up to eight isolated sleeping-stone pages, or one strictly isolated cold floor-liquid page, with caller-owned exact packet readback. Ranked v3 regional ownership can merge admitted adjacent cohorts before cross-region support with actual native positive compression history only if every final row agrees exactly after translation; legitimate translated mismatches reject atomically. V2 remains zero historical/geometric compression only and v1 strict independent merge. Stable order, a single 120 Hz clock and exact checkpoint continuity are preserved. No unrestricted live coupled halos, active interacting-fluid paging or general proof of historical provenance. See [regional host](docs/NATIVE-REGIONIZED-HOST.md).
- **Constraints:** dry oriented owning and standalone OBB contact with bounded center/local-anchor links, angular cones and explicit tensile connector failure. Native small-strain axial elastic bars for four material profiles have analytical evidence and scoped C SDK/MCP APIs; no general continuum/plasticity/fracture claim.
- **Native fluid and isolated hydrostatic fixtures:** supported shallow owning fractional water and four isolated 120 Hz vertical float/rest/neutral/sink fixtures expose actual body pressure, stable identity, native frame/pick and validated checkpoint restart through C, MCP and CLI. The separate conservative VOF/cut-cell pressure research does not establish general connected-water buoyancy or moving-geometry coupling. See [native hydrostatic host contract](docs/NATIVE-SHALLOW-HYDROSTATIC-HOST.md).
- **Native camera:** ordinary 3D grid perspective frames and pixel picking via C, MCP and CLI return full stable IDs, material, RGB and metric depth/range. Exact-size C buffers are filled directly by scoped native row jobs. This is not a character controller or a general mixed-world perspective renderer.
- **Measured native performance:** two target-M2 runs of six actual fixed-HD native landscape fixtures pass combined p95 ≤16.667 ms (max 14.115 ms, 720 measured transactions). Latest exact 5,120-element sustained mixed 600-tick Jacobi comparison has median p95 18.511 ms, above 8.333 ms. These are specific native measurements, not delivered game FPS.

See [production readiness](docs/PRODUCTION-READINESS.md), [scientific conformance](docs/SEEDED-SCIENTIFIC-CONFORMANCE.md), [stream contract](docs/NATIVE-MIXED-STREAM-HOST.md), [axial elasticity](docs/NATIVE-AXIAL-MATERIAL-ELASTICITY.md), and [measured performance](docs/PERFORMANCE-120-PLAN.md).

Ordinary lattice water supports conservative [connected surface refill](docs/NATIVE-WATER-REFILL.md) and bounded [finite gravity-driven spillway flow](docs/NATIVE-SPILLWAY-HYDRAULICS.md). General dry fractional wetting and free-body flotation remain open [material qualification gates](docs/MATERIAL-WORLD-GATE.md). The [native high-zoom coverage contract](docs/NATIVE-HIGH-ZOOM-COVERAGE.md) documents physical geometry, exact ownership and optional SI material shading; no sustained 120 FPS claim is made. See the [measured M2 camera-motion benchmark](docs/M2-HIGH-ZOOM-CAMERA-BENCHMARK.md) for current native latency and exact fixture. The [exact demand-filled material sampling](docs/NATIVE-DEMAND-MATERIAL-SAMPLING.md) follow-up includes full-detail and lower-detail native comparisons.

### Recent measured improvements

| Matched native workload | Observed result |
|---|---|
| Sparse halo, 512 representative reads across six result classes, Linux Cloud | SDK median 29.845 → 1.189 ms (25.1×); MCP 65.534 → 24.552 ms (2.67×). Exact query results and checkpoints. [Evidence](docs/NATIVE-SPARSE-HALO-READ.md) |
| Ordinary-grid native perspective, Full-HD public C caller-owned output, Linux Cloud | Wet paired medians 24.8–26.1% lower; coast 14.0–18.3% lower. All 720 five-word frame/state receipts exact against the allocating path; low-resolution tails mixed; no FHD frame reached 16.667 ms. [Evidence](docs/evidence/benchmarks/2026-12-29-native-perspective/reusable-output-qualification.md) |

Final integrated engine `d22199d`: actual independent C/MCP/CLI ordinary-world acceptance and ten scoped host gates passed, with exact stable identities, native clocks, checkpoints and five-word perspective frames. [Full native report and reproduction](docs/evidence/2026-12-30-final-main/SUMMARY.md). In 480 matched Full-HD native C calls, direct caller-buffer median latency fell coast 416.23→360.36 ms and wet 202.39→147.44 ms, with exact frame/state parity. Common baseline comparison over 96 samples per mode retained exact checkpoints; restore median was effectively unchanged but p95 rose 3.8906→4.9314 ms and p99 6.8373→28.4543 ms. Initial tail spikes did not recur in the repeat, which still had a slower p95. Query p95 was also higher in the pooled run. See [pooled measurements](docs/evidence/2026-12-30-final-main/pooled-common.json).

These are different workloads, not a global engine speedup, delivered game FPS, or proof of the 120 FPS/100× research targets. The scoped native perspective historical qualification passed 531/531 native tests. Final engine measurements used the prior 0.7.5 version identifier before the 0.8.0 version/documentation change; release-package verification is separate.

## Vloodx: Faultline — presentation film

[![Vloodx Faultline — watch the 22-second Bloodshot presentation](docs/media/vloodx-faultline-poster.png)](https://enzovezzaro.github.io/vloodx/media/vloodx-presentation.mp4)

Original 22-second presentation, rendered in Bloodshot (commit `c6153d6`), 1920×1080 at 60 FPS. Real native engine captures from earlier source and clearly labeled conceptual sections illustrate the engine's direction; this film is not a v0.8.0 performance benchmark or a gameplay claim. [Film verification](docs/evidence/VLOODX-FAULTLINE-VERIFICATION.json). [Download the MP4 from the v0.8.0 release](https://github.com/EnzoVezzaro/vloodx/releases/download/v0.8.0/vloodx-presentation.mp4).

## Physics

| System | Current implementation |
|---|---|
| Continuous world | Native independent cubes, owning/standalone bounded dry OBB contacts, elastic links and angular constraints |
| Discrete world | Native cellular rules, stable IDs and conservation tests |
| 3D voxels | Authored bonds, support changes, gravity/contact, cached traversal |
| Fine detail | Sparse local subdivisions and active microcells |
| Fluids | Bounded native surface waves, shallow-water and continuous solid/liquid contact; separate conservative VOF/cut-cell research, plus bounded four-fixture isolated hydrostatic vertical owner; not general connected-water or coupled 3D hydrostatics |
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
