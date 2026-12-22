#!/usr/bin/env bash
# Prints what a push to master ships, as the outputs of the job plan of release.yml.
#
#   channel  `prod` for the merge of the release pull request, else `nightly`
#   publish  whether the push gets a GitHub release: a nightly gets one when it adds a changeset
#   pending  whether a changeset waits for the next release
set -euo pipefail

version=$(jq -r .version apps/site/package.json)
# The first commit of a repo has no parent, so it is a nightly.
previous=$(git show HEAD^:apps/site/package.json 2> /dev/null | jq -r .version) || previous=$version

channel=nightly
publish=false
if [[ $version != "$previous" ]]; then
  merged=$(gh api "repos/$GITHUB_REPOSITORY/commits/$GITHUB_SHA/pulls" --paginate --jq \
    '.[] | select(.merged_at and .base.ref == "master" and .head.ref == "changeset-release/master" and .head.repo.full_name == .base.repo.full_name and .user.login == "depot-code-access[bot]") | .merge_commit_sha')
  if [[ $merged == "$GITHUB_SHA" ]]; then
    channel=prod
    publish=true
  fi
fi
if [[ $channel == nightly && -n $(git show --format= --name-only --diff-filter=A HEAD -- '.changeset/*.md') ]]; then
  publish=true
fi

pending=false
if [[ -n $(git ls-files '.changeset/*.md') ]]; then
  pending=true
fi

echo "channel=$channel"
echo "publish=$publish"
echo "pending=$pending"
