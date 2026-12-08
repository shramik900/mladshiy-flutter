#!/usr/bin/env bash
set -euo pipefail

# flutter_inappwebview_android 1.1.3 still references the legacy
# proguard-android.txt file, which AGP 9 rejects. Patch only the resolved
# pub-cache copy for this build; no third-party source is committed or altered.
cache_root="${PUB_CACHE:-$HOME/.pub-cache}"
package_dir="$(find "$cache_root/hosted/pub.dev" -maxdepth 1 -type d -name 'flutter_inappwebview_android-*' -print | sort -V | tail -n 1)"

if [[ -z "$package_dir" ]]; then
  echo "flutter_inappwebview_android package not found; no compatibility patch needed."
  exit 0
fi

build_file="$package_dir/android/build.gradle"
if [[ ! -f "$build_file" ]]; then
  echo "Android Gradle file not found at $build_file; no compatibility patch needed."
  exit 0
fi

if grep -q "proguard-android.txt" "$build_file"; then
  sed -i "s/proguard-android\.txt/proguard-android-optimize.txt/g" "$build_file"
  echo "Patched legacy ProGuard filename in $(basename "$package_dir")."
else
  echo "Resolved WebView plugin already uses the AGP 9-compatible ProGuard file."
fi

if grep -q "proguard-android.txt" "$build_file"; then
  echo "Legacy ProGuard filename remains after patch." >&2
  exit 1
fi
