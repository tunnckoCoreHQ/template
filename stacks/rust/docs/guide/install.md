---
title: Install
description: How to install the CLI, the library, and the nightly
---

# Install

The binary is `__NAME__`. It needs a stable Rust toolchain:

```sh
cargo install --locked __NAME__-cli
```

A program that links the library uses `__NAME__-core`:

```sh
cargo add __NAME__-core
```

## Without Rust

Each [release](https://github.com/tunnckoCoreHQ/__NAME__/releases) has the binary for Linux on `x86_64` and `aarch64`:

```sh
curl -fsSL "https://github.com/tunnckoCoreHQ/__NAME__/releases/latest/download/__NAME__-$(uname -m)-unknown-linux-gnu.tar.gz" \
  | tar -xz -C ~/.local/bin __NAME__
```

## Nightly

The [nightly](https://github.com/tunnckoCoreHQ/__NAME__/releases/tag/nightly) is the build of the last change on `master`. Cargo takes a nightly only by its exact version, and the notes of the release give the command.
