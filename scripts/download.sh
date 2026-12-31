#!/bin/sh
# Downloads every file in downloads.txt into /downloads (a cache volume) and
# checks its SHA-256. Files already downloaded and correct are kept.
set -e

LIST="$(dirname "$0")/downloads.txt"
mkdir -p /downloads

grep -v '^#' "$LIST" | grep -v '^$' | while read -r name sha url; do
    file="/downloads/$name"
    if [ -f "$file" ] && echo "$sha  $file" | sha256sum -c --quiet 2>/dev/null; then
        continue
    fi
    echo "Downloading $name"
    curl -sSfL --retry 3 -o "$file.part" "$url"
    if ! echo "$sha  $file.part" | sha256sum -c --quiet; then
        echo "Checksum mismatch for $name" >&2
        rm -f "$file.part"
        exit 1
    fi
    mv "$file.part" "$file"
done
