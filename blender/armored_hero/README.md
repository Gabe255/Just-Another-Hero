# Armored Hero: model v1

Generated entirely by script from `references/hero_sheet_v1.png` (Armored Hero panel).

| File | What |
|---|---|
| `build.py` | Builds skeleton, armor mesh, UVs, Idle action; saves `.blend`, exports `.glb` |
| `render.py` | Cel-shaded EEVEE previews (toon ramp, ink outline). Preview-only shading |
| `validate.py` | Weights, topology, rig, loop, pose test, GLB re-import |
| `godot_check.gd` | Loads GLB in Godot 4.3, plays Idle, renders frames |
| `armored_hero.blend` | Editable source |
| `../../assets/characters/armored_hero/armored_hero.glb` | Game-ready export (1.26 MB) |
| `previews/` | front / three_quarter / side / back, idle frame 30, pose test, Godot runtime shot |
| `validation.txt` | Raw output of the last validation run |

Rebuild: `blender -b --python-exit-code 1 -P build.py -- OUT && xvfb-run -a blender -b OUT/armored_hero.blend -P render.py -- OUT`

## Numbers (from validation.txt)
- 15,490 vertices, 30,504 triangles, 1 mesh, 4 materials (Black, Graphite, Silver, Energy_Blue emissive), 1 UV map.
- 24 bones: Hips, Spine, Spine1, Spine2, Neck, Head, and per side Shoulder, UpperArm, ForeArm, Hand, UpLeg, Leg, Foot, Toes, Wing.
- Idle: 60 frames @ 30 fps, first frame = last frame (seamless loop).
- Every vertex weighted 1.0 to exactly one bone (rigid armor plates: they move, never stretch).

## Validation: all PASS
- Blender: 0 unweighted vertices, no stray groups, no polygons over 8 sides, UVs present.
- Pose test: every limb, head and wing bone moves its plates.
- GLB re-import: 1 armature, 24 bones, 1 skinned mesh, Idle action.
- Godot 4.3: loads with no errors, 24 bones, 4 surfaces, skin attached, Idle plays (head moves 2.2 cm).

## Not done yet (honest)
- **Fidelity:** shapes are clean hard-surface plates, simpler than the concept art's sculpted curves. Needs a director review pass.
- **Retractable helmet:** the helmet is its own set of plates on the Head bone, but there is no retract animation or shape yet.
- **Wings:** folded pose only; the deploy animation isn't authored.
- **In-game cel shading:** the toon look exists only in Blender previews. Godot currently uses default shading; the toon shader is Milestone 1c.
- **Rigid weights:** extreme poses open small gaps at shoulders and hips (see `previews/pose_test.png`).
- No face rig (helmeted character), no finger bones (fists are fixed).
