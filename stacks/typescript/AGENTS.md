# Agents

This repo is part of the tunnckoCoreHQ T3 Code project, the `~/github/tunnckoCoreHQ` folder. Agents launch from that folder, which loads the org skills from the `skills` repo and the root `AGENTS.md`. This repo has no skills folder of its own.

__DESCRIPTION__

## Read first

- The page `lat.md/lat.md` lists the pages of the knowledge base. Read it, then the page that covers your change.
- The glossary `GLOSSARY.md` owns the terms. Use them as written. It is a link to `docs/reference/glossary.md`.
- The folder `lat.md/adr/` holds the decisions. Read the ADR before you change what it decided.

## Checks

Run all of these before you report a change as done. CI runs the same commands. The command `pnpm check` also fixes the format, and CI fails when that changes a file.

```sh
pnpm check
pnpm test
pnpm build
```

## Rules of this repo

- The folder `docs` holds the documents for users and their agents. A change to what a user sees updates them in the same commit.
- The folder `lat.md` is the knowledge base of this repo, in the format of lat.md. A change to the behavior, the architecture, or a decision updates it in the same commit.
- A page in `lat.md` or `docs` carries no date and no change log. The Git history is the log.
- A pull request that adds behavior adds its proof to `packages/verify/src/run.ts`.
- A pull request that changes what a user gets adds a changeset in `.changeset/`. The section "Release" of `lat.md/development.md` gives the format.
- Never approve, merge, or push to the release pull request from `changeset-release/master`. Its merge deploys production. CI approves it, and only the user merges it.
