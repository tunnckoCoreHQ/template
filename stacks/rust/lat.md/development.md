# Development

The root `AGENTS.md` gives the checks and the rules of the repo. This page says how the documents are written, and how a change lands and reaches a release.

## Conventions

The pages of `lat.md/` follow the lat.md format, and `pnpm lat` runs `lat-core check` on them. It fails on a link whose target is gone and on a section with no short first paragraph.

- A page explains a reason, a boundary, or a limit that the code cannot show.
- Each section starts with a paragraph of at most 250 characters.
- A link to a page, a file, or a Rust symbol is a wiki link, such as `[[overview#The crates]]`.
- A comment `// @lat: [[section]]` in the code links to the section that explains that code.
- A page of `docs/` starts with frontmatter that has a `title` and a `description`. It names only what a user types or sees.

## Merging

The branch `master` has a merge queue, and the repo has auto-merge. A pull request enters the queue when it is approved and its required checks pass.

The queue runs `CI / check` and `CI / test` again on top of `master` through the trigger `merge_group` of [[.depot/workflows/ci.yml]], then lands the pull request. So it needs no rebase before it enters, and no check runs again on `master`: the queue tested the same commit.

The commit on `master` is the commit of the queue, so it lists the jobs of the queue next to the jobs of [[.depot/workflows/release.yml]].

The label "do not merge" holds a pull request, because the required job of [[.depot/workflows/hold.yml]] fails while it is there. A label on a pull request that is already in the queue comes too late.

### The release pull request runs no checks

The job `scope` of [[.depot/workflows/ci.yml]] finds the release pull request, on the pull request and in the queue. The other jobs then skip, and GitHub counts a skipped required job as passed.

It is the one that the bot `depot-code-access[bot]` opened from the branch `release/master` of this repo. The job asks GitHub for the author, because the event of the queue has only the number of the pull request. A pull request of anybody else with the same title or branch name runs every job. The jobs also run when `scope` fails.

A new required job copies the `needs` and the `if` of `check`. It is not a matrix, because a skipped matrix does not report the names of its parts, and then the release pull request waits forever.

### The cache of the checks

A pull request and the queue read only the caches of their own branch and of `master`, and `master` runs no check.

So the speed does not come from a cache of `master`. sccache keeps every compiled crate in Depot Cache for all branches, and the cargo tools are downloaded as binaries.

## Release

[Sampo](https://github.com/bruits/sampo) versions the crates from changesets, and [[.depot/workflows/release.yml]] publishes them to crates.io and to GitHub on a push to `master`.

Every crate takes one version from [[Cargo.toml]], and [[.sampo/config.toml]] holds them in one fixed group. A release tags each crate: `v<version>` for `__NAME__-cli`, and `<crate>-v<version>` for the others.

### Access to crates.io

The Depot CI secret `CARGO_REGISTRY_TOKEN` is the only access to crates.io. Each repo has its own, so a new repo publishes nothing until the user adds it.

The user makes the token at https://crates.io/settings/tokens with the scopes `publish-new` and `publish-update`, for the crates `__NAME__-*`. Then this command asks for the value. Only the branch `master` gets it, so no pull request reads it:

```sh
depot ci secrets set CARGO_REGISTRY_TOKEN __NAME__ --repo tunnckoCoreHQ/__NAME__ --branch master
```

Add the secret before the first changeset lands, because a nightly without it fails.

A crate names another crate of the workspace with a `version` and a `path`, because crates.io takes no dependency without a version.

A repo that releases only on GitHub does not need this secret. It sets `publish = false` in each crate. In [[.sampo/config.toml]] it sets `tag_unpublished = ["cargo/__NAME__-cli"]` and removes `ignore_unpublished`.

### The approval of the release pull request

The Depot CI secret `OLSTENLARCK_HQ_PAT` is a GitHub token of `olstenlarck`, the other account of the org. The release job approves the release pull request with it, because the branch rules want an approval.

Without the secret, the job skips the approval with a warning. This command asks for the value. Only the branch `master` gets it:

```sh
depot ci secrets set OLSTENLARCK_HQ_PAT __NAME__ --repo tunnckoCoreHQ/__NAME__ --branch master
```

### Add a changeset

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

### What a push to master does

The workflow [[.depot/workflows/release.yml]] ships either a nightly or a release. Its jobs are `plan`, `build`, and `publish`, and each waits for the one before it. So a commit that does not build ships nothing.

The script [[.depot/plan.sh]] picks the channel. The push is `prod` when it sets the version of the workspace to one that has a changelog, which only the merge of the release pull request does. Else it is `nightly`. A trigger cannot tell the two apart, and a skipped job shows on the commit. So both channels run the same jobs, named `nightly publish` or `prod publish`, and the steps differ.

1. A push that adds a changeset publishes a nightly, such as `0.1.0-nightly.20261220.31`, and replaces the prerelease "Nightly" with it. Each crate of a nightly needs the exact version of the others.
2. While a changeset waits, the job `publish` then opens or updates the pull request "chore: release __NAME__" from the branch `release/master`. It removes the changesets, sets the new version, and writes the changelogs. The job approves its last commit as `olstenlarck`.
3. The merge of that pull request makes the release: the crates, the tags, and the GitHub release. The user starts it with "Merge when ready". No job does, because a version on crates.io stays there for good.

When a job of a release fails, retry it with `depot ci retry`. The next push does not finish the release, because it is a nightly.

A GitHub release has an archive for each architecture with the binary and the license, the `.crate` file of each crate that goes to crates.io, and `badge.json`, which feeds the badges of the README.
