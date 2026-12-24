#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
.github/pack.sh "$(.github/pack.sh matrix | jq -er '.[0]')" "$work/build"
.github/verify.sh "$work/build" brainage_template ba_tpl
.github/verify-initialized.sh "$work/build"
echo 'The template and a pack made from it load and install'
