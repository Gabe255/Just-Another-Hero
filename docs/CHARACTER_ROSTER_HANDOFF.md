# Character roster handoff

## Locked assets
Never regenerate or modify the three approved protagonist .blend or GLB files. The new generators use the existing rig and helpers without editing that source. All output paths are separate.

## Draft coverage
- Daybreak and Flashpoint: supporting generator.
- Three street NPC outfits: street_npcs generator.
- The Director, Cast henchman, Nocturnal and Blackout (separate provisional drafts until naming is confirmed), Crashout, Glitch, Mirage, Heavyweight, Dead Channel and Copycat.
- Echo, Overkill, Frostbite, Astra, Gold Standard and Rubberband.

The Director must retain featureless white head, black suit, white gloves and tall hat. Nocturnal's hood and Blackout's shadow form are provisional. Other designs are unapproved starting points, not final concepts. The roster uses several shared silhouette recipes; individual refinement and reference matching remain required. No weapons or external assets.

## One command
From repo root, Blender 4.3.x installed:
```sh
python3 tools/build_character_assets.py Daybreak Flashpoint RobberStreet TheDirector Nocturnal
python3 tools/build_character_assets.py
python3 tools/build_character_assets.py --check-only
```
First command is the recommended smoke build, then expand. The tool stops on Blender failures and checks the GLB header, mesh/skin, compatible joints and Idle clip. It does not certify visual quality, manifold geometry, correct deformation, or Godot runtime. Inspect the actual Blender turnaround renders and run the existing rig checks before integration. Fix any source issues discovered by Blender; no output has been executed or validated in this environment.

## Gameplay handoff
Assets are intentionally isolated from the live game. After approval, merge the new assets into a gameplay integration branch and add a separate NPC avatar resource path, leaving the protagonist selection untouched. Use low-detail models for distant crowds. Replace the current robber recolor only when a validated GLB is present. The HeroLink roster is currently simulated; visible patrols require separate navigation and animation integration.

Named supporting civilian characters and emergency-service outfits still require individual design approval and production. The full story, advanced AI, city streaming and release work are outside this asset commit.
