#!/bin/sh
# Builds the llama.cpp server (runs the local language model) into
# /voice/opt/llama. Runs in the build container after download.sh.
#
# The compiled server is kept in /compiled (a cache volume) and only built
# again when its version changes.
set -e

# Keep the version in sync with downloads.txt.
LLAMA=llama.cpp-b13852
# Change the cache name (e.g. add "-2") when the cmake flags or the copied
# files change, so the old compiled files are not reused.
CACHE=/compiled/$LLAMA

rm -rf /tmp/llama /voice/opt/llama

if [ -f "$CACHE/llama-server" ]; then
    echo "== Using the compiled $LLAMA from the cache"
    cp -a "$CACHE" /voice/opt/llama
    /voice/opt/llama/llama-server --version
    exit 0
fi

mkdir /tmp/llama
tar -xzf "/downloads/$LLAMA.tar.gz" -C /tmp/llama --strip-components=1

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

# Collect the files in a temporary folder, then move it into the cache, so
# a broken build never leaves a half-filled cache behind.
rm -rf "$CACHE.part"
mkdir -p "$CACHE.part"
cp /tmp/llama/build/bin/llama-server "$CACHE.part/"
# The server's libraries (with their version links) and the CPU backends.
find /tmp/llama/build/bin -maxdepth 1 -name '*.so*' -exec cp -a {} "$CACHE.part/" \;
find "$CACHE.part" -type f -exec strip --strip-unneeded {} +
mv "$CACHE.part" "$CACHE"

cp -a "$CACHE" /voice/opt/llama
/voice/opt/llama/llama-server --version
du -sh /voice/opt/llama
