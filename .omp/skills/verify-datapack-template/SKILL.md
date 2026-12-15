---
name: verify-datapack-template
description: Verify DatapackTemplate with the Linux initializer after changes to pack identity, function references, one-time setup.
---

# Verify DatapackTemplate

## Doctor

Run `test -x init.sh && test -f .github/workflows/init.yml && test -d data/brainage_template` in the checkout root first and after any surprise. Stop on failure.

## Launch

Use a fresh checkout. Run this batch once in Bash. Do not share the checkout between concurrent runs.

```bash
set -euo pipefail
mkdir -p "$HOME/agent-work/verification/verify/datapack-template"
out=$(mktemp -d "$HOME/agent-work/verification/verify/datapack-template/run.XXXXXX")
echo "$out"
(
set -x
test -x init.sh
test -f .github/workflows/init.yml
test -d data/brainage_template
tmp=$(mktemp -d ./init-proof.XXXXXX)
trap 'rm -rf -- "$tmp"' EXIT
cp -R init.sh pack.mcmeta data .github .omp "$tmp/"
if (cd "$tmp" && bash ./init.sh SampleOwner OrchardTools toolong123); then exit 1; fi
test -d "$tmp/data/brainage_template"
(cd "$tmp" && bash ./init.sh SampleOwner OrchardTools)
grep -F "SampleOwner's Orchard Tools Datapack" "$tmp/pack.mcmeta"
for entry in load tick; do
  grep -F "sampleowner_orchard_tools:$entry" "$tmp/data/minecraft/tags/function/$entry.json"
  test -s "$tmp/data/sampleowner_orchard_tools/function/$entry.mcfunction"
done
grep -F '/trigger so_ot.config' "$tmp/data/sampleowner_orchard_tools/function/load.mcfunction"
test ! -e "$tmp/data/brainage_template"
test ! -e "$tmp/.github"
test ! -e "$tmp/.omp/skills/verify-datapack-template"
test ! -e "$tmp/init.sh"
test -x init.sh
test -f .github/workflows/init.yml
echo 'Generated pack is independent of the template' 
) 2>&1 | tee "$out/run.log"
test -s "$out/run.log"
```

## Drive

Read `skill://verify-datapack-template/features/README.md`. Launch drives these paths together. Check each entry before reporting it.

## Evidence

Require exit zero and `Generated pack is independent of the template` after the renamed description, both tags and the trigger. Keep `run.log` and the outputs in the printed directory. A missing marker blocks that feature.

## Cleanup

The exit trap removes only the generated copy. Keep the log outside the checkout. Confirm `test -s "$out/run.log"` afterwards.
