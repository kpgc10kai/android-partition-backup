#!/bin/sh
#
# Pull a backup from the device and verify SHA256SUMS locally.
#
set -eu

DEST=${1:-./backup_img}
SOURCE=${2:-/sdcard/backup_img}

adb pull "$SOURCE" "$DEST"
cd "$DEST"
sha256sum -c SHA256SUMS
