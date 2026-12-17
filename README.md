# ACE Origins — Build

An open-world adventure tech demo, written as an
[ACE](../Docs/Resource/ACE/README.md) document: `game.json` and the files in `assets/`. This folder is the whole game.

## Playing it

```
cd tools
npm install          # once; only needed to rebuild
node serve.mjs       # then open http://localhost:8080/
```

Any static file server will do (`python -m http.server` from this folder, for instance). The page needs the internet once
per load for Babylon.js 7.54.3 (read from the Babylon CDN; the version is pinned on purpose).

The first screen is a title over a film (a slow push in over the sea toward Atlys, `assets/resources/ui/title.mp4`, with a still picture of it under it, `title.jpg`): any key, a click or a tap goes on to the menu, which has **New game**, **Continue** (the most recent save) or any slot. Both play the title theme. *Return to title* in the pause menu comes back to the first screen, and Esc in the menu does too. The game saves by itself
(the *Autosave* slot) when a quest moves or something is picked up, and from the pause menu you can make as many saves as you like (*System*, *New save*), and load, overwrite or delete any of them; overwriting or deleting asks first. On the title screen, **Del** deletes the save under the cursor (it asks first).
Saves are kept by the browser, so they stay on the machine and the address you played on.

| | Desktop | Headset |
|---|---|---|
| Look | mouse | turn with the right stick, look with your head |
| Fly forward / back along where you look | W / S | left stick, push / pull |
| Pan across the view | A / D. E or Space to rise, Q or Ctrl to descend | left stick sideways, right stick up and down |
| Boost / run | Shift (flying: drains the blue bar) | left grip |
| **Left / right mouse button** | whatever the inventory has put on each (see below), or J / K | right trigger / right grip |
| Fly / fall | F toggles. Taking off from the ground gives a push; letting go in the air drops you from the speed you had. Q or Ctrl down to the ground lands you; Space in the air takes off again | left trigger |
| Walk and jump | WASD, Shift to run, Space to jump. You steer a little in the air | left stick |
| **Swim** | Fly into the sea and carry on: flying is the same in water as in air. On foot, walk in until the water is deeper than you and you swim: where you look, at walking pace. You float up to tread water with your head in the air to look around, but you cannot leave the water. E / Space rise, Q / Ctrl sink | |
| **Interact** | **R**: talk to someone, or take something | |
| Inventory / log / map | I / L / M. Esc or the same key closes it | |
| Pause | Esc or Tab (opens the menu; Esc or Tab resumes). If the mouse does not look after resuming, click in the window. In the menu A / D page through the tabs; on the map Shift + WASD pans it | |

Add `?detail=0.6` to the address on a slower machine: it pulls the tree and terrain ranges in to 60% (the trees themselves stay).

### In a headset (Quest and other WebXR headsets)

| | Controllers |
|---|---|
| Walk / fly | left stick; **left grip** run or boost |
| Turn | right stick left / right |
| Rise / sink (flying and swimming) | right stick up / down |
| Take off / land | left trigger |
| The two bound actions | right trigger, right grip |
| **Interact** (talk, take, enter, answer) | **A** |
| Jump | B |
| Inventory / map / log | X / Y / left stick click |
| Menus | point a hand at the menu (a ring shows where) and pull its trigger; or stick up/down and **A**. Grips change tab, **B** resumes |
| Inventory | X puts the chosen ability on the trigger, Y on the grip, left stick click clears |
| Map | hold the trigger and move to drag, left stick pans, right stick zooms, trigger on an icon travels, A finds you |

