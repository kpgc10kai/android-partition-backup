#!/system/bin/sh
#
# Verify a backup created by backup.sh.
#
# Usage:
#   su
#   sh verify.sh [backup-dir]
#
set -u

DEST=${1:-/sdcard/backup_img}

cd "$DEST" || {
  echo "error: cannot enter $DEST" >&2
  exit 1
}

[ -f SHA256SUMS ] || {
  echo "error: SHA256SUMS not found" >&2
  exit 1
}

sha256sum -c SHA256SUMS
