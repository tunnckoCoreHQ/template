#!/usr/bin/env bash
# The file `/version.json` of a site or an app, which says what a deploy serves.
#
#   version.sh write <dir>           adds the file to the built static files, and
#                                    its header to their `_headers`. It reads
#                                    COMMIT, CHANNEL, VERSION, and PR. An empty
#                                    VERSION or PR becomes null.
#   version.sh check <url> <commit>  reads the file from the public address, and
#                                    fails when it does not name the commit. A
#                                    deploy takes a moment to show, so it tries
#                                    for a minute.
set -euo pipefail

case "${1:-}" in
  write)
    dir=$2
    jq -n \
      --arg commit "$COMMIT" \
      --arg source "https://github.com/$GITHUB_REPOSITORY/tree/$COMMIT" \
      --arg channel "$CHANNEL" \
      --arg version "${VERSION:-}" \
      --arg pr "${PR:-}" \
      --arg built_at "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
      '{
        commit: $commit,
        source: $source,
        channel: $channel,
        version: (if $version == "" then null else $version end),
        pr: (if $pr == "" then null else ($pr | tonumber) end),
        built_at: $built_at
      }' | tee "$dir/version.json"
    printf '/version.json\n  Cache-Control: no-store\n' >> "$dir/_headers"
    ;;
  check)
    url=${2%/}/version.json
    commit=$3
    for _ in {1..12}; do
      served=$(curl -fsS --max-time 10 "$url") || served=
      if [ "$(jq -r '.commit?' <<< "$served" 2> /dev/null)" = "$commit" ]; then
        echo "$served"
        exit
      fi
      sleep 5
    done
    echo "$served"
    echo "::error::$url does not name the deployed commit $commit."
    exit 1
    ;;
  *)
    echo "Usage: version.sh write <dir> | check <url> <commit>" >&2
    exit 2
    ;;
esac
