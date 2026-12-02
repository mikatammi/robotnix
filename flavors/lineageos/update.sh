#!/usr/bin/env bash

set -e

# LineageOS branches to (re)generate lockfiles for. Override to refresh only
# a subset, e.g. `VERSIONS="23.2" ./update.sh`.
read -r -a versions <<<"${VERSIONS:-24.0 23.2 23.0 22.2 21.0 20.0}"

repo-tool get-lineage-devices devices.json

for version in "${versions[@]}"; do
  mkdir -p lineage-"$version"
  repo-tool fetch \
    -r lineage-"$version" \
    -l devices.json \
    --muppets \
    https://github.com/LineageOS/android \
    lineage-"$version"/repo.lock \
    -m lineage-"$version"/missing_dep_devices.json
done
