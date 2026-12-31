#!/usr/bin/env bash
# Materialize PokéAPI's non-shiny official artwork once, before Flutter builds.
set -euo pipefail
cd "$(dirname "$0")/.."
revision=98a4cf94388cbe17071e060640be8a217a1c7a93
folder=sprites/pokemon/other/official-artwork
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for executable in git jq convert; do
  command -v "$executable" >/dev/null || { echo "Missing $executable" >&2; exit 1; }
done

# One sparse checkout avoids a REST call per Pokémon. An existing checkout is
# also usable offline, provided it has the pinned revision and clean artwork.
repo=${POKEAPI_SPRITES_DIR:-"$work/sprites"}
if [[ -z "${POKEAPI_SPRITES_DIR:-}" ]]; then
  git init -q "$repo"
  git -C "$repo" remote add origin https://github.com/PokeAPI/sprites.git
  git -C "$repo" fetch -q --filter=blob:none --depth=1 origin "$revision"
  git -C "$repo" sparse-checkout set --no-cone "/$folder/*.png" "/$folder/shiny/*.png"
  git -C "$repo" checkout -q --detach FETCH_HEAD
fi
[[ $(git -C "$repo" rev-parse HEAD) == "$revision" ]] || { echo 'Wrong PokéAPI revision' >&2; exit 1; }
git -C "$repo" diff --quiet HEAD -- "$folder" || { echo 'Modified source images' >&2; exit 1; }

jq -r '.p | to_entries[] | .key, (.value.f // {} | keys[])' assets/dex.json | sort -nu > "$work/ids"
mkdir "$work/webp"
export source_dir="$repo/$folder" target="$work/webp" MAGICK_THREAD_LIMIT=1
# Four ride modes have no separate PNG at this revision. See PokemonArt.
xargs -P 4 -n 1 bash -ec '
  case "$1" in
    10264|10266|10268|10270) exit 0 ;;
  esac
  [[ "$1" =~ ^[0-9]+$ && -s "$source_dir/$1.png" ]] || { echo "No artwork for $1" >&2; exit 1; }
  convert "$source_dir/$1.png" -resize 224x224 -strip -quality 78 \
    -define webp:method=5 -define webp:alpha-quality=80 "$target/$1.webp"
' _ < "$work/ids"

# Leave the previous collection intact if the download or conversion fails.
mkdir -p assets/pokemon
rm -f assets/pokemon/*.webp
mv "$target"/*.webp assets/pokemon/
wc -c assets/pokemon/*.webp | tail -1

# Smaller national shiny previews, kept out of the standard artwork directory.
mkdir -p "$work/shiny" assets/shiny
export shiny="$work/shiny"
jq -r '.p | keys[]' assets/dex.json | xargs -P 4 -n 1 bash -ec '
  if [[ -s "$source_dir/shiny/$1.png" ]]; then
    convert "$source_dir/shiny/$1.png" -resize 132x132 -strip -quality 70 "$shiny/$1.webp"
  fi
' _
test -f "$work/shiny/1.webp"
rm -f assets/shiny/*.webp
mv "$work/shiny"/*.webp assets/shiny/
