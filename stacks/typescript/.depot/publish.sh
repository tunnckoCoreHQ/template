#!/usr/bin/env bash
# Usage: bash .depot/publish.sh <prod|nightly> <folder>
# Publishes what pack.sh put in the folder: the package on npm, the tag
# `v<version>`, and the GitHub release. A second run goes on where the first one
# stopped. It reads NPM_TOKEN and GH_TOKEN.
set -euo pipefail

channel=$1 folder=$2
version=$(cat "$folder/version")
tarball=$(ls "$folder"/*.tgz)
repo="repos/$GITHUB_REPOSITORY"

# Puts a tag on this commit, or accepts the one that an earlier run put there.
tag_commit() {
  gh api "$repo/git/ref/tags/$1" --silent 2> /dev/null ||
    gh api "$repo/git/refs" -f ref="refs/tags/$1" -f sha="$GITHUB_SHA" --silent
  test "$(gh api "$repo/git/ref/tags/$1" --jq .object.sha)" = "$GITHUB_SHA"
}

case "$channel" in
  prod) npm_tag=latest color=cyan subject=stable ;;
  nightly) npm_tag=nightly color=orange subject=nightly ;;
  *) echo "::error::No channel \"$channel\"."; exit 1 ;;
esac

if [ -z "$(pnpm view "@tunnckocore/__NAME__@$version" version 2> /dev/null)" ]; then
  # pnpm reads the variable itself, so the token is in no file.
  echo '//registry.npmjs.org/:_authToken=${NPM_TOKEN}' > "$HOME/.npmrc"
  pnpm publish "$tarball" --tag "$npm_tag" --access public --no-git-checks
fi
tag_commit "v$version"

# The asset `badge.json` feeds the badges of the README through badgen.
printf '{"subject":"%s","status":"v%s","color":"%s"}\n' "$subject" "$version" "$color" > "$folder/badge.json"
if [ "$channel" = prod ]; then
  gh release view "v$version" > /dev/null 2>&1 ||
    gh release create "v$version" --verify-tag --latest --title "__NAME__ v$version" --notes-file "$folder/changes.md" \
      "$tarball" "$folder/badge.json"
  exit 0
fi

{
  printf 'Version `%s`, from the commit [`%s`](%s).\n\n' "$version" "${GITHUB_SHA::7}" "$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/commit/$GITHUB_SHA"
  printf '```sh\nnpm install @tunnckocore/__NAME__@%s\n```\n\n## Changes\n\n' "$version"
  cat "$folder/changes.md"
} > "$folder/notes.md"
if gh release view nightly > /dev/null 2>&1; then
  gh release delete nightly --yes
fi
gh api -X PATCH "$repo/git/refs/tags/nightly" -f sha="$GITHUB_SHA" -F force=true --silent 2> /dev/null || tag_commit nightly
gh release create nightly --prerelease --verify-tag --title "Nightly" --notes-file "$folder/notes.md" \
  "$tarball" "$folder/badge.json"
