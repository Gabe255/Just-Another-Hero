# Architecture (proposed, Phase 1)

Status: proposal. Nothing below is implemented yet unless marked.

## Engine
- Godot 4.3+, GDScript. Project lives in `game/`.
- Renderer: **Forward+** for PC/handheld targets (outlines, halftone post, dynamic lights).
  Compatibility renderer kept as a fallback profile for weak devices; decide after real-device benchmarks.

## Repository
| Folder | Contents |
|---|---|
| `docs/` | Spec, architecture, milestones, handoffs |
| `references/` | Director-approved concept art only |
| `blender/` | `.blend` sources + Blender Python generators |
| `game/` | Godot project |
| `assets/` | Exported GLB/textures/audio (game-ready) |
| `tools/` | Automation (`verify_env/`, export scripts) |
| `tests/` | Automated tests + manual test specs |

## Runtime systems (one owner script each, no duplicated hero controllers)
- **Input**: one action map; gamepad first. Device detector swaps prompt icons; deadzones and sensitivities in settings.
- **Hero controller**: `CharacterBody3D` + shared movement state machine (ground, air, wall, ledge, swing, flight, recovery).
  Origins (Powered / Armored) are *ability component sets* plugged into the same controller, with their own animations, VFX and sounds.
- **Assists**: each assist (auto vault, ledge grab, wall run, climb, landing roll, recovery, swing targeting, air steering,
  flight stabilization, combat targeting) is a named flag in one settings resource, read by the controller.
- **Combat**: input buffer + per-move cancel windows as data (`.tres`), hit-stop and camera shake as optional settings.
- **Camera**: spring-arm third-person camera with collision; separate tuning for ground, flight and speed.
- **World**: chunk grid streamed by distance + travel direction; interiors streamed separately. Start with one neighbourhood chunk set.
- **Incidents**: one `IncidentDirector` owning incident state, spawns, emergency services, other heroes, news and reputation hooks.
- **NPCs**: simulation tiers (near: full; mid: reduced tick; far: schedule data only).
- **Save**: versioned JSON, write-to-temp then rename; old versions migrated, never deleted.
- **Rendering**: shared toon material (cel ramp + inverted-hull or post outline) and a halftone/speed-line post pass.

## Asset pipeline
Concept art (approved) → Blender model → UV/material → shared humanoid rig → animation → Cycles preview PNG
→ GLB → Godot import test → in-game screenshot. Generated geometry is never "approved" without a reviewed render.
