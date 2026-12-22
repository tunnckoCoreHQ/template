# Release

[Changesets](https://github.com/changesets/changesets) versions the package, and [[.depot/workflows/release.yml]] publishes it to npm and to GitHub on a push to `master`.

## Access to npm

The Depot CI secret `NPM_TOKEN` is the only access to npm. A new repo publishes nothing until the user adds it.

The user makes a granular access token on npmjs.com that can read and write the scope `@tunnckocore`, and that needs no one-time password. Then this command asks for the value. Only the branch `master` gets it, so no pull request reads it:

```sh
depot ci secrets set NPM_TOKEN __NAME__ --repo tunnckoCoreHQ/__NAME__ --branch master
```

Add the secret before the first changeset lands, because a nightly without it fails.

## Add a changeset

A pull request that changes what a user gets adds one Markdown file in `.changeset/`. A pull request that changes only the docs, the tests, or CI adds none.

```md
---
"@tunnckocore/__NAME__": minor
---

The function `greet` greets someone by name.
```

- The level is `patch` for a fix, `minor` for a new feature, and `major` for a change that breaks a user.
- The text says what a user gets. It becomes a line of the changelog and of the release notes.
- The job `check` fails for a changeset that does not name the package.

## What a push to master does

The workflow [[.depot/workflows/release.yml]] ships either a nightly or a release. Its jobs are `plan`, `build`, `site`, and `publish`, and each waits for the one before it. So a commit that does not build ships nothing.

The script [[.depot/plan.sh]] picks the channel. The push is `prod` when it sets the version of the package to one that has a changelog, which only the merge of the release PR does. Else it is `nightly`. A trigger cannot tell the two apart, and a skipped job shows on the commit. So both channels run the same jobs, named `nightly publish` or `prod publish`, and the steps differ.

The script [[.depot/pack.sh]] packs the package with its version, and [[.depot/publish.sh]] publishes that file. So npm and the GitHub release have the same bytes.

1. A push that adds a changeset publishes a nightly, such as `0.1.0-nightly.20261220.31`, with the npm tag `nightly`. It replaces the prerelease "Nightly" on GitHub.
2. While a changeset waits, the job `publish` then opens or updates the pull request "chore: release __NAME__" from the branch `changeset-release/master`. It removes the changesets, sets the new version, and writes the changelog. The job approves its last commit as `olstenlarck`.
3. The merge of that pull request makes the release: the package with the npm tag `latest`, the tag `v<version>`, and the GitHub release. The user starts it with "Merge when ready". No job does, because a version on npm stays there for good.

When a job of a release fails, retry it with `depot ci retry`. The next push does not finish the release, because it is a nightly.
