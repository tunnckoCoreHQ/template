# Release

[Sampo](https://github.com/bruits/sampo) versions the crates from changesets, and [[.depot/workflows/release.yml]] publishes them to crates.io and to GitHub on a push to `master`.

Every crate takes one version from [[Cargo.toml]], and [[.sampo/config.toml]] holds them in one fixed group. A release tags each crate: `v<version>` for `__NAME__-cli`, and `<crate>-v<version>` for the others.

## Access to crates.io

The Depot CI secret `CARGO_REGISTRY_TOKEN` is the only access to crates.io. Each repo has its own, so a new repo publishes nothing until the user adds it.

The user makes the token at https://crates.io/settings/tokens with the scopes `publish-new` and `publish-update`, for the crates `__NAME__-*`. Then this command asks for the value. Only the branch `master` gets it, so no pull request reads it:

```sh
depot ci secrets set CARGO_REGISTRY_TOKEN __NAME__ --repo tunnckoCoreHQ/__NAME__ --branch master
```

Add the secret before the first changeset lands, because a nightly without it fails.

A crate names another crate of the workspace with a `version` and a `path`, because crates.io takes no dependency without a version.

A repo that releases only on GitHub does not need this secret. It sets `publish = false` in each crate. In [[.sampo/config.toml]] it sets `tag_unpublished = ["cargo/__NAME__-cli"]` and removes `ignore_unpublished`.

## Add a changeset

A pull request that changes what a user gets adds one Markdown file in `.sampo/changesets/`. A pull request that changes only the docs, the tests, or CI adds none.

```md
---
cargo/__NAME__-core: minor
cargo/__NAME__-cli: minor
---

The command `__NAME__` prints its version.
```

- The changeset names every published crate with one level: `patch` for a fix, `minor` for a new feature, and `major` for a change that breaks a user.
- The text says what a user gets. It becomes a line of the changelog and of the release notes.
- The job `check` fails for a changeset that leaves a published crate out, and for one outside the fixed group.

## What a push to master does

The workflow [[.depot/workflows/release.yml]] ships either a nightly or a release. Its jobs are `plan`, `build`, `site`, and `publish`, and each waits for the one before it. So a commit that does not build ships nothing.

The script [[.depot/plan.sh]] picks the channel. The push is `prod` when it sets the version of the workspace to one that has a changelog, which only the merge of the release PR does. Else it is `nightly`. A trigger cannot tell the two apart, and a skipped job shows on the commit. So both channels run the same jobs, named `nightly publish` or `prod publish`, and the steps differ.

1. A push that adds a changeset publishes a nightly, such as `0.1.0-nightly.20261220.31`, and replaces the prerelease "Nightly" with it. Each crate of a nightly needs the exact version of the others.
2. While a changeset waits, the job `publish` then opens or updates the pull request "chore: release __NAME__" from the branch `release/master`. It removes the changesets, sets the new version, and writes the changelogs. The job approves its last commit as `olstenlarck`.
3. The merge of that pull request makes the release: the crates, the tags, and the GitHub release. The user starts it with "Merge when ready". No job does, because a version on crates.io stays there for good.

When a job of a release fails, retry it with `depot ci retry`. The next push does not finish the release, because it is a nightly.

A GitHub release has an archive for each architecture with the binary and the license, the `.crate` file of each crate that goes to crates.io, and `badge.json`, which feeds the badges of the README.
