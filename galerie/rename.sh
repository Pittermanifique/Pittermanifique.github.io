#!/usr/bin/env bash
set -euo pipefail

DIR="${1:-.}"
QUALITY="${2}"
COUNT=1

if ! command -v magick >/dev/null 2>&1; then
  echo "Erreur : ImageMagick ('magick') n'est pas installé." >&2
  exit 1
fi

shopt -s nullglob nocaseglob

files=("$DIR"/*.{jpg,jpeg,png,gif,webp,bmp,tif,tiff})
IFS=$'\n' sorted_files=($(printf '%s\n' "${files[@]}" | sort -V))
unset IFS

echo "reduction: ${QUALITY}%"

for file in "${sorted_files[@]}"; do
  [ -f "$file" ] || continue

  ext="${file##*.}"
  ext_lower="$(printf '%s' "$ext" | tr '[:upper:]' '[:lower:]')"
  num="$(printf "$COUNT")"
  target="$DIR/${num}.${ext_lower}"
  tmp_file="$(mktemp "$DIR/.tmp_img_XXXXXX.${ext_lower}")"

  magick "$file" -strip -quality "$QUALITY" "$tmp_file"

  if [ "$file" != "$target" ]; then
    rm -f -- "$file"
  fi
  mv -f -- "$tmp_file" "$target"

  echo "Traité : $(basename "$file") -> $(basename "$target")"
  COUNT=$((COUNT + 1))
done