# Codex: places and Jordan's clothes

Two of us work on this game at once. Claude owns everything that moves (hero, crooks, crowd, combat, flying, sneaking, police and medics). You own places and Jordan's wardrobe.

**Branch:** start from `dev/claude-traversal`, work on a new branch `codex/places`. Commit and push there. Do not push to `dev/claude-traversal` or `main`. No pull request.

**Do not edit:** `avatar.gd hero.gd gestures.gd gang.gd npc.gd combat.gd patrol.gd events.gd block.gd car.gd responders.gd verify.gd`, or `blender/pair/build.py`. The two playable heroes and Civilian models are locked: no redesign.

Put new work in new files, with one line in the old file to call it. That keeps us from colliding.

## 1. Jordan without the headphones, in a different outfit each day
- He wears an orange headset everywhere. Gabriel hates it: "Jordan looks like a geek". In person: no headset, ever. On the phone or suit link a small earbud is fine.
- Make 4 or 5 full outfits (hoodie, varsity jacket, tee and flannel, puffer, sweats). Different shapes, not recolors. Same face, hair, body and skeleton as `game/assets/street_npcs/PedJordan.glb`, with the same animation clips.
- The generator is `blender/supporting/outfits.py` on branch `art/roster-claude`.
- Add `game/jordan.gd` with `static func outfit(day:int)->String` that returns the model path. Claude will connect it to the game's calendar.
- New portrait `game/assets/ui/jordan.png`: same size and layout as now, no headset.

## 2. Lab
- `cutscene.gd`: `build_lab()` and `lab_walls()`. Gabriel: "could use a little bit more detail."
- New file `game/lab_detail.gd`: machines that move and blink, cables, pipes, warning signs, whiteboards with real scribbles, coffee cups, coats, stools, a window into another room, light coming from the machine.
- Containment is shown as plain numbers on the screens, with no joke about it.

## 3. School
- `districts.gd`: `university()`. New file `game/campus.gd`: front entrance, courtyard with benches, bike racks, noticeboards, bus stop, sports court, trees, and at least one hallway and one classroom you can walk into (see how `interiors.gd` makes a room).

## 4. Shops and the rest of the map
- `interiors.gd`: every room gets things behind the counter, ceiling details and wall details.
- Fewer copied buildings. Something worth looking at on each block: murals, food carts, laundry, water towers, alley junk.

## Rules
- Comic look: flat color, black ink lines, halftone. Colors: ink `0d0f1a`, paper `fbf4e2`, gold `ffd23c`.
- It has to run on an iPad. Reuse meshes, use MultiMesh for repeats, and check `preload("res://patrol.gd").lite()` to leave out extras there.
- Original work only. No logos, characters or assets from other games.
- Anything solid needs a collision box, and no door may be blocked.
- GDScript here uses one space per indent.
- Before each push run, from the repo root: `godot --headless --path game --fixed-fps 60 -- --verify`, then the same with `--script ../tests/map_collision.gd` and `--script ../tests/city_life.gd` in place of `-- --verify`. All have to pass.
- Save before and after screenshots to `docs/screens/codex/`.
