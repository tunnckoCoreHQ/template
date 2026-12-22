# Agents

This repo is part of the tunnckoCoreHQ T3 Code project, the `~/github/tunnckoCoreHQ` folder. Agents launch from that folder, which loads the org skills from the `skills` repo and the root `AGENTS.md`. This repo has no skills folder of its own.

## Rules of this repo

- Everything a new repo starts with is in `stacks/` and `parts/`. The `fleet` skill only creates the repo and applies the settings.
- The base of every repo is `stacks/all`. The folders `stacks/rust`, `stacks/typescript`, and `stacks/app` hold only the files that the base does not have.
- A line `__SLOT_<slot>__` in a file is where a stack and the app add their lines. They come from `parts/<stack>/<slot>`, then `parts/app/<slot>`. When neither exists, `parts/all/<slot>` is the default, and without it the line goes away. Give a file of the base a slot instead of a copy in each stack.
- The files in `stacks/` belong to the new repo, its `AGENTS.md` too. The script `stack.sh` replaces these words in their names and text: `__NAME__` is the name of the repo, `__IDENT__` is that name as a Rust identifier, `__DESCRIPTION__` is its description, and `__RELEASE_BRANCH__` is the branch of its release pull request.
- The shared workflows and the site come from `orckales`, and the app comes from `triad-auth`. A better workflow or config in an org repo comes back here in the same task, without the parts that only that repo needs.

## Checks

Make each combination in a new folder, then run the commands that its `AGENTS.md` lists. All of them pass, and `git status` stays clean. The four combinations are `rust` and `typescript`, each with and without `--app`.

```sh
dir=$(mktemp -d)/zz-test && mkdir "$dir" && git -C "$dir" init -b master
bash stack.sh <stack> "$dir" "A test of the template." [--app]
```

The shared workflows are proven on Depot in `orckales`, and the app part in `triad-auth`. A change that neither has is proven only in a throwaway repo that `fleet new` makes.
