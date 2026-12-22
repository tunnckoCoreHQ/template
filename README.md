# template

Everything a new tunnckoCoreHQ repo starts with: its site, docs, code layout, CI, release, configs, license, and knowledge base.

The `fleet` skill of [tunnckoCoreHQ/skills](https://github.com/tunnckoCoreHQ/skills) makes a repo from it:

```sh
bash scripts/fleet.sh new <name> --stack <rust|typescript> --description "<one sentence>" [--app]
```

## What a repo gets

Every repo gets the same base, in [`stacks/all`](stacks/all): the site at `<name>.wgw.lol`, the docs, the knowledge base, and four workflows. A stack and the app add only what is different.

| Workflow | On | Does |
| --- | --- | --- |
| `ci` | A pull request and the queue | `check` and `test` |
| `preview` | A pull request that changes the site | Deploys `pr-<number>.<name>.wgw.lol` after the checks, updates it on each push, and deletes it on close |
| `release` | A merge to `master` | `build`, `site`, and `publish`, for nightly or prod |
| `hold` | A pull request and the queue | Holds a pull request with the label "do not merge" |

| Added by | What it adds |
| --- | --- |
| [`rust`](stacks/rust) | A library and a CLI, their checks, and their release on crates.io and GitHub |
| [`typescript`](stacks/typescript) | A package, its checks, and its release on npm and GitHub |
| [`--app`](stacks/app) | An app that people use, on Cloudflare Workers at `app.<name>.wgw.lol`: its deploys to the preview, nightly, and prod, and the required check `verify` |

The merge queue runs `check` and `test` on the commit that lands, so `master` runs no check again. The release pull request runs no checks, and CI approves it. The user merges it, and that ships prod. The folder `lat.md` of the new repo says how all of it works and which secrets turn it on.

## Use it without fleet

The script [`stack.sh`](stack.sh) makes the files in a folder and keeps the files that are there:

```sh
bash stack.sh rust ~/github/tunnckoCoreHQ/<name> "<one sentence>"
```
