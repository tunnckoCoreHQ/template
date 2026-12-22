# Development

The root `AGENTS.md` gives the checks and the rules of the repo. This page says how the documents are written, and how a change lands, deploys, and reaches a release.

## Conventions

The pages of `lat.md/` follow the lat.md format, and `pnpm check` runs `lat-core check` on them. It fails on a link whose target is gone and on a section with no short first paragraph.

- A page explains a reason, a boundary, or a limit that the code cannot show.
- Each section starts with a paragraph of at most 250 characters.
- A link to a page, a file, or a symbol is a wiki link, such as `[[overview#The parts]]`.
- A comment `// @lat: [[section]]` in the code links to the section that explains that code.
- A page of `docs/` starts with frontmatter that has a `title` and a `description`. It names only what a user types or sees.

## Merging

The branch `master` has a merge queue, and the repo has auto-merge. A pull request enters the queue when it is approved and its required checks pass.

The required checks are `CI / check`, `CI / test`, `CI / preview`, and `CI / verify` of [[.depot/workflows/ci.yml]]. The queue runs the first two again on top of `master`, then lands the pull request. So it needs no rebase before it enters, and no check runs again on `master`: the queue tested the same commit.

The commit on `master` is the commit of the queue, so it lists the jobs of the queue next to the jobs of [[.depot/workflows/release.yml]].

The label "do not merge" holds a pull request, because the required job of [[.depot/workflows/hold.yml]] fails while it is there. A label on a pull request that is already in the queue comes too late.

### The release pull request runs no checks

The job `scope` of [[.depot/workflows/ci.yml]] finds the release pull request, on the pull request and in the queue. The other jobs then skip, and GitHub counts a skipped required job as passed.

It is the one that the bot `depot-code-access[bot]` opened from the branch `changeset-release/master` of this repo. The job asks GitHub for the author, because the event of the queue has only the number of the pull request. A pull request of anybody else with the same title or branch name runs every job. The jobs also run when `scope` fails.

A new required job copies the `needs` and the `if` of `check`. It is not a matrix, because a skipped matrix does not report the names of its parts, and then the release pull request waits forever.

### The cache of the checks

Turbo keeps the results of `check`, `test`, and `build` in Depot Cache. Depot CI connects the two by itself, and all branches share that cache.

## Stages

Alchemy deploys each stage from [[alchemy.run.ts]], and [[scripts/ci/stage.sh]] gives the domain of a stage.

- **A pull request** gets the stage `pr-<number>` only when it changes what the site shows, or its verification. The script [[scripts/ci/preview-needed.sh]] decides, and for the others `preview` and `verify` are skipped and count as passed. The job `verify` proves that it runs the commit, and [[.depot/workflows/preview-cleanup.yml]] destroys it when the pull request closes.
- **A normal merge to `master`** deploys `nightly`, then verifies it.
- **The merge of the release pull request** deploys `prod` and nothing else. No verification runs there.

### Secrets

The deploys start when this repo has its four Depot CI secrets. Until then [[scripts/ci/deploy.sh]] skips them with a warning, and every check stays green.

| Secret | What it is |
| --- | --- |
| `CLOUDFLARE_API_TOKEN` | A token that edits Workers, their domains, and the certificates of the zone `wgw.lol` |
| `CLOUDFLARE_ACCOUNT_ID` | The account of that zone |
| `ALCHEMY_STATE_TOKEN` | The token of the Worker that holds the state of Alchemy, one for the account |
| `ALCHEMY_PASSWORD` | The password that encrypts the secrets in that state |

This command asks for the value of one. Set `CLOUDFLARE_API_TOKEN` last, because it turns the deploys on.

```sh
depot ci secrets set <secret> __NAME__ --repo tunnckoCoreHQ/__NAME__
```

A secret of the Worker itself goes into `bindings` in [[alchemy.run.ts]] with `alchemy.secret.env`, and into the `env` of each deploy step.

### The approval of the release pull request

The Depot CI secret `OLSTENLARCK_HQ_PAT` is a GitHub token of `olstenlarck`, the other account of the org. The release job approves the release pull request with it, because the branch rules want an approval.

Without the secret, the job skips the approval with a warning. This command asks for the value. Only the branch `master` gets it:

```sh
depot ci secrets set OLSTENLARCK_HQ_PAT __NAME__ --repo tunnckoCoreHQ/__NAME__ --branch master
```

## Release

[Changesets](https://github.com/changesets/changesets) versions `apps/site`, and [[.depot/workflows/release.yml]] makes the release on a push to `master`.

A pull request that changes what a user gets adds one Markdown file in `.changeset/`. A pull request that changes only the docs, the tests, or CI adds none.

```md
---
"__NAME__": minor
---

The path `/version` tells the commit that the site runs.
```

### What a push to master does

The workflow [[.depot/workflows/release.yml]] ships either `nightly` or `prod`. Its jobs are `plan`, `deploy`, and `publish`, and each waits for the one before it. So a commit that does not build or does not work publishes nothing.

The script [[scripts/ci/plan.sh]] picks the channel: `prod` for the merge of the release pull request, else `nightly`. A trigger cannot tell the two apart, and a skipped job shows on the commit. So both channels run the same jobs, named `nightly deploy` or `prod deploy`, and the steps differ.

1. A push that adds a changeset gets the tag `v<version>-nightly.<date>.<commit count>` and replaces the prerelease "Nightly" with the changes since the last release.
2. While a changeset waits, the job `publish` then opens or updates the pull request "chore: release __NAME__" from the branch `changeset-release/master`, and approves it as `olstenlarck`.
3. The merge of that pull request tags `v<version>`, deploys `prod`, and creates the GitHub release. The user starts it with "Merge when ready". No job does.

When a job of a release fails, retry it with `depot ci retry`. The next push does not finish the release, because it is a nightly.
