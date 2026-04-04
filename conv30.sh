#!/usr/bin/env bash

shopt -s nullglob

for file in *.mp4 *.mkv *.mov; do
  # Skip already processed files
  [[ "$file" == *_cfr.mp4 ]] && continue

  filename="${file%.*}"
  output="${filename}_cfr.mp4"

  # Skip if output already exists
  if [[ -f "$output" ]]; then
    echo "Skipping (already exists): $output"
    continue
  fi

  echo "Processing: $file → $output"

  ffmpeg -hide_banner -loglevel error -stats \
    -i "$file" \
    -r 30 -vsync cfr \
    -c:v libx264 -preset fast -crf 18 \
    -c:a copy \
    "$output"

  # Check if ffmpeg succeeded
  if [[ $? -eq 0 ]]; then
    echo "Done: $output"
  else
    echo "Failed: $file"
    rm -f "$output"  # remove broken output
  fi
done