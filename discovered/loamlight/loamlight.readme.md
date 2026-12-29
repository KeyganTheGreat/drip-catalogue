# Loamlight

An original voxel survival game written in [Blood](package.blood), with a small Metal host for macOS.
Dig, build, craft, farm and fight through the nights in a land that is generated as you walk.

## Play

    blood run --release

Pick a land, then **Survive** or **Build freely**.

| Do this | With |
| --- | --- |
| Move, jump, run | WASD, Space, Shift |
| Tread carefully (never step off an edge) | Ctrl |
| Dig and strike | Left mouse |
| Place, open, eat, use, trade | Right mouse |
| Dash through a blow (or fly, when building freely) | F |
| Look up at the sky and learn magic | R |
| Cast a spell (hold for the ones that stream) | Z X C V |
| Pack and crafting | E or Tab |
| Climb out of a skiff | Space or Ctrl |
| Drop what you hold | Q |
| Choose from the belt | 1 to 8, or the wheel |
| See yourself: over the shoulder, then face to face, then back | T |
| Pause | Esc |

The line in the top left always names a good next goal, and the letters under the day dial say which way you are facing.

## The land

Every new land is different and has no edge. Walk (or sail) and you will find:

- **Water:** open seas with islands, coral shallows, iced northern seas, winding rivers, lakes and beaches.
- **High ground:** the Skyfang Range with snowy peaks, sheer sea cliffs, banded mesas, volcanic Cinderfell, and deep rifts.
- **Fifteen regions**, each with its own ground, trees and plants, from the giant ferns of Fernmaw to the glowing Glowfen.
- **Villages** of the Loamfolk, who trade for Sunbeads. A new land starts you a short walk from one.
- **Landmarks:** watchtowers, barrows, ziggurats, wrecks, broken rings, standing stones and islands hanging in the sky.
- **Below:** caves, great halls, geodes, underground water and abandoned mines. Crates are hidden in many of these places.

Carve a **Skiff** at a bench to cross open water.

## Magic

Press **R** to look up. Each of the five schools is a constellation, and each star in it is a spell or a lasting gift. The first star is free.

| School | What it is for | Spells |
| --- | --- | --- |
| **Tempest** | Attack | Ember Lance, Rime Spray, Skyfork, Falling Star |
| **Bulwark** | Defense | Barkhide, Ward, Briar Coat, Shockring |
| **Mending** | Healing | Soothe, Feast of Light, Mend Whole, Sunburst |
| **Shaping** | Land, light and movement | Wisp Light, Delve, Feather Step, Quicken, Blink, Transmute |
| **Veil** | Summoning and trickery | Call Wisp, Hush, Dread, Gloomedge, Unseen |

- **Schools grow by use.** Casting trains the spell's school. Every few school levels earn a star to spend, a little more mana, and cheaper castings in that school.
- **Stars follow the lines.** To learn one, you need a learned star leading to it, the school level written under it, and a star to spend.
- **Four spells at the ready.** A new spell takes the first empty key. Right-click a key to empty it. Click an unequipped spell in the sky to fill the first empty key, or point at it and press Z, X, C or V to choose a key.
- **Mana** comes back by itself once you stop casting for a moment. Resting fills it.
- When building freely, every star can be learned at once and mana never runs out.

## Saves

Lands are saved in `saves/`, in the folder you start the game from: once a minute, on **Save and leave**, and when the window closes.
Lands you began before seas and villages existed keep the ground they were made with, so nothing you built is buried. Start a new land to see the new one.
**Start over** renames the old save to `.old`; it does not delete it.

## Work on it

    blood check
    blood test
    blood run --release -- --play script.txt

The last one plays a script without a window and can save pictures; the steps are listed above `rehearse` in `main.blood`.

- `game/content.blood` holds every block, item and recipe.
- `game/land.blood` decides where seas, rivers, lakes and mountains go; `game/terrain.blood` turns that into blocks.
- `game/town.blood` lays out villages, `game/marks.blood` landmarks, mines and hanging isles, `game/trees.blood` every tree.
- `game/terrain_first.blood` is the first generator. Older lands are remade with it, so it must not change; a test checks that.
- `game/world.blood` keeps the land, lights it and moves its water.
- `game/sim.blood` is the game itself; `game/creatures.blood` is who lives in it and `game/trade.blood` what they trade.
- `game/magic.blood` holds the schools, spells and stars, `game/casting.blood` what each spell does, and `game/heavens.blood` the sky screen. Saves remember stars by their place in the list, so add new ones at the end.
- `game/shaders.blood` decides how light falls on everything, and `game/audio.blood` makes every sound and the music.
- `assets/blocks.blend` holds the texture of every block, plant and ripple, sculpted in Blender as real shapes and photographed from above.
- `assets/creatures.blend` holds the creatures and the player, modelled and rigged in Blender.
- `assets/spells.blend` holds what the spells are made of: crystals, feathers, wings, thorns, a seal for each school, and flames, smoke and bursts frame by frame.
- `assets/tools.blend` holds the picks, hatchets, spades and blades of every tier, plus the tiller, sling and rod. Each inventory icon comes from the same mesh the player carries.
- `assets/armor.blend` holds both coats and the bracers seen in first person. Their vertex groups follow the player and hand bones in `assets/creatures.blend`.
- `assets/items.blend` holds the food, minerals, crafting supplies, currency, bell and skiff. The skiff grows to eight times its handheld size when launched.
- `game/poses.blood` is how each creature moves, and `game/puppet.blood` turns a pose into bones for the graphics card.
- `game/shows.blood` is what every spell looks like, moment by moment, and `game/reel.blood` the tools it draws with: shapes, pictures, ribbons, sparks and lamps. Neither may change the game itself; a test checks that.
- `game/wanderer.blood` is the player's own body and hands: dress, poses, what they hold, and the camera that shows them.
- `native/host.m` opens the window and talks to Metal and the speakers.

After changing a creature or the player in Blender, save the file and write out what the game loads:

    blender --background assets/creatures.blend --python tools/export_creatures.py

This rewrites `assets/creatures.mesh`, `native/creatures.c` and `game/rigs.blood`. Do not edit those by hand, and commit them together.

After changing a block's texture, save the file and photograph the tiles again (about ten minutes):

    blender --background assets/blocks.blend --python tools/export_blocks.py

This rewrites `assets/blocks.skin`, `native/blocks.c` and `game/tones.blood`, which also belong together.
Each tile is a collection named after what it shows. The table at the top of `tools/export_blocks.py` says which block wears which tiles and how it glows; a new block needs a line there.

After changing a shape or a picture of the spells, save the file and write them out again (about three minutes):

    blender --background assets/spells.blend --python tools/export_spells.py

This rewrites `assets/spells.art`, `native/spells.c` and `game/charms.blood`, which belong together too.

After editing tools, armour or other items, save the Blender files and export the models and icons together. Run this again if you change the bone order of the player or hand.

    blender --background assets/tools.blend --python tools/export_tools.py

Keep `assets/tools.art` and `native/tools.c` together. The `item` property identifies each mesh in the game.
For armour, `rig` selects Wanderer or Hand. Each face must belong to a single bone. The loose coat and icon use the breastplate and shoulders.
For tools, the origin sits in the closed hand. `icon_angle` sets the diagonal in the slot and `icon_turn` optionally rotates the tool about its shaft, both in degrees.
For the other goods, centre the base at the local origin with +Z up and the front facing −Y. The skiff's bow points along +X. Use `icon_elevation` in degrees to show the top of a model such as the stew bowl.

## License

The code and the art are both under the [MIT License](LICENSE).
