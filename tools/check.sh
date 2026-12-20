#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
root=$PWD
mkdir -p .checks
echo "*" > .checks/.gitignore
out=$(mktemp -d "$root/.checks/run.XXXXXX")
echo "Results in $out"
cd "$out"
export HOME="$out"
cp "$root/game/project.godot" "$root/tests/probe.gd" .
blender --version
godot --version
blender -b --factory-startup --python-exit-code 1 -P "$root/blender/probe.py"
blender -b probe.blend --python-exit-code 1 --python-expr 'import bpy; assert bpy.context.scene.frame_end == 25'
timeout 30 godot --headless --path . --script probe.gd
