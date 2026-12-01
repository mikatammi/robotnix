#!/usr/bin/env bash

set -e

# LineageOS branches to (re)generate lockfiles for. Override to refresh only
# a subset, e.g. `VERSIONS="23.2" ./update.sh`.
read -r -a versions <<<"${VERSIONS:-23.2 23.0 22.2 21.0 20.0}"

repo-tool get-lineage-devices devices.json

# robotnix doesn't support lineage-24.0 (Android 17) yet, but hudson has moved
# most devices' default branch there. Cap the default branch at lineage-23.2:
# devices whose repo still has a lineage-23.2 branch get that as their default,
# 24.0-only devices are dropped. Drop this once lineage-24.0 is supported.
jq '
  with_entries(
    if .value.default_branch == "lineage-24.0" then
      if (.value.branches | has("lineage-23.2")) then
        .value.default_branch = "lineage-23.2"
      else
        empty
      end
    else
      .
    end
  )
' devices.json >devices.json.tmp
mv devices.json.tmp devices.json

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
