#!/usr/bin/env bash
# Usage: bash .depot/pack.sh <prod|nightly> <folder>
# Packs the npm package into the folder, with its version in `version` and its
# changes in `changes.md`. A nightly gets the version
# `<planned version>-nightly.<UTC date>.<commit count>`, which changes the
# checkout and needs its full history.
set -euo pipefail

channel=$1
mkdir -p "$2"
out=$(cd "$2" && pwd)
package=packages/__NAME__

if [ "$channel" = nightly ]; then
  pnpm exec changeset version
fi
version=$(jq -r .version "$package/package.json")
awk -v version="$version" '
  /^## / { if (printing) exit; printing = ($2 == version); next }
  printing && (seen || NF) { seen = 1; print }
' "$package/CHANGELOG.md" > "$out/changes.md"
test -s "$out/changes.md"

if [ "$channel" = nightly ]; then
  day=$(TZ=UTC0 git log -1 --format=%cd --date=format-local:%Y%m%d)
  version="$version-nightly.$day.$(git rev-list --count HEAD)"
  manifest=$(jq --arg version "$version" '.version = $version' "$package/package.json")
  printf '%s\n' "$manifest" > "$package/package.json"
fi
pnpm build
pnpm --dir "$package" pack --pack-destination "$out"
echo "$version" > "$out/version"
