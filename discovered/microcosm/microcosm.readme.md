# Microcosm — a native WorldBox-style god simulator in Blood

Microcosm is a god simulator written in [Blood](https://github.com/anomalyco/blood) on a custom
Vulkan engine (AMD RX 9060 XT + RX 6700 XT) with the native `ui` toolkit and FreeType. It presents a full-window living map with a
WorldBox-style bottom HUD, power trays, world ages, editable world laws, map layers, camera
pan/zoom and right-click inspection, pixel-art creature and village sprites, and simulates an
Earth-sized world populated to **500,000,000 live entities** while holding a **30 fps floor**.

The layout, power categories and names, age/month calendar, laws and layer toggles were designed
after studying the installed WorldBox (its UI structure, locale files and gameplay flow).

## Build and run

```sh
cd microcosm

# Native desktop build (wgpu-clang wrapper on PATH supplies wgpu-native headers/libs)
BLOOD_CC=wgpu-clang blood build worldbox.main -o microcosm --release

# Play
./microcosm
```

The `ui` package and its kernels are vendored under `vendor/` and declared as workspace members
in `workspace.blood`; no network access is needed to build.

## Experience and controls

The 1280×800 window is the world itself; every panel is an overlay that leaves the map visible
and interactive.

- **Left click / drag on the map** — unleash the selected power across the land with the current
  brush radius. With **Inspect** selected (or **right click / right drag**), reveal the tile,
  nearest creature, city and realm in the top-left inspect card.
- **Wheel** or **`X` / `Z`** — zoom around the pointer (0.5×–8×). **Middle-drag**, **WASD / arrow
  keys**, the on-map arrow buttons, or the **Center** button pan and reset the camera. The zoom
  range is chosen so the view never covers the whole world: panning is meaningful at every zoom.
- **Bottom bar** — Pause / 1× / 2× / 4× / 8× / Step time controls; World Info, Laws, Ages, Layers,
  Fill 500M, New World and Help buttons; a live age panel (age name, date, year, month, day,
  24-segment age progress, “Moons until next age”); and a statistics strip (Sapient Population,
  Beasts and Mobs, Total Deaths, Realms, Cities, Wars).
- **Five power tabs** above the bar open a labeled power tray; clicking the active tab or pressing
  `Tab` toggles it. The tray shows the tab description, brush −/+ controls, the selected power's
  description, and every power in the category:
  - **World Shaping** — Inspect, Soil, Shallow Waters, Deep Ocean, Sand, Mountains, Forest, Swamp,
    Snow, Sponge.
  - **Creatures** — Human, Elf, Dwarf, Orc, Deer, Wolf, Sheep, Bear, Cloud of Life.
  - **Nature** — Rain, Fertilize, Lightning, Volcano, Earthquake, Tornado, Flood.
  - **Destruction** — Fire, Smite, Plague, Meteorite, Acid, Lava.
  - **Divine** — Blessing, Heal, Bounty, Inspiration, Unity, Curse.
- **World Info dialog** — seed, elapsed days/years, age and calendar, population/beasts/births/
  deaths/realms/cities/wars/battles, every living kingdom with race/population/army/wars, and
  active wars with duration.
- **World Laws dialog** — twelve toggleable laws take effect immediately: Armies, Diplomacy,
  Civ Babies, Animal Babies, Hunger, Old Age, Grow Grass, Kingdom Expansion, Fast Plants,
  Peaceful Monsters, Natural Disasters, High Flora Density. The focused law's description is
  shown below the grid.
- **World Ages dialog** — current age, age description, months/year and time until the next age,
  plus all eight ages and their descriptions.
- **Map Layers dialog** — Political Borders, Cities and Capitals, War Lines, Army Markers.
- **Village Info dialog** (`V`) — the focused settlement: name, race, tier, founding year,
  location, population, food stores, wealth, farms, buildings, settlement/claim radius, ruling
  realm, diplomacy stance, army and treasury; `< Prev` / `Next >` cycle settlements and
  **Kingdom Info** jumps to the realm. Opening it centers the camera on the village.
- **Kingdom Info dialog** (`K`) — the focused realm: ruler, capital, population, army, treasury,
  founded year, relations with every other realm, and a clickable list of its villages.
- **Help / welcome dialog** — opens on launch with an overview and controls; `Enter World` or
  `Escape` closes it.
- **Keyboard** — `1`–`4` speed (1×/2×/4×/8×), `Space` or `P` pause, `.` single tick step, `F` fill
  to 500M, `N` new world, `V` / `K` village / kingdom info, `X` / `Z` zoom in / out, `-`/`=` (and
  `[`/`]`) brush size, `Tab` power tray, `Escape` close inspect/dialog.
- **Chronicle toast** — top-right ticker for births, crownings, city foundings, wars, disasters,
  laws, power uses and quiet-day omens, plus live speed/FPS state.

## What is simulated

- **Worldgen**: 2880×1800 tiles at 10 km/tile — 5,184,000 tiles, ≈518M km² of land and sea, an
  Earth-scale map; elevation/moisture/temperature noise, rivers, deep ocean, coast, grass, forest,
  savanna, desert, hills, mountain, snow, swamp, farms, burnt land, lava.
- **Eight species**: civilised Humans, Elves, Dwarves and Orcs plus wildlife Deer, Wolves, Sheep
  and Bears, each with their own colours, homelands, aging, maturation, reproduction and
  predation (wolves and bears hunt deer/sheep/civilians unless Peaceful Monsters is on).
- **Civilisation**: up to 12 realms and 120 cities; rulers and succession, capitals, claimed
  territory, city radius/tier/buildings, population-scaled farms and food, taxation and treasury,
  new city founding, recruitment and marching armies.
- **Diplomacy and war**: per-realm relations, war declarations, battles, sieges that torch tiles
  and steal city stores, peace treaties and city cession; war lines and army markers are drawn
  over the map.
- **Creatures**: hunger and foraging (tile vegetation or city food), health, starvation/drowning,
  plague, blessing, inspiration/curse, aging and old age, predation, and births with food cost.
- **God powers**: 38 powers covering terrain terraforming (soil, waters, sand, mountains, swamp,
  snow, sponge), flora and weather, fire/plague/acid/lava/flood/meteor/quake/tornado/volcano/
  lightning, blessings/healing/bounty/inspiration/curse/unity/cloud of life, and spawning eight
  species.
- **World Ages**: eight ages (Hope, Wonders, Ash, Chaos, Ice, Moon, Sun, Tears), each lasting
  60 years / 720 months, rotating the age and shifting birth, farm, flora growth, healing and war
  modifiers; 12 named months (Crabuary … Endember), 30 days each, 360 days/year.
- **World Laws**: bitmask-driven rules gating armies, diplomacy, civ/animal babies, hunger,
  old age, grass regrowth, expansion, plant speed, predators, natural disasters and high flora.
- **Sprite rendering**: creatures draw as hand-authored pixel-art sprites that scale with zoom —
  full 12-row sprites up close (≥ 3.2×), compact mini-sprites at mid zoom (1.7×–3.2×), coloured
  dots when zoomed out (sampling stride keeps the dot budget under 260,000) — with per-species
  art (humans/elves/dwarves/orcs, deer, wolves, sheep, bears), kingdom-tinted clothing, gold
  crowns for rulers, spears for soldiers and plague/blessing/inspiration auras. Villages draw a
  castle at the capital and scattered houses at zoom ≥ 2.1×; below that they fall back to bright
  city markers.
- **Camera and layers**: pan/zoom transforms map sampling, entity projection, city markers,
  brush ring, selection brackets and war-line drawing; layer bits switch territory tint, city
  markers, war lines and army highlights.

## Performance design: the 30 fps floor

One simulation tick is one day; the speed steps are days per second (1× = 30, 8× = 240). The frame
loop keeps the game pace and the frame rate independent:

- **Carry accumulator** — real time is converted to due ticks at the current speed (1 tick =
  1e9 sim-ns, backlog capped at 4 ticks), so game pace does not depend on fps.
- **Measured-cost tick cap** — each frame runs at most `SIM_BUDGET_NS / last_tick_cost` ticks
  (16 ms budget), so a frame never spends unbounded time simulating; a due tick is always allowed
  to run (at least one) so an expensive tick can never deadlock the sim.
- **Time-sliced fill** — `advance_fill` checks a host-set deadline (half the sim budget) every 64
  spawns, so filling toward 500M spreads across ticks instead of blowing the frame budget.
- **Cursor-sliced agent updates** — `update_agents` rotates a cursor over the entity arena within
  the per-tick agent budget, so tick cost scales with the budget, not with population.
- **Always present** — the window invalidates and presents every frame, so the fps readout holds
  the floor even when the sim is paused or idle.
- **32-byte entities** — 500M entities ≈ 16 GB of arena; measured peak RSS at the cap is ~15.3 GB
  on this 31 GB machine. (8B entities would need 256 GB: impossible here, hence the 500M cap.)

## Verified on this machine

- `blood check` — ok.
- `blood test sim_tests.blood` — **14/14 tests pass**: worldgen, 240-tick evolution, all powers,
  creature powers including Sheep/Bear, terrain brushes and divine powers, power-tab coverage
  (all 38 powers exactly once), ages/calendar, law toggling and birth gating, layers and camera
  zoom/pan/clamp mapping, spawn/inspect, massive-entity fill, render/selection bounds,
  deterministic seeds.
- Benchmarks (16-core / 31 GB machine, `worldbox.bench`):
  - worldgen: ~438 ms, 84.9k initial creatures, 12 realms/cities
  - steady-state tick cost vs agent budget: 8k → 6.25 ms, 12k → 9.49 ms, 16k → 11.84 ms,
    24k → 20.6 ms (cache-miss bound beyond ~16k; the cursor slice keeps frames in budget)
  - full-frame render at cap: ~4.87 ms
  - smite power at the 500M cap: ~789 ms one-off (area powers scan the arena)
  - peak RSS at the 500M cap: 15,343 MB
- Live X11 window tested end-to-end with synthetic input: welcome dialog, power tabs and
  selection, brush changes, terrain painting, wheel/`X`/`Z` zoom, WASD and on-map arrow-button
  pan (middle-drag pan shares the same `pan_view` path; the test compositor blocks middle-button
  pointer motion, so it is verified by code path and unit tests only), Camera Center, right-click
  inspection card, all dialogs, `V`/`K` info dialogs, law toggling by click, layer border toggle,
  keyboard Pause/Tab, New World reset, 8× fill to the 500M cap with the fps floor held (44–54 fps
  measured), and pixel-art creature/village sprite rendering verified at 2.1×–4.4× zoom.

## Local model usage

The local Qwen 35B model (`qwen4-35b-vk`) was used earlier to:

1. **Review** UI code and suggest fixes. Adopted fixes: pointer handler attached to the map stack;
   `NewWorld` marks the map dirty; FPS counts actually presented frames; guarded/compact text;
   safer selection state.
2. **Generate flavour content** embedded in `sim.blood`:
   - `MODEL_NAMES[84]`: realm, ruler and city names (e.g. Ravenmoor, Valdrith, Kharzmor).
   - `OMENS[24]`: quiet-day event ticker lines shown during peaceful stretches
     (e.g. “Bell towers ring without hands”, “Wolves kneel at the border”).

## Earlier fixes preserved

- Rivers are impassable and no longer drown wandering citizens.
- Juveniles forage for themselves.
- Megacity farm yield, expansion rate and food cost rebalanced for the entity cap (a 3,083-tick
  soak ends with 9,996,128 alive, 12 realms, 72 cities, 0 low-food cities, 5,810 deaths, 80
  battles).

## Files

- `sim.blood` — deterministic simulation core (`worldbox.sim`): worldgen, entities, species,
  cities/kingdoms, diplomacy, powers, ages, laws, layers, camera and map rendering.
- `main.blood` — native window UI, WorldBox-style HUD/trays/dialogs, input handling, game loop
  with the fps-floor pacing (`worldbox`).
- `sim_tests.blood` — simulation tests (`worldbox.sim_tests`, 14 tests).
- `bench.blood` — benchmark entry (`worldbox.bench`).
- `vendor/` and `workspace.blood` — vendored UI toolkit and dependencies for offline builds.

## License

MIT — see [LICENSE](LICENSE).
