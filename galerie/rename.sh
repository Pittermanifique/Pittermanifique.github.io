#!/usr/bin/env bash
set -euo pipefail

DIR="${1:-.}"
COUNT=1

shopt -s nullglob nocaseglob

files=("$DIR"/*.{jpg,jpeg,png,gif,webp,bmp,tif,tiff})
IFS=$'\n' sorted_files=($(printf '%s\n' "${files[@]}" | sort -V))
unset IFS

for file in "${sorted_files[@]}"; do
  [ -f "$file" ] || continue

  ext="${file##*.}"
  ext_lower="$(printf '%s' "$ext" | tr '[:upper:]' '[:lower:]')"
  num="$(printf "$COUNT")"
  target="$DIR/${num}.${ext_lower}"

  if [ "$file" != "$target" ]; then
    mv -n -- "$file" "$target"
    echo "Renommé : $(basename "$file") -> $(basename "$target")"
  fi

  COUNT=$((COUNT + 1))
done