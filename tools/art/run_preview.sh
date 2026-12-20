#!/usr/bin/env bash
# Renders a character GLB with the comic shader in Godot (Compatibility renderer, software GL is fine).
# Usage: GODOT=... tools/art/run_preview.sh model.glb out_dir
set -eu
REPO=$(cd "$(dirname "$0")/../.." && pwd); GLB=$(realpath "$1"); OUT=$(realpath -m "$2"); mkdir -p "$OUT"
P=$(mktemp -d); ln -s "$REPO/game/assets" "$P/assets"
printf 'config_version=5\n[application]\nconfig/name="preview"\nconfig/features=PackedStringArray("4.7", "GL Compatibility")\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n' > "$P/project.godot"
for pose in 0 1; do
  GLB="$GLB" OUT="$OUT" POSE=$pose XDG_DATA_HOME="$P/x" timeout 300 xvfb-run -a -s "-screen 0 720x960x24" "${GODOT:-godot}" \
    --path "$P" --resolution 720x960 -s "$REPO/tools/art/preview_character.gd" 2>&1 | grep -E "PREVIEW_OK|SCRIPT ERROR|ERROR" | head -5
done