On a Quest the page starts with the tree and terrain ranges at half and the picture at 70% of the headset's own resolution; `?detail=` and `?xrscale=` override both. The post-processing finish (bloom, grade) is off inside a headset session.
`tools/xr-emu.mjs` runs the game in a software WebXR device (Meta's IWER, a Quest 3 profile) in headless Chrome, over https, for testing without a headset; `adv-vr.mjs` tests the controller logic.

### The adventure

- **Inventory.** Abilities and things you carry. Select an ability and press **1** to put it on the left mouse button, **2** for the right, **3** to
  clear it; what is on each button is shown on the screen while you play. Select a Moonapple and press Enter to eat it.
- **Log.** One tab with two sub-tabs, changed with **1** and **2** (or Enter on the top line): *Quests* (open and completed, with each objective's progress; **Enter** on one marks it as the quest you are following, and where it wants you next, a pin with its name, shows on the map; one at a time) and the *Bestiary* (everything you have brought down: how many, and when the first and last, with the creature itself, animated, turning in the panel).
  and the most recent fell).
- **Map.** The island, you on it, and the places you have found. Select one and press Enter to **fast travel** there.
- **People.** Walk up to someone (a prompt appears) and press R. They speak in text and, where the browser has voices, aloud;
  press R to move through what they say. Maren keeps the camp where you wake. Captain Hale holds the fort across the vale. Pip is at the stones. They are not statues: when nobody is speaking to them Maren, Hale and Pip stroll about near where they live; Pip, if he sees you near, comes to you and speaks first; and **Wren**, who flies as you do over the coast east of the camp, comes to you the first time she sees you. They are solid, as the fish, the sharks and the monsters are: you stop at them and slide along them instead of going through.
- **Three demo quests.** *Fallen Moonapples* (find three apples that glow in the grass, bring them to Maren), *Echoes of the Stones*
  (touch the Moon Stone, bring Maren its shard) and *Wings Over the Vale* (three bats and a dragon for Captain Hale).

### The map

**M** opens it: the whole region, filling the window. Drag with the left mouse button (or W A S D) to pan, scroll (or + and -) to zoom about the pointer, **R** to find yourself. Each place you have found has an icon; rest the pointer on one for its name, and click it to travel there. The arrow is you, pointing the way you face. Q and E change tab.

### The world

- **Three places, a long way apart.** The first island (Maren's camp, the fort, the stones, the forests and the monsters); **Meridian Quay**, a flat island 20 km east with a modern town; and **Ione's Perch**, a small island that floats over the open sea between them, with a house on it. Each is switched on only when you are within reach of it, so the others cost nothing.
- **Four islands more, each of an element.** Twenty kilometres out, one in each corner of the sea: **Cinderhold** (fire: a volcano with a crater, and ash plains), **Tideglass** (water: a ring of beach and jacaranda round a shallow lagoon), **Stonereach** (earth: mesas and canyons) and **Galecrest** (air: a range of crags round a snowy peak). Each has islets of its own beside it and two small islands that float over it. At each island's gate, a ring of nine stones, a key lies on an altar. They are files (`assets/data/content/`) that are fetched when you come within reach and let go when you leave, and every place on the map is open to travel to from the start.
- **The opening.** A new game begins in golden clouds over floating islands, with a robed figure, the Envoy, who flies ahead and teaches flight, walking and shooting, then leads you to an open-air temple where they give you your charge. They and the islands fade, flight is taken from you, and you fall through the clouds over the world, to music and the title, until your wings answer again. Stray too far or fall, and you are whited out and put back. The menu has *Skip the opening*; loading a save never plays it.
- **The Great Tree and the last door.** A giant tree stands in the middle of Atlys Prime, guarded by eight Tree Wardens (dragons half as large again as the others, who breathe fire three at a time) and by bats and drones that bite harder than any others. At its crown is a ring of light. Fly into it and you are in **Zarus**, a dark dimension of swirling red clouds with nothing to stand on, where the dragon **Exzar** waits. He breathes fire in fans that grow wider as he is hurt, and calls the dark to his side twice. You can go straight to the ring, from the start, or after you have found keys: you will want them. The main quest, *The Last Door*, is in the log from the first moment. When Exzar falls you are back at the crown, the guard fades, the ring is gone, and the Envoy waits where it was; they will open the door again whenever you ask. A death in Zarus wakes you at the camp.
- **Floating islands.** Besides Ione's Perch, thirty more float over the sea between the islands, in twelve groups of two or three, and two over each island of an element; each is thin, a lens of grass whose green passes into the rock under it by degrees. They are fetched with the groups that hold them (`Assets/Data/sky*.json`) as you come near. The opening and Zarus each have a theme of their own, and a crossing into Zarus or out of it goes through a red haze, as the fall from the opening goes through a white one.
- **Keys.** Secret keys, each spoken as three syllables, raise your health, damage, speed, rate of fire, or turn harm aside, or teach an ability. Open the inventory, choose *Speak a chant* at the top, and type the syllables; a key found in the world is taken by itself. Each can be had once. The chants are in `tools/defs.mjs`, and are meant to be shared.
- **Buildings.** In Meridian Quay and on Ione's Perch some buildings have a door. A *closed* door (a wooden one) is opened with **R**; an *open* doorway (a dark one) is simply walked into. Either way you go to a loading screen and then to a room of your own, and the world outside is switched off entirely; walk out through the lit doorway to go back where you came from. You cannot fly indoors. Saving inside a building saves where you were, and Continue puts you back in it.
- **Solid things.** Buildings, the fort, the floating island (top and underside) and the trees are solid by their real shape: you are stopped by walls, can walk round them, and stand on their roofs, floors and tops. Fast flight cannot cut through a wall, either.
- **Ione** (the house on the floating island) asks three questions; choose answers with W / S and R.

Trees, boulders, the ruins and the people are solid in both modes. Flying you lie along your line of sight with your hands out in front of you.
Dragons breathe fire and nest on the high peaks; bats dive at you from their roosts. Defeated monsters return elsewhere.
Health recovers if you are left alone for a few seconds. If you fall you wake at the camp.

## What is here

| | |
|---|---|
| `game.json` | the game: world, player, people, items, monsters, projectiles, effects, HUD, menus, audio, and the scripts that run a frame (a script for each concern, and a helper they share). Written by `tools/build.mjs`, tab-indented, one value to a line, as every ACE document of this project is |
| `assets/` | textures, models, sky, terrain data, the map, sounds. See `assets/resources/CREDITS.md` |
| `assets/data/content/` | the four islands of the archipelago, a file each (`ember.json`, `tide.json`, `stone.json`, `gale.json`), named in the document by the game while you are near and let go when you are not (ACE Liberty §2.7). Written by `tools/build.mjs` |
| `scripts/` | a copy of the ACE engine (`ace.js`, `aceOperators.js`, `aceWorld.js`), copied from `../Docs/Resource/ACE/Code/Engine/Core/Babylon` by the build |
| `source/` | the game's scripts, as ordinary JavaScript files. The build puts each in the document as a script component of its own (`frame_game`, `frame_npcs`, and so on, run in that order each frame), with `prelude.js` as a *helper* script whose code is in front of all of them (reading and patching the document, vectors). They take the document as a structure and answer with a patch, and what one says to a later one, without its being part of the game, is in the entity `scratch`. `game.js` is the adventure (modes, saving, quests, conversations), `menu.js` draws it |
| `tools/defs.mjs` | **the content of the game as data**: every item, ability, quest and line of dialogue. Add to it to add to the game |
| `tools/` | the pipeline that produces everything above. `npm run all` rebuilds from scratch; `npm run build` only re-assembles the document. `adv-*.mjs` (`test`, `flow`, `combat`, `kill`, `sea`, `fort`, `town`, `sage`, `float`, `building`, `map`, `save`, `load`) play the systems through a real browser |
| `index.html` | the page |

Documentation of how and why is in `../Docs/Notes`.

## Deploying (Render)

The game is static files, so any static host works. On [Render](https://render.com): push the contents of this folder to a git
repository (the folder itself is the repository root), then either **New → Blueprint** (it reads `render.yaml`) or **New → Static Site**
with *Build command* empty (or `echo ok`) and *Publish directory* `.`. Open the URL it gives you. Saves are kept per browser and address.
`tools/node_modules` is ignored by git; run `npm install` in `tools` only if you want to rebuild.

## Licence

The code is under the [Apache License 2.0](LICENSE) (see also [NOTICE](NOTICE)). The files in `assets/` are third-party works under their
own licences, listed in [assets/resources/CREDITS.md](assets/resources/CREDITS.md); the Apache licence does not apply to them.

## Running other ACE documents

`index.html` is generic: `?game=path/to/file.json` runs any ACE document (default `game.json`). It starts a document at once, with no cover.
What a document wants of its page it says in `world.settings.data.boot`: `title`, `fonts` (loaded before the world is made) and `loading`
(a cover with its own title, colours and fonts, shown until the world is made; leave it out for none). cannon.js is fetched only for a document that sets gravity.

## Collision

The player is a Havok character (a capsule swept through the world by the physics engine), so it cannot be flown or walked through terrain, buildings, the fort, trees or the floating island, however fast it goes. The world it collides with is made round it, from what the document tags solid. Havok is loaded from the Babylon CDN when `world.physics` is `"character"`; add `?physics=off` to the address to run without it (the older movement code takes over).
