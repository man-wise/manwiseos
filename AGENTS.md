# AI agent guidelines: manwiseos

Every AI agent working on this repo must read this file first.

## What this repo is

The build config for the manwiseOS image: a minimal Debian system, built with
`live-build`, that boots straight into the voice assistant. See `README.md`.

## Main rule: keep the image small

- Add a package only if the system cannot boot or the assistant cannot start without it.
- Anything else is installed later by the assistant, on demand. Do not add "nice to have" packages.
- Each package list file has a comment saying why its packages are needed.
- Note the image size before and after your change in the commit or PR description.

## Style

- Shell scripts: plain POSIX `sh` or `bash`, with `set -e`, short and commented.
- One job per hook script. Name it after what it does.
- No desktop, no display server.

## Safety

- Never put secrets, keys, or passwords into the image.
- The assistant runs as root with no systemd sandboxing, because it owns the machine (see README).
  Keep its secrets at permissions 0600 and its folders at 0700.

## Commits

- Small commits: one logical change each.
- Short message in the imperative, e.g. `Add audio packages to base list`.
- Test the image boots (QEMU is fine) before committing build changes.

## Language

English only for now.
