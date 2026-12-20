#!/usr/bin/env bash
# Verifies the cloud toolchain. Usage: GODOT=/path/to/godot tools/verify_env/run.sh
# Needs: blender, python3-numpy (glTF export), mesa-vulkan-drivers (Forward+ on CPU), xvfb.
set -u
HERE=$(cd "$(dirname "$0")" && pwd); OUT=$(mktemp -d); GODOT=${GODOT:-godot}; fail=0
ok() { echo "PASS $1"; }; bad() { echo "FAIL $1"; fail=1; }
blender --version | head -1
blender -b --python-exit-code 1 -P "$HERE/blender_smoke.py" -- "$OUT" 2>&1 | grep -q SCRIPT_OK && ok "blender script/render/save/export" || bad "blender smoke"
for f in preview.png test.blend test.glb; do [ -s "$OUT/$f" ] && ok "wrote $f" || bad "missing $f"; done
blender -b -P "$HERE/blender_check_glb.py" -- "$OUT/test.glb" 2>&1 | grep -q "CHECK actions \[('Bend" && ok "glb keeps rig + action" || bad "glb re-import"
P="$OUT/gp"; mkdir -p "$P"; printf 'config_version=5\n[application]\nconfig/name="verify"\n' > "$P/project.godot"
"$GODOT" --version
GLB="$OUT/test.glb" XDG_DATA_HOME="$OUT/x" timeout 120 "$GODOT" --headless --path "$P" -s "$HERE/godot_load_glb.gd" 2>&1 | grep -q 'GODOT err=0 skeletons=1 bones=2 anims=\["Bend"\]' && ok "godot imports glb with skeleton + anim" || bad "godot glb"
printf '[rendering]\nrenderer/rendering_method="forward_plus"\n' >> "$P/project.godot"
for drv in vulkan opengl3; do
  OUT="$OUT/$drv.png" XDG_DATA_HOME="$OUT/x" timeout 120 xvfb-run -a -s "-screen 0 640x360x24" "$GODOT" --path "$P" --resolution 640x360 --rendering-driver $drv -s "$HERE/godot_render.gd" >/dev/null 2>&1
  [ -s "$OUT/$drv.png" ] && ok "godot renders a frame ($drv)" || bad "godot render $drv"
done
echo "artifacts: $OUT"; exit $fail
