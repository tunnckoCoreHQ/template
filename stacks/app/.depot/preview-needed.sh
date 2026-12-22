#!/usr/bin/env bash
# Reads changed paths, one per line, and prints whether a pull request gets a preview, so that ci.yml
# verifies it: true when the paths filter of preview.yml matches any path. As in that filter, the last
# pattern that matches a path decides, and `!` excludes.
set -euo pipefail

workflow="$(dirname "${BASH_SOURCE[0]}")/workflows/preview.yml"
mapfile -t patterns < <(sed -nE '/^    paths:$/,/^[^ ]/ s/^      - "?([^"]*)"?$/\1/p' "$workflow")
if [[ ${#patterns[@]} == 0 ]]; then
  echo "No paths in $workflow" >&2
  exit 1
fi

while IFS= read -r path || [[ -n $path ]]; do
  match=false
  for pattern in "${patterns[@]}"; do
    # shellcheck disable=SC2053
    if [[ $path == ${pattern#!} ]]; then
      if [[ $pattern == !* ]]; then match=false; else match=true; fi
    fi
  done
  if [[ $match == true ]]; then
    echo true
    exit 0
  fi
done
echo false
