# First Patrol · gameplay handoff

Codex owns the playable mechanics on dev/gameplay, based on main 1cb08e5. The gameplay branch uses the character exports from art/hero-pair at 36641b6 and the comic material helper and shaders from dev/art-world at 311f0f0. Blender sources stay on the model branch. Read PROJECT_VISION and references/README before integration. The director's V1 specification governs story and art. Westbrook crossing is a temporary test site outside chapter progression.

## Run the encounter

Open game/project.godot with Godot 4.7.2 or import with `godot --headless --path game --import` on a fresh checkout and run `godot --path game`. Select either hero. Follow the street over the two orange barriers. Get within 18 m and face the drones to blast them or close to 3.6 m for strikes. Guard as the warning appears. Stand within 3 m of the courier and use Assist. Report via Phone → CityWatch. Rescue, combat and reporting can happen in any order. The response takes seven active seconds. The recap offers replay or continued movement in this block.

| Action | Keyboard | Controller by position |
|---|---|---|
| Move and look | WASD and mouse | Left and right sticks |
| Jump or rise, descend | Space, C | South, D-pad down |
| Toggle flight, boost | F, hold Shift | North, hold left stick click |
| Dodge, strike | Q, J or left click | East, West |
| Blast, guard | K, hold L | Right, left shoulder |
| Assist, phone, pause | E, Tab, Esc | D-pad up, View/Share, Start/Options |
| Choose, confirm, back | Arrows, Enter, Esc | D-pad or left stick, South, East |

For touch use landscape. Drag left to move and upper right to turn. Tap a menu row to activate it. On a keyboard use Esc to release the captured mouse. The settings menu cycles values. Remapping swaps duplicate key or button assignments. Stick axes, menu actions, touch layout and left-click shortcut are fixed. Device label matching uses the controller name. No native text entry or physical device certification yet.

## Scene and ownership

- patrol.tscn → patrol.gd creates Block, Hero, one Incident and CanvasLayer. Physics stops while a menu is active. A two-tick transition avoids carrying confirm into play. Controls owns InputMap, detection and prompts. The three GLBs and their comic shaders are required.
- hero.gd owns CharacterBody3D velocity, floor grace, jump and combat buffers, spring arm, camera and adaptive recovery. Powered has faster ground boost. Armored has faster flight, higher strike damage and a held-jump glide. Hold jump at a wall to climb. Interact with ledges while falling toward them. Nine active assists have independent saved switches. Wall running remains pending. Roll is a temporary visual rotation with continued velocity.
- Hero emits attack(kind) and recovered. Incident receives strike or blast, tests line of sight, applies damage and drives cues. Guard blocks and the first 200 ms can reflect a hit. Drones time their attacks separately. The active incident owns report, rescue, drone health and closure. A responder van represents the handoff. Static Jordan messages, a news line and one reputation award close the loop.
- profile.gd stores one checkpoint, origin, reputation, assists, settings and bindings in user://patrol-v1.json. Selecting a new origin starts a new run in that slot. Writes validate a temporary file before rotating the previous checkpoint. Unrecognized saves disable writes. Resume reconstructs at the street entrance. Positions, active cooldowns and remaining dispatch time reset. No cross-device sync. Private browsing or clearing browser storage can lose web progress.
- Prototype limits include simple traffic paths, decorative walkers that scatter, no collision on vehicles, static building shells and simple drone steering that can clip scenery. Only one fixed incident is implemented. No streamed city, interiors, witness suspicion, campaign, character creation, full phone, music or production animation yet.

## Proposed integration contract for Claude

Use meters, Y up, facing local −Z. Character origin at feet, controller height 1.84 m and radius 0.38 m. Static world is layer 1. Provide clean separate static collisions, no character colliders inside visual scenes. The visual pivot is 0.9 m above the feet. Avatar rotates each imported +Z model by π and offsets its feet by −0.9 m. Keep the rig node names and material suffixes stable when replacing GLBs in game/assets/heroes. Never import editable Blender masters into the game folder.

Propose a shared humanoid rest pose with hips, spine, chest, neck, head, paired clavicles and two limb chains per side including hands and feet. Keep helmet and wing bones optional. Proposed AnimationTree inputs are state, horizontal speed, vertical velocity, guard, origin and one-shot attack. Use in-place motion, no competing root translation. Supply Idle, Run, Jump, Fall, Vault, Roll, Hover, Flight, Glide, Strike, Blast and Guard with contact timings. Confirm names and retargeting with Claude before production.

