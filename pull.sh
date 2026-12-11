#!/bin/sh
#
# Pull a backup from the device and verify SHA256SUMS locally.
#
set -eu

DEST=${1:-./backup_img}
SOURCE=${2:-/sdcard/backup_img}

if [ -e "$DEST" ]; then
  echo "error: destination already exists: $DEST" >&2
  echo "choose a new directory" >&2
  exit 1
fi

adb pull "$SOURCE" "$DEST"
cd "$DEST"
sha256sum -c SHA256SUMS
