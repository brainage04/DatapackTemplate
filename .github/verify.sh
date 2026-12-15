#!/usr/bin/env bash
set -euo pipefail

cd "${1:?Expected pack output directory}"
pack=DatapackTemplate-mc$(jq -er .id release.json).zip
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
            cat >&3 <<'EOF'
datapack list enabled
scoreboard players get #brainage_template brainage_template.installed
scoreboard players set #brainage_template brainage_template.installed 0
function brainage_template:config/install
scoreboard players get #brainage_template brainage_template.installed
stop
EOF
        fi
    done
exec 3>&-
if grep -Ei "/(ERROR|FATAL)\]|couldn't load|failed to (load|parse)|parse error|whilst parsing|unexpected error|unknown function|incompatible" server.log; then
    exit 1
fi
grep -F 'enabled:' server.log | grep -F "file/$pack"
grep -F 'function' server.log | grep -F 'brainage_template:config/install'
test "$(grep -Fc '#brainage_template has 1' server.log)" -eq 2
