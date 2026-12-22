# template

Everything a new tunnckoCoreHQ repo starts with: its code layout, CI, release, configs, license, docs, and knowledge base.

The `fleet` skill of [tunnckoCoreHQ/skills](https://github.com/tunnckoCoreHQ/skills) makes a repo from it, with one stack and nothing of the other:

```sh
bash scripts/fleet.sh new <name> --stack <stack> --description "<one sentence>"
```

## Stacks

A repo gets `stacks/all`, then the folder of its stack.

| Stack | What it starts with | On a pull request | On `master` |
| --- | --- | --- | --- |
| [`rust`](stacks/rust) | A library and a CLI, published as crates | `check`, `test` | The same, then a nightly or a stable release on crates.io and GitHub |
| [`typescript`](stacks/typescript) | A Cloudflare Worker, and its live verification | `check`, `test`, `preview`, `verify` | `check`, `test`, a nightly deploy, then production and a GitHub release |

Both land through the merge queue, and the label "do not merge" holds a pull request. The page `lat.md/development.md` of each stack says how its release works and which secrets turn it on.

## Use a stack without fleet

The script [`stack.sh`](stack.sh) copies a stack into a folder and keeps the files that are there:

```sh
bash stack.sh rust ~/github/tunnckoCoreHQ/<name> "<one sentence>"
```
