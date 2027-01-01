#!/bin/sh
# The live-build settings for manwiseOS. Run inside the build folder.
set -e

# --apt-recommends false: install only what is listed, nothing "recommended",
#   to keep the image small.
# --debian-installer none: a live system; an installer comes later.
# --memtest none: no memory test in the boot menu.
# --firmware-chroot/binary false: do not add every firmware package (that is
#   most of the image size); the few needed ones are in package-lists.
# --apt-indices false: no package lists in the image; the assistant runs
#   "apt update" before it installs anything.
# "persistence" (boot option): keep changes on a USB partition labelled
#   "persistence", so the downloaded model and memories survive a reboot.
# "noautologin" (boot option): no automatic login on the screen; manwiseOS
#   has no user login, the first screen shows the assistant instead.
lb config \
    --distribution trixie \
    --archive-areas "main non-free-firmware" \
    --binary-images iso-hybrid \
    --debian-installer none \
    --apt-recommends false \
    --memtest none \
    --firmware-chroot false \
    --firmware-binary false \
    --apt-indices false \
    --iso-volume manwiseOS \
    --iso-application manwiseOS \
    --bootappend-live "boot=live components persistence noautologin quiet hostname=manwise"
