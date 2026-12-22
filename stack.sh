#!/usr/bin/env bash
# Copies a stack into a folder: stacks/all, then stacks/<stack>.
set -euo pipefail

stacks=$(cd "$(dirname "$0")" && pwd)/stacks

usage() {
  cat <<'EOF'
Usage: stack.sh <stack> <dir> <description>

Copies the stack into the folder. The folder's name becomes the name of the
packages, and the description goes into the manifests and the docs. Files that
are already there stay.

The stacks are the folders in stacks/, without `all`, which every stack gets.
EOF
}

fail() {
  echo "stack.sh: $1" >&2
  exit 2
}

case "${1:-}" in -h | --help) usage; exit ;; esac
[ $# -eq 3 ] || { usage >&2; exit 2; }
stack=$1 description=$3
if [ "$stack" = all ] || [ ! -d "$stacks/$stack" ]; then
  fail "no stack '$stack', only: $(ls "$stacks" | grep -vx all | xargs)"
fi
[ -d "$2" ] || fail "no folder '$2'"
dir=$(cd "$2" && pwd)
name=$(basename "$dir")
[[ $name =~ ^[a-z][a-z0-9-]*$ ]] || fail "'$name' is not a package name: use a-z, 0-9, and -"
# The description goes into JSON, TOML, YAML, and TypeScript as it is.
[[ $description =~ ^[A-Za-z0-9][A-Za-z0-9\ .,\;/\'()+-]*$ ]] ||
  fail "the description takes letters, digits, spaces, and . , ; / ' ( ) + -"

for source in "$stacks/all" "$stacks/$stack"; do
  while IFS= read -r file; do
    target=$dir/${file//__NAME__/$name}
    if [ -e "$target" ] || [ -L "$target" ]; then
      echo "kept $target"
      continue
    fi
    mkdir -p "$(dirname "$target")"
    if [ -L "$source/$file" ]; then
      cp -P "$source/$file" "$target"
    else
      sed "s|__NAME__|$name|g; s|__IDENT__|${name//-/_}|g; s|__DESCRIPTION__|$description|g" "$source/$file" > "$target"
    fi
  done < <(cd "$source" && find . \( -type f -o -type l \) | sed 's|^\./||' | sort)
done

cd "$dir"
case "$stack" in
  rust) cargo generate-lockfile && pnpm install --lockfile-only ;;
  # The format depends on the length of the name, and the check fixes it.
  typescript) pnpm install && pnpm check ;;
esac
