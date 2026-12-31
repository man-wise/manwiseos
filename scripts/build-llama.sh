#!/bin/sh
# Builds the llama.cpp server (runs the local language model) into
# /voice/opt/llama. Runs in the build container after download.sh.
set -e

rm -rf /tmp/llama /voice/opt/llama
mkdir /tmp/llama
tar -xzf /downloads/llama.cpp-b13852.tar.gz -C /tmp/llama --strip-components=1

echo "== Building llama.cpp"
# Same approach as whisper.cpp (see build-voice.sh): one build for any x86-64
# CPU, everything in one folder, found through '$ORIGIN'.
# Only the server is built, so its files are copied from the build folder
# ("cmake --install" would look for all the other llama.cpp tools).
# BUILD_WITH_INSTALL_RPATH gives the built files '$ORIGIN' right away.
cmake -S /tmp/llama -B /tmp/llama/build -DCMAKE_BUILD_TYPE=Release \
    -DGGML_NATIVE=OFF -DGGML_BACKEND_DL=ON -DGGML_CPU_ALL_VARIANTS=ON \
    -DLLAMA_CURL=OFF -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=OFF \
    -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON -DCMAKE_INSTALL_RPATH='$ORIGIN'
cmake --build /tmp/llama/build --target llama-server -j "$(nproc)"

mkdir -p /voice/opt/llama
cp /tmp/llama/build/bin/llama-server /voice/opt/llama/
# The server's libraries (with their version links) and the CPU backends.
find /tmp/llama/build/bin -maxdepth 1 -name '*.so*' -exec cp -a {} /voice/opt/llama/ \;
find /voice/opt/llama -type f -exec strip --strip-unneeded {} +
/voice/opt/llama/llama-server --version
du -sh /voice/opt/llama
