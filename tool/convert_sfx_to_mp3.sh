#!/usr/bin/env bash
set -euo pipefail

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "FFmpeg is required to convert the CC0 sound effects." >&2
  exit 1
fi

count=0
for source in assets/sfx/*.wav; do
  [[ -f "$source" ]] || continue
  target="${source%.wav}.mp3"
  ffmpeg -hide_banner -loglevel error -nostdin -y -i "$source" -codec:a libmp3lame -q:a 4 "$target"
  [[ -s "$target" ]] || { echo "MP3 conversion failed: $target" >&2; exit 1; }
  count=$((count + 1))
done

if [[ "$count" -eq 0 ]]; then
  echo "No WAV sound effects found in assets/sfx." >&2
  exit 1
fi

echo "Converted $count CC0 sound effects to MP3."
