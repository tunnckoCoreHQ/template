# Reads changed paths, one per line, and prints whether the live verification
# runs: true when any path is more than docs, CI files or Markdown files.
set -euo pipefail

while IFS= read -r path || [[ -n $path ]]; do
  case "$path" in
    *.md | *.mdx | docs/* | .depot/* | scripts/ci/* | .changeset/* | LICENSE*) ;;
    *)
      echo true
      exit 0
      ;;
  esac
done
echo false
