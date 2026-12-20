# Supporting hero asset pass

Daybreak is an original white-and-gold solar hero, based on the director-approved concept: gold shoulder shells, high collar, integrated boots, swept dark hair, gold gauntlets, bright solar energy. No cape or copied Sentry symbols. Flashpoint is provisional: crimson/white suit, narrow illuminated goggles and swept helmet fins. Match the director's chosen reference before final approval.

Run from repository root with Blender 4.3.x:

```sh
blender -b -t 4 --python blender/supporting/build.py -- Daybreak export front three side back face
blender -b -t 4 --python blender/supporting/build.py -- Flashpoint export front three side back face
```

Outputs: editable blend in blender/supporting, GLB in game/assets/supporting, render previews in docs/art/supporting. The script reuses the original pair's geometry helpers and 52-bone rig, but defines new costume geometry. Original protagonist files are not modified. No Godot integration yet. The generation script has not been executed: geometry, rig weights, UVs, export and reference accuracy require Blender runtime validation and visual review. These are drafts, not approved finished models. Robber, The Director and Nocturnal remain separate upcoming assets.
