# One-time setup

The generated project removes the initialization workflow and script.

## Sub-features

- `cleanup`: One-time setup.

## How to get to it (user POV)

Inspect the output directory after the Linux initializer finishes.

## Driving it with the Linux initializer

Preconditions: Complete Launch in `skill://verify-datapack-template`.

- **Check the result.** Launch checks that the generated copy lacks `.github` and `init.sh` while the source retains both.

## Gotchas

The GitHub template button runs a separate workflow. This local run does not create or push a repository.
