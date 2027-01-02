#!/bin/sh
# Runs inside the Debian build container (started by build.sh).
# 1. Builds the assistant. 2. Builds the ISO with live-build.
set -e

# Slow connections: give crate downloads more time and retries.
export CARGO_NET_RETRY=10 CARGO_HTTP_TIMEOUT=120 CARGO_HTTP_LOW_SPEED_LIMIT=1

echo "== Building the assistant"
# rustup installs the Rust version named in the assistant's rust-toolchain.toml.
cd /assistant
CARGO_TARGET_DIR=/target cargo build --release --locked

echo "== Building the screen UI"
cd /ui
CARGO_TARGET_DIR=/target cargo build --release --locked

echo "== Downloading the speech programs and models"
/build/scripts/download.sh
/build/scripts/build-voice.sh
/build/scripts/build-llama.sh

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
install -D -m 755 /target/release/manwise-ui \
    config/includes.chroot/usr/local/bin/manwise-ui
cp -a /voice/. config/includes.chroot/

echo "== Building the image (this takes a while)"
lb build

echo "== Checking the image"
chroot chroot /usr/local/bin/manwise-assistant --help
# The screen UI must find all its libraries in the image.
chroot chroot ldd /usr/local/bin/manwise-ui > /tmp/ui-libs.txt
if grep "not found" /tmp/ui-libs.txt; then
    echo "manwise-ui is missing libraries in the image" >&2
    exit 1
fi
# The speech programs must find all their libraries inside the image.
# /proc is needed: whisper finds its libraries next to itself ($ORIGIN),
# which the loader works out through /proc/self/exe.
mount -t proc proc chroot/proc
# Piper speaks, whisper must hear it (this also loads whisper's CPU backend).
echo "Hello, this is manwise." | chroot chroot /opt/piper/piper \
    -m /usr/share/manwise/voices/en_US-lessac-medium.onnx -f /tmp/test.wav
chroot chroot /opt/whisper/whisper-cli -m /usr/share/manwise/models/ggml-base.en.bin \
    -f /tmp/test.wav -nt -np 2>/dev/null | tee /tmp/chroot-test.txt
grep -qiE "m[ae]n[ -]?wise" /tmp/chroot-test.txt
chroot chroot /opt/llama/llama-server --version
umount chroot/proc
rm -f chroot/tmp/test.wav

cp live-image-amd64.hybrid.iso /build/out/manwiseos-amd64.iso
ls -lh /build/out/manwiseos-amd64.iso
