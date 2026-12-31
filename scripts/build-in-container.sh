#!/bin/sh
# Runs inside the Debian build container (started by build.sh).
# 1. Builds the assistant. 2. Builds the ISO with live-build.
set -e

echo "== Installing build tools"
apt-get update -q
apt-get install -y -q --no-install-recommends \
    live-build ca-certificates build-essential pkg-config rustup cmake curl

echo "== Building the assistant"
# rustup installs the Rust version named in the assistant's rust-toolchain.toml.
cd /assistant
CARGO_TARGET_DIR=/target cargo build --release --locked

echo "== Downloading the speech programs and models"
/build/scripts/download.sh
/build/scripts/build-voice.sh

echo "== Preparing the image config"
# /work only holds live-build's download cache (a volume, see build.sh).
mkdir -p /work
cd /work
/build/scripts/lb-config.sh
cp -r /build/config/. config/
# The README files explain the folders; they must not end up in the image.
find config -name README.md -delete
install -D -m 755 /target/release/manwise-assistant \
    config/includes.chroot/usr/local/bin/manwise-assistant
cp -a /voice/. config/includes.chroot/

echo "== Building the image (this takes a while)"
lb build

echo "== Checking the image"
chroot chroot /usr/local/bin/manwise-assistant --help
# The speech programs must find all their libraries inside the image.
# /proc is needed: whisper finds its libraries next to itself ($ORIGIN),
# which the loader works out through /proc/self/exe.
mount -t proc proc chroot/proc
chroot chroot /opt/whisper/whisper-cli --help > /dev/null
echo "test" | chroot chroot /opt/piper/piper \
    -m /usr/share/manwise/voices/en_US-lessac-medium.onnx -f /tmp/test.wav
umount chroot/proc
rm -f chroot/tmp/test.wav

cp live-image-amd64.hybrid.iso /build/out/manwiseos-amd64.iso
ls -lh /build/out/manwiseos-amd64.iso
