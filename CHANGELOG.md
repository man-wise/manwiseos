# Changelog

All notable changes to this project are listed here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- Repository layout for the Debian live-build image.
- `build.sh`: builds the ISO in a Debian container with podman, including the assistant.
- Minimal package lists, a few common firmware packages, networking with systemd-networkd
  and systemd-resolved, and no docs or translations in the image.
- The assistant starts at boot as a system service in hands-free mode, with its
  config in /etc/manwise and private log and memory folders.
- whisper.cpp, Piper, an English speech model and voice in the image. All downloads are
  checked against SHA-256 checksums (`scripts/downloads.txt`).
- llama.cpp server in the image; the local model is downloaded once on first start and kept
  on a USB persistence partition.
- First start: screen 1 runs the setup wizard; the model chosen there is downloaded.
- The first screen shows a live log of the assistant instead of a login prompt
  (manwiseOS has no user login).
- Faster builds: a reusable builder image and cached compiled programs (about 8 minutes
  instead of 30-40 for a rebuild).
