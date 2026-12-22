# Overview

__DESCRIPTION__

## The crates

Two crates split the code by who uses it. Both have the version of the workspace.

| Crate | What it is |
| --- | --- |
| `__NAME__-core` | The library. It holds the behavior, and it knows nothing of the command line. |
| `__NAME__-cli` | The binary `__NAME__`. It reads arguments, calls the library, and prints. |
