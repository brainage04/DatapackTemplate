#!/usr/bin/env bash
set -euo pipefail

build=$(realpath "${1:?Expected pack output directory}")
cd "$(dirname "$0")/.."
work=$build/initialized
mkdir "$work"
cp -R init.sh pack.mcmeta data "$work/"
"$work/init.sh" SampleOwner OrchardTools
if grep -rniE "ba_tpl|brainage" "$work/data" "$work/pack.mcmeta"; then
    echo "The template's own names are still in the initialized pack" >&2
    exit 1
fi
cp "$build/release.json" "$build/server.jar" "$work/"
(cd "$work" && zip -q -r "DatapackTemplate-mc$(jq -er .id release.json).zip" pack.mcmeta data)
.github/verify.sh "$work" sampleowner_orchard_tools so_ot