Propose 64 m XZ tiles named block_x_z, local SW origin with documented seam anchors. Deliver separate visuals, occluders, simple collision, walkable navigation, sidewalk and lane markers, doors and event sockets. Persist stable NPC IDs, schedules and incident IDs outside scene lifetime. Next prototype should load a predictive ring around the player, stream interiors separately, batch repeated scenery and stagger distant updates. Measure crossing stalls and memory before choosing map size. No streaming benchmark yet.

## Test and build

Run `godot --headless --path game --fixed-fps 60 -- --verify` or pass the same options without --path to the Linux executable. The verifier uses a separate test file. Some tests place the hero at interaction points. The obstacle test uses movement input from spawn. See [Linux log](../tests/linux.txt). The timing sample is CPU wall time for accelerated headless simulation, not rendered frame rate.

Install official 4.7.2 stable release templates, then run `sh tools/build.sh` from the repository. Outputs are in ../build relative to the repo root. Serve ../build/web over HTTP on port 8765. With Chromium and Python Playwright installed run `python tests/browser.py` and repeat with --touch. Inspect captures manually. These are developer dependencies only.

The Linux editor lists X11 and Wayland with Vulkan and OpenGL, plus a dummy headless driver. Web uses single-thread Compatibility and WebGL 2. Forward+, Mobile, physical iPad Safari, Android, native Apple exports, physical gamepads and 30/60 FPS remain unverified. Resolution scale is adjustable. Browser results apply only to this block.

| Review role | Evidence or next manual check |
|---|---|
| Combat Tester | Both attack routes passed. Tune hit feel and parry readability on hardware. |
| Movement Tester | Jump, flight, boost, recovery and barriers passed. Check camera against walls. |
| World Explorer | Confirm medics and bystander behavior, then test streaming once implemented. |
| Story Reviewer | Review Jordan and courier lines with both rescue orders. |
| Visual Reviewer | [Touch capture](../tests/patrol-touch.png) shows placeholders only. Check replacement silhouettes and obstruction. |
| Bug Hunter | Verify save recovery, controller reconnect, remapping and Safari storage. Record hardware, build, frame times and repro steps. |

## Mobile playtest update · 0.2

Supersedes the pending swing note above. Hold Swing (R or right stick click) facing nearby buildings, then release to coast. Powered uses a cyan tether and Armored a steel-colored grapple. The ninth assist samples nearby walls automatically. With targeting off, aim the camera up at a wall. The first pass uses a single anchor and no rope wrapping.

Tap Fly, hold Rise (Jump on desktop), use Descend to lose height. Drag empty space on the right to look. The camera tracks the finger that started there and ignores drags originating on buttons. The placeholder blast extends the right arm. Use next to either purple parked car near spawn, then Use again on open ground to lower it ahead. Moving traffic is excluded. Parked cars are props without physics or persistence. Retest sensitivity, button reach and swing clearance on iPad.

## Character integration · 0.3

Select Starting outfit before choosing a hero. Use the booth left of spawn while grounded and empty-handed. Changing preserves the incident and selected origin. Streetwear permits ordinary movement, phone calls and rescue interactions. The checkpoint defaults to suited for older saves. While armored, Pause → Retract helmet or Close helmet controls the visor assembly. Wings deploy during flight and gliding.

The animation player runs on the physics clock. Avatar samples Idle and selectively layers Wings and Unseal by bone. Procedural joint rotations handle locomotion, attacks, shielding, swinging and carrying. These are provisional poses without foot or hand IK. The booth, vehicles, drones, pedestrians and streets still use temporary geometry. The camera and marker offset are tuned for the new silhouette.

[Native captures](../tests/integration/overview.png) and [headless checks](../tests/integration/verification.txt) use Godot 4.7.2. Run `godot --headless --path game --fixed-fps 60 -- --verify --touch` after import. To reproduce the screenshots, set PATROL_CAPTURE to an existing absolute directory and run `godot --path game --fixed-fps 60 --script "$PWD/tests/character_capture.gd"` on a graphical display. Captures used software OpenGL. Device frame rates, physical pads and iPad rendering remain unmeasured. No web export was made for this update.

