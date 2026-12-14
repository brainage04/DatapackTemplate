# Pack identity

The generated pack uses the chosen owner and a readable display name.

## Sub-features

- `identity`: Pack identity.

## How to get to it (user POV)

Run `bash ./init.sh SampleOwner OrchardTools` only inside the copy created by Launch.

## Driving it with the Linux initializer

Preconditions: Complete Launch in `skill://verify-datapack-template`.

- **Check the result.** The description in `pack.mcmeta` reads `SampleOwner's Orchard Tools Datapack`.

## Gotchas

The initializer edits files in place. Never run it in the original template.
