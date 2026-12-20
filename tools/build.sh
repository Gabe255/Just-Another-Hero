#!/bin/sh
set -eu
cd "$(dirname "$0")/../game"
mkdir -p ../../build/web
godot --headless --import
godot --headless --export-release Web
godot --headless --export-release Linux
