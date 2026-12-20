# Street NPC / robber asset production

Three draft variants: olive hoodie (folded hood), burgundy bomber jacket, navy track jacket. Different hair silhouettes, facial proportions and palettes. These are fictional character costumes, not indicators of criminality: use the same clothing for ordinary residents when appropriate; the game event identifies the role. No weapons included. Existing cash bag remains an event prop.

From the repository root:

```sh
for model in RobberStreet RobberBomber RobberTrack; do
  blender -b -t 4 --python blender/street_npcs/build.py -- "$model" export front three side back face
done
```

Outputs: separate .blend files, GLBs and turnarounds under the street_npcs directories. Reuses the tested civilian 52-bone rig and idle pipeline, with new jacket panels and head variants. Original protagonist files remain untouched.

Required review: execute Blender, inspect head/neck joins and jacket seam intersections, audit UVs and weights, import GLBs in Godot, test walk/run/idle and surrender animations. No generation or runtime validation has occurred here. These are source scripts, not finished model assets. Integrate only after approval, replacing the current robber's civilian recolor through a dedicated NPC outfit path, not modifying the protagonist.