## Motion and combat · 0.4

- Tap Boost on touch to latch it. Tap again, open a menu or change outfits to clear it. Keyboard and pad still use hold. Drag from the left to move with a floating stick and from free space on the right to look. Tap Fly, hold Rise to climb, then release to hover with flight stabilization enabled.
- Hero keeps movement velocity through acceleration, applies camera smoothing and widens the view at speed. Auto hurdle and auto vault now start earlier at speed. Hard stationary landings briefly crouch and can be interrupted with Jump or Dash. Running landings still use the roll assist.
- Avatar solves leg angles from a moving ankle target on the shared rigs. It blends walking, running, boost, hover, banked flight, guard and combat poses with the existing idle and mechanical tracks. Poses are procedural and have no terrain-aware foot locking. No source models changed.
- Press Strike three times in rhythm for Jab, Cross and Launcher. Combat queues one input for 180 ms. Chain progress expires 660 ms after the last punch starts. Contact times are 65, 83 and 120 ms respectively. Blast uses the right hand at 60 ms. Guard or Dash can interrupt before contact. Incident applies damage at contact and the Launcher can stagger another drone within 5 m.
- Power effects draws energy trails, boot jets, bolts and impact rings in one transient mesh. Settings → Power effects persists independently of movement assists. Guard retains its shield for readability. The street, drones and bystanders remain placeholders.

### Native verification

Godot 4.7.2 passed [60 checks with the touch overlay](../tests/motion/verification.txt) and [58 without it](../tests/motion/standard.txt). The suites overlap. Only the overlay run exercises the Boost button latch and pause reset. [Screenshots](../tests/motion/overview.jpg) used Linux software OpenGL. The capture script stages positions and input for inspection. Physical gamepads, iPad comfort and device frame rates remain unverified.

After asset import, run from the checkout root. The last two commands require a graphical display for the capture.

```sh
godot --headless --path game --fixed-fps 60 -- --verify
godot --headless --path game --fixed-fps 60 -- --verify --touch
export PATROL_CAPTURE="$(mktemp -d)"
godot --path game --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 60 --script "$PWD/tests/motion_capture.gd" -- --touch
```

## Westbrook street pass · 0.5

First Patrol still uses one block. Block owns building collisions, cars and pedestrians. Westbrook batches facade details, foliage and the moving train in three MultiMeshes. Keep street-facing doors at x = ±12.5 m when replacing shops. Storefronts, fire escapes, trees and station details are visual placeholders without separate collision or interiors. The train is scenery. Pedestrians, vehicles and drones still need final art.

Both lanes now queue at the crossing at z = −3 m and move again on green. Traffic slows near the incident and the west lane curves outward for the medics. This is a fixed route with spacing checks. Vehicles do not yet detect players, parked cars or pedestrians. Signal phase resets on scene creation.

[Native evidence](../tests/westbrook) includes 64 touch-overlay checks and 62 standard checks in Godot 4.7.2, plus staged Linux software OpenGL screenshots. Run the 0.4 verification commands and substitute `tests/street_capture.gd` for the motion capture script. No device performance claims.

## Living city · 0.6 (dev/living-city)
Swinging has been removed from the ability roster. The swing notes above are historical. A crowd, interiors, Jordan, three emergencies, comic hit words with a combo counter, and a decluttered HUD and touch layout were added. See `docs/LIVING_CITY_HANDOFF.md`.

## Gameplay UI · dev/gameplay-ui

Based on Claude integration b8c3f69. Keep the existing hero rigs, boss encounters, lighting and screen expansion. This branch changes gameplay presentation and combat feedback. It adds no districts or new missions.

