#!/bin/sh
# Builds the manwiseOS ISO inside a Debian container, so nothing is installed
# on the host. Needs podman. The result is out/manwiseos-amd64.iso.
#
# Usage: ./build.sh
# The assistant and the screen UI are taken from ../manwiseos-assistant and
# ../manwiseos-ui (change them with ASSISTANT_DIR=... and UI_DIR=...).
set -e

cd "$(dirname "$0")"
ASSISTANT_DIR="$(realpath "${ASSISTANT_DIR:-../manwiseos-assistant}")"
UI_DIR="$(realpath "${UI_DIR:-../manwiseos-ui}")"

if [ ! -f "$ASSISTANT_DIR/Cargo.toml" ]; then
    echo "Assistant source not found in $ASSISTANT_DIR (set ASSISTANT_DIR)." >&2
    exit 1
fi
if [ ! -f "$UI_DIR/Cargo.toml" ]; then
    echo "UI source not found in $UI_DIR (set UI_DIR)." >&2
    exit 1
fi

mkdir -p out

# The build environment (see scripts/Containerfile). Podman reuses it, so
# this is quick after the first time. To refresh the tools (Debian updates),
# see "Build caches" in the README.
podman build -q -t manwiseos-builder -f scripts/Containerfile scripts

# --privileged: live-build needs root inside the container to build the
# image's file system (it mounts /proc and other folders while building).
# The named volumes keep the Rust toolchain, the build caches, the downloads
# and the compiled speech and AI programs between runs.
podman run --rm --privileged \
    -v "$PWD":/build \
    -v "$ASSISTANT_DIR":/assistant:ro \
    -v "$UI_DIR":/ui:ro \
    -v manwiseos-rust:/root/.rustup \
    -v manwiseos-cargo:/root/.cargo \
    -v manwiseos-target:/target \
    -v manwiseos-lbcache:/work/cache \
    -v manwiseos-downloads:/downloads \
    -v manwiseos-compiled:/compiled \
    manwiseos-builder \
    /build/scripts/build-in-container.sh

echo "Done: out/manwiseos-amd64.iso"
