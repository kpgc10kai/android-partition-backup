#!/system/bin/sh
#
# Back up every /dev/block/by-name partition except userdata, cache, and sd*.
#
# Usage:
#   su
#   sh backup.sh [destination] [by-name-dir]
#
# Defaults:
#   destination  /sdcard/backup_img
#   by-name-dir  /dev/block/by-name
#
set -u

DEST=${1:-/sdcard/backup_img}
BYNAME=${2:-/dev/block/by-name}
LOG="$DEST/backup.log"

if [ "$(id -u)" != "0" ]; then
  echo "error: run as root (su)" >&2
  exit 1
fi

if [ ! -d "$BYNAME" ]; then
  echo "error: $BYNAME not found" >&2
  exit 1
fi

mkdir -p "$DEST" || {
  echo "error: cannot create $DEST" >&2
  exit 1
}

: > "$LOG" || exit 1
cd "$BYNAME" || exit 1

echo "destination: $DEST" | tee -a "$LOG"
echo "source:      $BYNAME" | tee -a "$LOG"

for f in *; do
  case "$f" in
    userdata*|cache*|sd*)
      echo "skip: $f" >> "$LOG"
      continue
      ;;
  esac

  # Only back up by-name symlinks to block devices.
  [ -L "$f" ] || continue

  target="$DEST/$f.img"
  echo "backup: $f -> $target" | tee -a "$LOG"

  if ! dd if="$f" of="$target" bs=4M conv=fsync 2>>"$LOG"; then
    echo "error: dd failed for $f" | tee -a "$LOG" >&2
    exit 1
  fi

  size=$(stat -c %s "$target" 2>/dev/null || echo "?")
  echo "$f size=$size" >> "$LOG"
done

sync

cd "$DEST" || exit 1
echo "writing SHA256SUMS" | tee -a "$LOG"
sha256sum *.img > SHA256SUMS || {
  echo "error: sha256sum failed" >&2
  exit 1
}

echo "done: $DEST" | tee -a "$LOG"
echo "next: verify with verify.sh, then pull to a PC" | tee -a "$LOG"
