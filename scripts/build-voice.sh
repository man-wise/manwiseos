#!/bin/sh
# Builds whisper.cpp and unpacks Piper and the models into /voice, laid out
# like the image (/voice/opt/..., /voice/usr/share/...). Runs in the build
# container after download.sh.
set -e

rm -rf /voice /tmp/whisper
mkdir -p /voice/opt /voice/usr/share/manwise/models /voice/usr/share/manwise/voices

echo "== Building whisper.cpp"
mkdir /tmp/whisper
tar -xzf /downloads/whisper.cpp-v1.9.6.tar.gz -C /tmp/whisper --strip-components=1
# GGML_NATIVE=OFF + CPU_ALL_VARIANTS: one build that picks the fastest code
# for the CPU it runs on (the image must work on any x86-64 PC).
# All files go into one folder; '$ORIGIN' lets the program find its libraries
# there, and ggml looks for its CPU backends next to the program.
cmake -S /tmp/whisper -B /tmp/whisper/build -DCMAKE_BUILD_TYPE=Release \
    -DGGML_NATIVE=OFF -DGGML_BACKEND_DL=ON -DGGML_CPU_ALL_VARIANTS=ON \
    -DWHISPER_BUILD_TESTS=OFF -DWHISPER_BUILD_SERVER=OFF \
    -DCMAKE_INSTALL_PREFIX=/tmp/whisper/install \
    -DCMAKE_INSTALL_RPATH='$ORIGIN'
cmake --build /tmp/whisper/build -j "$(nproc)"
cmake --install /tmp/whisper/build
mkdir -p /voice/opt/whisper
cp /tmp/whisper/install/bin/whisper-cli /voice/opt/whisper/
cp -a /tmp/whisper/install/lib/*.so* /voice/opt/whisper/
cp /tmp/whisper/install/bin/libggml-cpu-*.so /voice/opt/whisper/
find /voice/opt/whisper -type f -exec strip --strip-unneeded {} +

echo "== Unpacking Piper"
tar -xzf /downloads/piper-2023.11.14-2.tar.gz -C /voice/opt
# Keep only the English speech rules (the other languages are 18 MB).
find /voice/opt/piper/espeak-ng-data -maxdepth 1 -name '*_dict' ! -name 'en_dict' -delete
# Not used by the piper program: the Arabic model and two helper tools.
rm -rf /voice/opt/piper/pkgconfig /voice/opt/piper/libtashkeel_model.ort \
    /voice/opt/piper/piper_phonemize /voice/opt/piper/espeak-ng

echo "== Adding the models"
cp /downloads/ggml-base.en.bin /voice/usr/share/manwise/models/
cp /downloads/en_US-lessac-medium.onnx /downloads/en_US-lessac-medium.onnx.json \
    /voice/usr/share/manwise/voices/

echo "== Testing speech out and in"
echo "Hello, this is manwise." | /voice/opt/piper/piper \
    -m /voice/usr/share/manwise/voices/en_US-lessac-medium.onnx -f /tmp/test.wav
/voice/opt/whisper/whisper-cli \
    -m /voice/usr/share/manwise/models/ggml-base.en.bin -f /tmp/test.wav -nt -np 2>/dev/null \
    | tee /tmp/test.txt
grep -qiE "m[ae]n[ -]?wise" /tmp/test.txt
du -sh /voice/opt/* /voice/usr/share/manwise/*
