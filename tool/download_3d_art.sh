#!/usr/bin/env bash
set -euo pipefail

# CC0 3D renders from 3dicons.co. Downloaded at build time so the APK
# contains local WebP files and does not depend on image hosting at runtime.
mkdir -p assets/images
manifest="assets/images/SHA256SUMS"
: > "$manifest"

download_art() {
  local name="$1"
  local url="$2"
  local target="assets/images/$name"

  if curl --fail --location --silent --show-error --retry 3 --connect-timeout 15 --max-time 90 "$url" -o "$target"; then
    local mime
    mime="$(file --brief --mime-type "$target" 2>/dev/null || true)"
    if [[ "$mime" == "image/webp" && -s "$target" ]]; then
      sha256sum "$target" >> "$manifest"
      echo "Downloaded $target ($mime)"
    else
      echo "Invalid image payload for $target ($mime); keeping Flutter fallback." >&2
      rm -f "$target"
    fi
  else
    echo "Could not download $target; keeping Flutter fallback." >&2
    rm -f "$target"
  fi
}

download_art "headphone.webp" "https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/b81ead-headphone/dynamic/400/color.webp"
download_art "calculator.webp" "https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/dd7474-calculator/dynamic/400/color.webp"
download_art "picture.webp" "https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/19312f-picture/dynamic/400/color.webp"
download_art "puzzle.webp" "https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/a68576-puzzle/dynamic/400/color.webp"
download_art "leaf.webp" "https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/2c84d9-leaf/dynamic/400/color.webp"
download_art "travel.webp" "https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/fa6099-travel/dynamic/400/color.webp"
download_art "notebook.webp" "https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/628100-notebook/dynamic/400/color.webp"
download_art "rocket.webp" "https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/744cc0-rocket/dynamic/400/color.webp"
download_art "money-bag.webp" "https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/36f0c6-money-bag/dynamic/400/color.webp"
download_art "shape.webp" "https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/1c6625-3d/front/400/color.webp"

echo "3D illustration download pass complete. Available files: $(find assets/images -maxdepth 1 -name '*.webp' | wc -l | tr -d ' ')"
