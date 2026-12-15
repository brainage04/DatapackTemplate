#!/usr/bin/env bash
set -euo pipefail

manifest=https://piston-meta.mojang.com/mc/game/version_manifest_v2.json
oldest=1.18
current=26.4

releases() {
    curl -fsSL "$manifest" | jq -ce --arg oldest "$oldest" --arg current "$current" '
        [.versions[] | select(.type == "release")] |
        (map(.id) | index($current) // error("Missing release \($current)")) as $start |
        (map(.id) | index($oldest) // error("Missing release \($oldest)")) as $end |
        .[$start:$end+1]'
}

if [[ ${1:-} == matrix ]]; then
    releases | jq -c 'map(.id)'
    exit
fi

version=${1:?Expected a Minecraft release or matrix}
work=${2:?Expected a fresh output directory}
mkdir -p "$work"
work=$(realpath "$work")
cd "$(dirname "$0")/.."

fetch() {
    local url=$1 sha=$2 file=$3
    if [[ ! -f $file ]]; then
        curl -fsSL "$url" -o "$file"
    fi
    echo "$sha  $file" | sha1sum -c -
}

release=$(releases | jq -ce --arg v "$version" 'map(select(.id == $v))[0] // error("Unsupported release \($v)")')
fetch "$(jq -er .url <<<"$release")" "$(jq -er .sha1 <<<"$release")" "$work/release.json"
server=$(jq -ce .downloads.server "$work/release.json")
fetch "$(jq -er .url <<<"$server")" "$(jq -er .sha1 <<<"$server")" "$work/server.jar"
jq -er .javaVersion.majorVersion "$work/release.json" > "$work/java"
format=$(unzip -p "$work/server.jar" version.json | jq -ce '.pack_version')
mkdir "$work/pack"
cp -R data "$work/pack/"
jq -e --argjson f "$format" '
    .pack |= ({description} + (
        if $f.data then {pack_format: $f.data}
        elif $f.data_major and $f.data_minor then
            [$f.data_major, $f.data_minor] as $bounds | {min_format: $bounds, max_format: $bounds}
        else error("Missing data pack format") end))' pack.mcmeta > "$work/pack/pack.mcmeta"
if [[ $version == "$current" ]]; then
    diff -u <(jq -S . pack.mcmeta) <(jq -S . "$work/pack/pack.mcmeta")
fi
cd "$work/pack"
cat pack.mcmeta
major=$(jq '.pack.pack_format // .pack.min_format[0]' pack.mcmeta)
chat_events=71
singular_functions=48
if (( major < chat_events )); then
    sed -i -e 's/"hover_event"/"hoverEvent"/g' -e 's/"value"/"contents"/g' \
           -e 's/"click_event"/"clickEvent"/g' -e 's/"command"/"value"/g' \
           data/brainage_template/function/{load,config/{new_player_joined,config}}.mcfunction
fi
if (( major < singular_functions )); then
    mv data/brainage_template/{function,functions}
    mv data/minecraft/tags/{function,functions}
fi
zip -q -r "$work/DatapackTemplate-mc$version.zip" pack.mcmeta data
