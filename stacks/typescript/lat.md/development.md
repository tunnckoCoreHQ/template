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

The required checks are `CI / check`, `CI / test`, `CI / preview`, and `CI / verify` of [[.depot/workflows/ci.yml]]. The queue runs the first two again on top of `master`, then lands the pull request, so it needs no rebase before it enters.

The label "do not merge" holds a pull request, because the required job of [[.depot/workflows/hold.yml]] fails while it is there. A label on a pull request that is already in the queue comes too late.

## Stages

Alchemy deploys each stage from [[alchemy.run.ts]], and [[scripts/ci/stage.sh]] gives the domain of a stage.

- **A pull request** gets the stage `pr-<number>`. The job `verify` proves that it runs the commit, and [[.depot/workflows/preview-cleanup.yml]] destroys it when the pull request closes.
- **A push to `master`** deploys `nightly`, then verifies it.
- **The merge of the release pull request** deploys `prod` from the tag of the version.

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

## Release

[Changesets](https://github.com/changesets/changesets) versions `apps/site`, and [[.depot/workflows/release.yml]] makes the release on a push to `master`.

A pull request that changes what a user gets adds one Markdown file in `.changeset/`. A pull request that changes only the docs, the tests, or CI adds none.

```md
---
"__NAME__": minor
---

The path `/version` tells the commit that the site runs.
```

While a changeset waits, the job `version` opens or updates the pull request "chore: release __NAME__" from the branch `changeset-release/master`. Its merge tags `v<version>`, deploys `prod`, and creates the GitHub release.
