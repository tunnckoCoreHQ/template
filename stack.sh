#!/usr/bin/env bash
# Makes the files of a repo in a folder: the base, one stack, and the app when asked.
set -euo pipefail

root=$(cd "$(dirname "$0")" && pwd)

usage() {
  cat <<'EOF'
Usage: stack.sh <stack> <dir> <description> [--app]

Copies stacks/all, then stacks/<stack>, into the folder. With --app, it also
copies stacks/app: an app that people use, with its deploys and its live
verification. The folder's name becomes the name of the packages, and the
description goes into the manifests and the docs. Files that are already there
stay.

The stacks are the folders in stacks/, without `all` and `app`.
EOF
}

fail() {
  echo "stack.sh: $1" >&2
  exit 2
}

args=()
app=false
for arg in "$@"; do
  case "$arg" in
    -h | --help) usage; exit ;;
    --app) app=true ;;
    --*) fail "unknown option '$arg'" ;;
    *) args+=("$arg") ;;
  esac
done
[ ${#args[@]} -eq 3 ] || { usage >&2; exit 2; }
stack=${args[0]} description=${args[2]}
if [[ $stack == all || $stack == app || ! -d $root/stacks/$stack ]]; then
  fail "no stack '$stack', only: $(ls "$root/stacks" | grep -vxE 'all|app' | xargs)"
fi
[ -d "${args[1]}" ] || fail "no folder '${args[1]}'"
dir=$(cd "${args[1]}" && pwd)
name=$(basename "$dir")
[[ $name =~ ^[a-z][a-z0-9-]*$ ]] || fail "'$name' is not a package name: use a-z, 0-9, and -"
# The description goes into JSON, TOML, YAML, and TypeScript as it is.
[[ $description =~ ^[A-Za-z0-9][A-Za-z0-9\ .,\;/\'()+-]*$ ]] ||
  fail "the description takes letters, digits, spaces, and . , ; / ' ( ) + -"

layers=("$stack")
[ "$app" = false ] || layers+=(app)

# Prints a file. Each line `__SLOT_<slot>__` becomes the files parts/<layer>/<slot>
# of the stack and the app, or parts/all/<slot> when they have none.
fill() {
  local line layer part found
  while IFS= read -r line || [ -n "$line" ]; do
    if [[ $line =~ ^__SLOT_([a-z-]+)__$ ]]; then
      found=false
      for layer in "${layers[@]}"; do
        part=$root/parts/$layer/${BASH_REMATCH[1]}
        if [ -f "$part" ]; then cat "$part"; found=true; fi
      done
      part=$root/parts/all/${BASH_REMATCH[1]}
      if [ $found = false ] && [ -f "$part" ]; then cat "$part"; fi
    else
      printf '%s\n' "$line"
    fi
  done < "$1" |
    sed "s|__RELEASE_BRANCH__|$(cat "$root/parts/$stack/release-branch")|g; s|__NAME__|$name|g; s|__IDENT__|${name//-/_}|g; s|__DESCRIPTION__|$description|g"
}

for layer in all "${layers[@]}"; do
  source=$root/stacks/$layer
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
      fill "$source/$file" > "$target"
    fi
  done < <(cd "$source" && find . \( -type f -o -type l \) | sed 's|^\./||' | sort)
done

# The lockfiles, and the format of the lines that depend on the name.
cd "$dir"
(cd site && pnpm install --lockfile-only)
[ "$app" = false ] || (cd app && pnpm install && pnpm check)
case "$stack" in
  rust) cargo generate-lockfile && cargo fmt ;;
  typescript) pnpm install && pnpm check ;;
esac
