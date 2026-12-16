#!/usr/bin/env bash
set -euo pipefail
if ! command -v godot >/dev/null; then
  tmp=$(mktemp -d)
  base=https://github.com/godotengine/godot-builds/releases/download/4.5.1-stable/Godot_v4.5.1-stable
  curl -fsSL --retry 3 "$base"_linux.x86_64.zip -o "$tmp/editor.zip"
  unzip -q "$tmp/editor.zip" -d "$tmp"
  mv "$tmp"/Godot* "$tmp/godot"
  export PATH="$tmp:$PATH"
  curl -fsSL --retry 3 "$base"_export_templates.tpz -o "$tmp/templates.zip"
  dest="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/4.5.1.stable"
  mkdir -p "$dest"
  unzip -jo "$tmp/templates.zip" templates/web_nothreads_release.zip -d "$dest"
fi
mkdir -p dist
godot --headless --import
godot --headless --export-release Web dist/index.html
cp boot.js dist/
gzip -fn dist/index.wasm
test "$(stat -c%s dist/index.wasm.gz)" -lt 26214400
