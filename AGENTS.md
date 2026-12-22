# Agents

This repo is part of the tunnckoCoreHQ T3 Code project, the `~/github/tunnckoCoreHQ` folder. Agents launch from that folder, which loads the org skills from the `skills` repo and the root `AGENTS.md`. This repo has no skills folder of its own.

## Rules of this repo

- Everything a new repo starts with is in `stacks/`. The `fleet` skill only creates the repo and applies the settings.
- The files in `stacks/` belong to the new repo, its `AGENTS.md` too. The script `stack.sh` replaces three words in their names and text: `__NAME__` is the name of the repo, `__IDENT__` is that name as a Rust identifier, and `__DESCRIPTION__` is its description.
- A file that both stacks need the same goes into `stacks/all`.
- A better workflow or config in an org repo comes back here in the same task, without the parts that only that repo needs.

## Checks

Make each changed stack in a new folder, then run the commands that its `AGENTS.md` lists. All of them pass.

```sh
dir=$(mktemp -d)/zz-test && mkdir "$dir" && git -C "$dir" init -b master
bash stack.sh <stack> "$dir" "A test of the template."
```

A change to a workflow is proven only on Depot, in a throwaway repo that `fleet new` makes.
