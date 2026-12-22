#!/usr/bin/env bash
# Prints what a push to master ships, as the outputs of the job plan of
# release.yml. The argument is the commit before the push.
#
#   channel  `prod` for the merge of the release PR, else `nightly`
#   publish  whether the push publishes a version
#   pending  whether a changeset waits for the next release
set -euo pipefail

base=$1
git cat-file -e "$base^{commit}" 2> /dev/null || base=HEAD~1
# The first commit of a repo has no parent, so it counts from an empty tree.
git cat-file -e "$base^{commit}" 2> /dev/null || base=$(git hash-object -t tree /dev/null)

version_at() {
  git show "$1:Cargo.toml" 2> /dev/null | awk -F '"' '/^version = "/ { version = version ? version : $2 } END { print version }'
}
version=$(version_at HEAD)

channel=nightly
publish=false
if [ "$version" != "$(version_at "$base")" ] &&
  awk -v version="$version" '$1 == "##" && $2 == version { found = 1 } END { exit !found }' crates/__NAME__-cli/CHANGELOG.md 2> /dev/null; then
  channel=prod
  publish=true
elif [ -n "$(git diff --name-only --diff-filter=A "$base" HEAD -- '.sampo/changesets/*.md')" ]; then
  publish=true
fi

pending=false
if [ -n "$(git ls-files '.sampo/changesets/*.md')" ]; then
  pending=true
fi

echo "channel=$channel"
echo "publish=$publish"
echo "pending=$pending"
