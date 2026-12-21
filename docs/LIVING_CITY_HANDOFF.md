# Living city · handoff (branch dev/living-city)

Built on dev/gameplay 8963d09. The approved hero and civilian models are untouched.

## Systems added
| File | What it does |
|---|---|
| `game/npc.gd` | Pedestrian on the Civilian rig. Per-NPC recolor (shared cached materials), procedural walk/sit/phone/react/flee poses, speech bubble, traits (fan, nervous, skeptic, brave, busy, chatty), memory counters. |
| `game/city.gd` | Crowd of 18 with routines (stroll, shops, benches, bus stop, crosswalk on the walk signal, phone breaks). Distance tiers: <20 m full animation, <42 m every 3rd frame, beyond that hidden, logic only. City clock (1 real s = 1 game min), suspicion, wallet and bag, Jordan, shop/TV/bed/fridge/closet interactions, saves `profile.data.city`. |
| `game/interiors.gd` | Parkside Market, Harbor Coffee, Sunrise Corner Store and apartment 4B, built on demand at z=400 and freed on exit. Staff, customers, spots. Ceiling collides only with the hero (layer 2), so the camera can sit above it. A shadow-only slab blocks the sun. |
| `game/events.gd` | Independent emergencies after the courier incident closes: robbery (chase, cash, return), rooftop rescue (70 s grip timer), traffic accident (first aid, CityWatch report, lift, medics). Success/fail outcomes, reputation, news, Jordan and Theo react. |
| `game/comic_fx.gd` | Comic impact words with starburst on every landed hit; combo counter in `patrol.gd`. |
| `game/touch_button.gd` | Round touch buttons in a thumb arc; USE and DOWN appear only when relevant. |

## Changes to existing code
- `block.gd`: box pedestrians removed. Cars yield to anyone on the crosswalk and stop 6 m short of a crash (`walkers`, `hazard_z`).
- `patrol.gd`: generic `dialog()` menu page, phone gains event report and Bag, new HUD (fading status and objective cards, prompt pill, toast), restyled menus, W/S/E menu keys.
- `controls.gd`: arrow keys orbit the camera.
- `hero.gd`: swinging removed at the director's request. `bounds` keeps the out-of-area reset working inside interiors.
- `profile.gd`: `city` must be a Dictionary; older saves get an empty one.

## Controls
WASD move, mouse or arrow keys camera, E use/confirm, Tab phone, Esc pause. Controller: left stick move, right stick camera, D-pad up use, Back phone, Start pause. Menus accept stick, D-pad, A/B (Cross/Circle on PlayStation), W/S/E, Enter/Esc and touch.

## Tests
`--verify` and `--verify --touch` both pass. The new checks cover the crowd, tiers, crosswalk yield, reactions and memory, all three emergencies, interiors, controller shopping, Jordan's schedule and dialogue, the cover story, private change, the bed save and malformed-save rejection, keyboard menus, and combo words. Screenshots: `tests/living/`.

## Known limits
- Interior geometry and street props are still primitive boxes. This is the next art pass.
- NPCs walk straight lines on sidewalk lanes, with no navmesh or avoidance between NPCs.
- Headless 300-tick time rose from ~105 ms to ~200 ms with the crowd. Rendered FPS has not been measured on target hardware.
- Rescue grabs need the suit. Civilians can tackle the robber and give first aid.
- No web build was made (director instruction).

## UI integration after Claude b8c3f69

The comic hit words and floating NPC speech notes above are historical. Characters now emit speech to a shared subtitle area. The district, objective, waypoint and combat feedback live in the HUD. See [gameplay handoff](GAMEPLAY_HANDOFF.md) and [native screenshots](../tests/hud). The rooftop rescue now sits outside the wall and keeps the player's hands occupied until the worker reaches street level. Reusable geometry helpers create a train only when building the station.
