#!/usr/bin/env bash
set -euo pipefail

cd "${1:?Expected pack output directory}"
namespace=${2:?Expected the namespace of the pack}
prefix=${3:?Expected the scoreboard prefix of the pack}
pack=DatapackTemplate-mc$(jq -er .id release.json).zip
unzip -q "$pack" -d unpacked
functions=$(dirname unpacked/data/"$namespace"/function*/load.mcfunction)

# A function that calls a missing function runs on, with nothing in the server log.
while read -r name; do
    if [[ ! -f $functions/$name.mcfunction ]]; then
        echo "Missing function $namespace:$name" >&2
        exit 1
    fi
done < <(grep -rhoE "$namespace:[a-z0-9_/.-]+" unpacked/data | cut -d: -f2 | sort -u)

expected="ABOUT runs /trigger $prefix.about and shows /trigger $prefix.about
CONFIG runs /trigger $prefix.config and shows /trigger $prefix.config"
for message in load config/new_player_joined; do
    buttons=$(sed -n 's/^tellraw @. //p' "$functions/$message.mcfunction" | jq -r '
        .[] | (.click_event.command // .clickEvent.value // empty) as $run |
        (.hover_event // .hoverEvent | tostring | scan("/trigger [^\"\\\\]+")) as $shown |
        "\(.text) runs \($run) and shows \($shown)"')
    if [[ $buttons != "$expected" ]]; then
        printf 'Wrong chat buttons in %s:\n%s\n' "$message" "$buttons" >&2
        exit 1
    fi
done

mkdir world
mkdir world/datapacks
cp "$pack" world/datapacks/
echo eula=true > eula.txt
cat > server.properties <<'EOF'
server-ip=127.0.0.1
server-port=0
view-distance=2
simulation-distance=2
EOF

mkfifo console
exec 3<>console
server_timeout=4m
timeout --kill-after=15s "$server_timeout" java -XX:ActiveProcessorCount=2 -Xmx1500M -jar server.jar nogui <console 3>&- 2>&1 |
    tee server.log | while IFS= read -r line; do
        echo "$line"
        if [[ $line == *'Done ('*'For help'* ]]; then
            cat >&3 <<EOF
datapack list enabled
scoreboard players get #pack $prefix.active
scoreboard players set #pack $prefix.active 0
function $namespace:config/install
scoreboard players get #pack $prefix.active
stop
EOF
        fi
    done
exec 3>&-
if grep -Ei "/(ERROR|FATAL)\]|couldn't load|failed to (load|parse)|parse error|whilst parsing|unexpected error|unknown function|incompatible" server.log; then
    exit 1
fi
grep -F 'enabled:' server.log | grep -F "file/$pack"
grep -F 'function' server.log | grep -F "$namespace:config/install"
test "$(grep -Fc '#pack has 1' server.log)" -eq 2
