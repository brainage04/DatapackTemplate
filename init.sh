#!/usr/bin/env bash
set -euo pipefail
if (( $# < 2 || $# > 3 )); then
  echo "Usage: $0 <owner> <datapack_name> [score_prefix]" >&2
  exit 1
fi

insert_spaces() {
  printf '%s\n' "$1" |
    sed -E 's/([a-z0-9])([A-Z])/\1 \2/g'
}

to_snake() {
  printf '%s\n' "$1" |
    sed -E 's/([a-z0-9])([A-Z])/\1_\2/g' |
    tr '[:upper:]' '[:lower:]'
}

initials() {
  to_snake "$1" | sed -E 's/([a-z0-9])[a-z0-9]*/\1/g; s/[^a-z0-9]//g'
}

base=$(dirname "$(readlink -f "$0")")
echo "Updating $base"

owner="$1"
datapack_name="$owner's $(insert_spaces "$2")"
datapack_id="${owner,,}_$(to_snake "$2")"
objective_limit=16
longest_suffix=.config
prefix_limit=$((objective_limit - ${#longest_suffix}))
if (( $# == 3 )); then
  prefix=$3
elif (( ${#datapack_id} <= prefix_limit )); then
  prefix=$datapack_id
else
  prefix="$(initials "$owner")_$(initials "$2")"
fi
if [[ ! $prefix =~ ^[a-z0-9]([a-z0-9_-]*[a-z0-9])?$ || ${#prefix} -gt $prefix_limit ]]; then
  echo "Invalid scoreboard prefix '$prefix'. Pass a short prefix as argument 3 (1-$prefix_limit lowercase letters or digits, with optional internal _ or -)." >&2
  exit 1
fi
echo "Setting scoreboard prefix to $prefix"
echo "Setting owner to $owner"
echo "Setting datapack name to $datapack_name"
echo "Setting datapack id to $datapack_id"

(
  # enable debug tracing
  set -x

  # refactor datapack id/name strings
  find "$base/data" -type f -exec sed -i \
      -e "s/ba_tpl\\./$prefix./g" \
      -e "s/brainage_template/$datapack_id/g" \
      -e "s/Brainage's Template/$datapack_name/g" {} +

  # refactor pack.mcmeta
  sed -i \
      -e "s/Brainage's Template Datapack/$datapack_name Datapack/g" "$base/pack.mcmeta"

  # lastly, refactor data directory
  if [[ $datapack_id != brainage_template ]]; then
    mv "$base"/data/brainage_template "$base"/data/"$datapack_id"
  fi

  rm -rf "$base"/.github
  rm -rf "$base/.omp/skills/verify-datapack-template"
  rm "$(readlink -f "$0")"
)

echo "Refactor completed successfully"