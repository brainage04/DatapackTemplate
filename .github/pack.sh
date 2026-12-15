#!/usr/bin/env bash
set -euo pipefail

manifest=https://piston-meta.mojang.com/mc/game/version_manifest_v2.json
oldest=1.13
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
case $version in
    1.13|1.13.*)
        format=$(unzip -p "$work/server.jar" pack.mcmeta | jq -ce '.pack.pack_format') ;;
    *)
        format=$(unzip -p "$work/server.jar" version.json | jq -ce '.pack_version') ;;
esac
mkdir "$work/pack"
cp -R data "$work/pack/"
jq -e --argjson f "$format" '
    .pack |= ({description} + (
        if ($f | type) == "number" then {pack_format: $f}
        elif $f.data then {pack_format: $f.data}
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
schedule_clear=5
functions=data/brainage_template/function
if (( major < chat_events )); then
    case $version in
        1.13|1.13.*|1.14|1.14.*|1.15|1.15.*) hover_text=value ;;
        *) hover_text=contents ;;
    esac
    sed -i -e 's/"hover_event"/"hoverEvent"/g' -e "s/\"value\"/\"$hover_text\"/g" \
           -e 's/"click_event"/"clickEvent"/g' -e 's/"command"/"value"/g' \
           "$functions"/{load,config/{new_player_joined,config}}.mcfunction
fi
if (( major < schedule_clear )); then
    sed -i '/^schedule clear /d' "$functions/load.mcfunction"
    sed -i 's/^schedule function .*/scoreboard players set #timer ba_tpl.active 0/' "$functions/loops/1_second.mcfunction"
    cat >> "$functions/tick.mcfunction" <<'EOF'

scoreboard players add #timer ba_tpl.active 1
execute if score #timer ba_tpl.active matches 20.. run function brainage_template:loops/1_second
EOF
fi
if (( major < singular_functions )); then
    mv data/brainage_template/{function,functions}
    mv data/minecraft/tags/{function,functions}
fi
zip -q -r "$work/DatapackTemplate-mc$version.zip" pack.mcmeta data
