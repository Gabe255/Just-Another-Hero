# Armored Hero • review build 1

[Front](../previews/front.png) · [Three-quarter](../previews/three.png) · [Side](../previews/side.png) · [Rear](../previews/back.png) · [Helmet off](../previews/open.png) · [Glide](../previews/wings.png)

The supplied sheet guided the V visor, segmented chest, hip guards, boots and blue wing blades. The underside, face, rear plates and deployment motion are interpretations pending director review. No concept sheet was committed.

## Asset notes

Open blender/ArmoredHero.blend in Blender 4.3.2. Select the armature and switch actions in the Action Editor. Idle spans frames 1–73 at 24 fps. Deploy and Retract are independent demonstrations starting from the closed suit. Reverse them to return. Layering clips requires filtering conflicting tracks first.

The source has 26,606 vertices and 25,422 faces. The export contains 52,076 triangles including hidden geometry. Each rigid component is assigned at full weight to one bone. The build found zero nonmanifold edges, zero faces below 1e-11 square meters and zero vertices outside weight tolerance. Separate overlapping shells are intentional. There is no facial or finger articulation. Test joint clearance in extreme poses before gameplay approval. Smart UVs are provisional.

The Blender file uses a normal-based stepped palette. GLB stores standard PBR and emission. In Godot call `preload("res://assets/armor.gd").apply_to(mesh_instance)` after spawning the GLB to apply matching bands. Headless tests check assignment only. Inspect under actual game lighting before signing off. No device performance claim.

## Reproduction

In a disposable checkout with blender, game/assets and previews directories, run the following from the repository root. Regeneration replaces the generated files, including manual edits. Retain edited masters separately.

    blender -b --python-exit-code 1 -P blender/hero.py -- export full front back side three wings open

Use the foundation project or create an empty game/project.godot in the test checkout. Run `timeout 30 godot --headless --path game --script ../tests/validate.gd`. See [observed results](../tests/results.txt). The verifier samples poses and compares the idle chest endpoints. It does not certify animation quality.
