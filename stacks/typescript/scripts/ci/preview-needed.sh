#!/usr/bin/env bash
# Reads changed paths, one per line, and prints whether a pull request gets a preview and its live
# verification: true when any path can change what the site shows, or the verification. The Worker does
# not serve the folder `docs`. When it does, take `docs/*` out of the list and put it before `*.md`.
set -euo pipefail

while IFS= read -r path || [[ -n $path ]]; do
  case "$path" in
    */test/*) ;;
    apps/*/src/*)
      echo true
      exit 0
      ;;
    *.md | docs/* | .depot/* | .changeset/* | scripts/ci/* | infra/* | LICENSE* | .gitignore | oxfmt.config.ts | oxlint.config.ts) ;;
    *)
      echo true
      exit 0
      ;;
  esac
done
echo false
