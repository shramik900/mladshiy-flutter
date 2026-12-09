#!/usr/bin/env bash
set -euo pipefail

# Kenney Mini Characters (CC0 1.0), pinned source revision.
# character-male-a.glb references this relative path at import time.
source_url="https://raw.githubusercontent.com/shorepine/kenney/3694c6879e487c108f55677be7dd2ca75b07cc3b/3d/mini-characters/Textures/colormap.png"
expected_blob="166a545e0e6fda582acc5b6475643acba1288bd7"
target="assets/models/Textures/colormap.png"

mkdir -p "$(dirname "$target")"
if [[ -s "$target" ]] && [[ "$(git hash-object "$target")" == "$expected_blob" ]]; then
  echo "Kenney character texture already verified."
  exit 0
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
curl --fail --location --silent --show-error --retry 3 --connect-timeout 15 --max-time 90 "$source_url" -o "$tmp"
actual_blob="$(git hash-object "$tmp")"
if [[ "$actual_blob" != "$expected_blob" ]]; then
  echo "Kenney texture checksum mismatch: expected $expected_blob, got $actual_blob" >&2
  exit 1
fi
mv "$tmp" "$target"
echo "Installed verified Kenney CC0 texture at $target."
