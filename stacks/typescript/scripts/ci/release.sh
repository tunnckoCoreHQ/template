set -euo pipefail

version=$(node -p "require('./apps/site/package.json').version")
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
tag="v$version"
repo="repos/$GITHUB_REPOSITORY"

case "$1" in
  plan)
    git rev-parse --verify HEAD^ >/dev/null 2>&1 || exit 0
    previous=$(git show HEAD^:apps/site/package.json | jq -r .version)
    if [[ $previous == "$version" ]]; then exit 0; fi
    prs=$(gh api "$repo/commits/$GITHUB_SHA/pulls" --paginate --jq \
      '.[] | select(.merged_at and .base.ref == "master" and .head.ref == "changeset-release/master" and .head.repo.full_name == .base.repo.full_name) | .merge_commit_sha')
    if [[ $prs != "$GITHUB_SHA" ]]; then exit 0; fi
    if ! git show-ref --verify --quiet "refs/tags/$tag"; then
      gh api "$repo/git/refs" -f ref="refs/tags/$tag" -f sha="$GITHUB_SHA" --silent
    fi
    test "$(gh api "$repo/git/ref/tags/$tag" --jq .object.sha)" = "$GITHUB_SHA"
    echo "tag=$tag" >> "$GITHUB_OUTPUT"
    ;;
  publish)
    test "$(git rev-parse HEAD)" = "$GITHUB_SHA"
    test "$(gh api "$repo/git/ref/tags/$tag" --jq .object.sha)" = "$GITHUB_SHA"
    if gh release view "$tag" >/dev/null 2>&1; then exit 0; fi
    notes=$(awk -v version="$version" '
      /^## / { if (printing) exit; printing = ($2 == version); next }
      printing { print }
    ' apps/site/CHANGELOG.md)
    test -n "$notes"
    gh release create "$tag" --verify-tag --title "$tag" --notes "$notes"
    ;;
  *) exit 1 ;;
esac