- `visor.gd` draws health, district, current task, distance, waypoint and combat cues in viewport coordinates. A gold diamond points toward the objective and fades within 6 m. Target brackets take over in drone combat. A contracting red arc indicates the incoming direction and turns cyan for the last 200 ms. Tap Guard at that point to reflect a drone or boss shot. An early held guard still blocks. The boss meter is separate from the enemy model.
- `drone_pair.gd` owns the drone attack cycle and targeting. `sentinel.gd` is a procedural prototype. `incident.gd` retains the First Patrol rescue, checkpoint and dispatch. Boss blasts check aim, range and line of sight. Turning off combat targeting also disables the automatic melee lunge.
- `patrol.gd` owns subtitles, menu rows, touch legend, prompts and the phone. Call `subtitle(speaker,line,seconds,priority)` for dialogue. Ambient lines have priority 0. Interaction captions take precedence. Use the pause screen to identify the touch icons. The phone holds time, wallet and reputation. Physical shop and transit lettering stays on its sign.
- Open Sans is bundled locally under Apache 2.0 in `game/assets/fonts`. Use the existing Godot import step after checkout. No online font dependencies.

[Staged 4:3 gameplay screenshots and test logs](../tests/hud) use native Linux Godot 4.7.2. To reproduce the shots, set PATROL_CAPTURE to an existing absolute directory on a graphical host and run the following from the checkout root.

```sh
godot --path game --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 60 --resolution 1024x768 --script "$PWD/tests/hud_capture.gd" -- --touch --lite
```

The script uses an isolated checkpoint, places the hero and adjusts encounter timing. These are native captures with software OpenGL and touch UI enabled. No physical iPad, gamepad or device performance measurement was available.

## Character motion · dev/character-motion

Based on gameplay UI 22f63aa. [Watch the 12-second native review](../tests/animation/motion.mp4) or [see six poses](../tests/animation/poses.jpg). These are staged shots of the controller and Jordan on a test floor. The camera follows the actor directly and interpolation is disabled in the recording rig. The game keeps its normal camera and physics interpolation.

- `avatar.gd` layers procedural poses over the existing idle and mechanical tracks. It shares the walk and run cycle with pedestrians. The arm and stance curves sample the existing combat clock before the attack signal. Flight uses a raised fist for Powered Human and trailing arms for Armored Hero. The landing pose compresses and releases within the existing cancel window.
- `assets/face_import.gd` adds controls to the Godot import only. Keep the seven GLB import settings with the script. Run `godot --headless --path game --import` on checkout. If using a stale editor cache, select the affected models and reimport. Existing Blender sources, GLBs and animation track names are unchanged.
- PoweredHuman uses MaskLenses (53 bones total). ArmoredHero (68), Civilian (56) and the four adult Ped rigs (56 each) use FaceEyes, FaceBrowL, FaceBrowR and FaceMouth. The importer assumes the current separate facial pieces, named head bind, material names and proportions. Recheck face weights when replacing meshes. PedKid and masked robber imports retain their existing controls.
- `visual.say(seconds)` drives timed brow, mouth and gesture motion. Cutscenes estimate duration from subtitle length. There is no phoneme matching. NPC focus positions belong in the parent's local space, including in interiors.
- [Standard](../tests/animation/standard.txt) and [touch overlay](../tests/animation/touch.txt) passed 219 and 222 checks respectively on Linux Godot 4.7.2. Run the two verification commands above. The new checks sample wrist and lead toe positions on stationary contact ticks, along with takeoff, flight, reset, dialogue, gaze and facial controls. They do not measure device performance or guarantee foot placement on uneven terrain. No physical iPad or controller was tested.

To record the reel from the repository root on a graphical host with FFmpeg installed, use an empty capture folder.

```sh
export PATROL_CAPTURE="$(mktemp -d)"
godot --path game --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 30 --resolution 832x468 --script "$PWD/tests/performance_reel.gd"
ffmpeg -framerate 30 -i "$PATROL_CAPTURE/%04d.png" -c:v libx264 -crf 17 -pix_fmt yuv420p -movflags +faststart "$PATROL_CAPTURE/motion.mp4"
```

## Map integration

See [the environment handoff](MAP_HANDOFF.md) for the Westbrook passages, rooftop collision, kit import contract, district landmarks and native test evidence on `dev/map-overhaul`. Merge through review with Claude's integration branch. Keep the existing gameplay and hero assets.

## Combat flow

[Controls, timing, combat captures and validation](../tests/combat/README.md) for `dev/combat-flow`. The attack signal still emits `strike` or `blast`. Resolve the move name from `hero.combat.move` and call the existing landed handler only after a confirmed hit. Parry is a separate confirmed event. Attack targeting now commits when a buffered move actually starts. Keep Claude's traversal changes when integrating, including sprint leaps and overhang recovery.
