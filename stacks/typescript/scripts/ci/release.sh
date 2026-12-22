set -euo pipefail

version=$(jq -r .version apps/site/package.json)
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
tag="v$version"
repo="repos/$GITHUB_REPOSITORY"

# Tags this commit, or accepts a tag that an earlier try put on it.
tag_commit() {
  if ! gh api "$repo/git/ref/tags/$1" --silent 2>/dev/null; then
    gh api "$repo/git/refs" -f ref="refs/tags/$1" -f sha="$GITHUB_SHA" --silent
  fi
  test "$(gh api "$repo/git/ref/tags/$1" --jq .object.sha)" = "$GITHUB_SHA"
}

# Prints the changelog of one version.
changelog() {
  awk -v version="$1" '
    /^## / { if (printing) exit; printing = ($2 == version); next }
    printing && (seen || NF) { seen = 1; print }
  ' apps/site/CHANGELOG.md
}

case "$1" in
  # Tags the version of the release pull request, before production deploys.
  tag) tag_commit "$tag" ;;

  # Creates the GitHub release of that version.
  prod)
    test "$(gh api "$repo/git/ref/tags/$tag" --jq .object.sha)" = "$GITHUB_SHA"
    if gh release view "$tag" >/dev/null 2>&1; then exit 0; fi
    notes=$(changelog "$version")
    test -n "$notes"
    gh release create "$tag" --verify-tag --title "$tag" --notes "$notes" --latest
    ;;

  # Tags the planned version with the date and the commit count, and replaces the prerelease on the tag
  # `nightly`. The checkout is clean again at the end, because the release pull request is made from it.
  nightly)
    pnpm exec changeset version
    planned=$(jq -r .version apps/site/package.json)
    changes=$(changelog "$planned")
    git reset -q --hard
    git clean -fdq
    test -n "$changes"

    day=$(TZ=UTC0 git log -1 --format=%cd --date=format-local:%Y%m%d)
    nightly="$planned-nightly.$day.$(git rev-list --count HEAD)"
    notes=$(printf 'Version `%s`, from the commit [`%s`](%s).%s\n\n## Changes\n\n%s\n' \
      "$nightly" "${GITHUB_SHA::7}" "$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/commit/$GITHUB_SHA" \
      "${SITE_ORIGIN:+ It runs on [${SITE_ORIGIN#https://}]($SITE_ORIGIN).}" "$changes")

    tag_commit "v$nightly"
    if gh release view nightly >/dev/null 2>&1; then gh release delete nightly --yes; fi
    gh api -X PATCH "$repo/git/refs/tags/nightly" -f sha="$GITHUB_SHA" -F force=true --silent 2>/dev/null || tag_commit nightly
    gh release create nightly --prerelease --verify-tag --title "Nightly" --notes "$notes"
    ;;
  *) exit 1 ;;
esac
