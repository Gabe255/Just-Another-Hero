#!/bin/sh
# Run from a clean checkout. No game project or export templates required.
set -eu
cd "$(dirname "$0")/.."
root=$PWD
mkdir -p .godot
testdir=$(mktemp -d "$root/.godot/check-XXXXXX")
touch "$testdir/project.godot"
cp tests/rig_check.gd "$testdir/"
for id in PoweredHuman ArmoredHero Civilian; do
 blender -t 2 -b "blender/pair/$id.blend" --python-exit-code 1 --python-expr '
import bpy as b, bmesh
objects=[o for o in b.context.scene.objects if o.type=="MESH"]
verts=faces=triangles=0
for o in objects:
 d=o.data
 assert d.uv_layers.active and o.find_armature()
 assert all(abs(sum(g.weight for g in v.groups)-1)<.00001 for v in d.vertices)
 bm=bmesh.new()
 bm.from_mesh(d)
 assert all(e.is_manifold for e in bm.edges)
 assert all(f.calc_area()>1e-12 for f in bm.faces)
 bm.free()
 verts+=len(d.vertices)
 faces+=len(d.polygons)
 triangles+=len(d.loop_triangles)
assert triangles
print("SOURCE",o.find_armature().name,verts,"vertices",faces,"faces",triangles,"triangles. UV, manifold edge and weight sum checks passed.")'
done
timeout 30 godot --headless --path "$testdir" --script rig_check.gd -- "$root/game/assets/heroes"
