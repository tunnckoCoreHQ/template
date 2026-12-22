# Development

The root `AGENTS.md` gives the checks and the rules of the repo. This page says how the documents are written, and how a change lands on `master`.

## Conventions

The pages of `lat.md/` follow the lat.md format, and `pnpm lat` in `site` runs `lat-core check` on them. It fails on a link whose target is gone and on a section with no short first paragraph.

- A page explains a reason, a boundary, or a limit that the code cannot show.
- Each section starts with a paragraph of at most 250 characters.
- A link to a page, a file, or a symbol is a wiki link, such as `[[overview#The parts]]`.
- A comment `// @lat: [[section]]` in the code links to the section that explains that code.
- A page of `docs/` starts with frontmatter that has a `title` and a `description`. It names only what a user types or sees.

## Workflows

Four workflows run on Depot CI. Each lists only its own jobs, and a check is named `<workflow> / <job>`.

| Workflow | On | Does |
| --- | --- | --- |
| [[.depot/workflows/ci.yml]] | A pull request and the queue | The checks |
| [[.depot/workflows/preview.yml]] | A pull request | Deploys the preview, updates it on each push, and deletes it on close |
| [[.depot/workflows/release.yml]] | A push to `master` | Ships the nightly or prod |
| [[.depot/workflows/hold.yml]] | A pull request and the queue | Holds a pull request with the label "do not merge" |

A new name of a workflow or a job changes the name of its check, and the branch rules require some of them by name. The required checks are:

- `ci / check`
- `ci / test`
- `hold / label`
__SLOT_required-checks__

The preview is never required.

## Merging

The branch `master` has a merge queue, and the repo has auto-merge. A pull request enters the queue when it is approved and its required checks pass.

The queue runs `ci / check` and `ci / test` again on top of `master`, then lands the pull request. So it needs no rebase before it enters, and no check runs again on `master`: the queue tested the same commit.

The commit on `master` is the commit of the queue, so it lists the jobs of the queue next to the jobs of the release.

The required job of the workflow `hold` fails while the label "do not merge" is on. A label on a pull request that is already in the queue comes too late.

### The release PR runs no checks

The job `scope` of [[.depot/workflows/ci.yml]] finds the release PR, on the pull request and in the queue. The other jobs then skip, and GitHub counts a skipped required job as passed.

It is the one that the bot `depot-code-access[bot]` opened from the branch `__RELEASE_BRANCH__` of this repo. The job asks GitHub for the author, because the event of the queue has only the number of the pull request. A pull request of anybody else with the same title or branch name runs every job. The jobs also run when `scope` fails.

A new job of the checks copies the `needs` and the `if` of `check`, and its name joins the list `CHECKS` of [[.depot/workflows/preview.yml]]. A required job is not a matrix, because a skipped matrix does not report the names of its parts, and then the release PR waits forever.

### The approval of the release PR

The Depot CI secret `OLSTENLARCK_HQ_PAT` is a GitHub token of `olstenlarck`, the other account of the org. The release job approves the release PR with it, because the branch rules want an approval.

Without the secret, the job skips the approval with a warning. This command asks for the value. Only the branch `master` gets it:

```sh
depot ci secrets set OLSTENLARCK_HQ_PAT __NAME__ --repo tunnckoCoreHQ/__NAME__ --branch master
```

### The cache of the checks

A pull request and the queue read only the caches of their own branch and of `master`, and `master` runs no check.

__SLOT_lat-cache__
