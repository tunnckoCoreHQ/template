# Agents

This repo is part of the tunnckoCoreHQ T3 Code project, the `~/github/tunnckoCoreHQ` folder. Agents launch from that folder, which loads the org skills from the `skills` repo and the root `AGENTS.md`. This repo has no skills folder of its own.

__DESCRIPTION__

## Read first

- The page `lat.md/lat.md` lists the pages of the knowledge base. Read it, then the page that covers your change.
- The glossary `GLOSSARY.md` owns the terms. Use them as written. It is a link to `docs/reference/glossary.md`.
- The folder `lat.md/adr/` holds the decisions. Read the ADR before you change what it decided.

## Checks

Run all of these before you report a change as done. CI runs the same commands.

```sh
cargo fmt --check
cargo clippy --all-targets -- -D warnings
cargo test
cargo publish --workspace --dry-run
pnpm install
pnpm lat
```

## Rules of this repo

- The folder `docs` holds the documents for users and their agents. A change to a command, a flag, an output line, or a public type updates them in the same commit.
- The folder `lat.md` is the knowledge base of this repo, in the format of lat.md. A change to the behavior, the architecture, or a decision updates it in the same commit.
- A page in `lat.md` or `docs` carries no date and no change log. The Git history is the log.
- A pull request that changes what a user gets adds a changeset in `.sampo/changesets/`. The section "Release" of `lat.md/development.md` gives the format.
- Never approve, merge, or push to the release pull request from `release/master`. Its merge publishes to crates.io. CI approves it, and only the user merges it.
