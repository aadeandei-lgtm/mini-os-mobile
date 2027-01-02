#!/usr/bin/env bash
# Ganti file /initramfs di partisi boot FAT32 sebuah image disk (tanpa root, pakai mtools).
# usage: inject-initramfs-into-image.sh <image.img> <initramfs-baru>
set -euo pipefail
IMG="$1"; NEW="$2"
[ -f "$IMG" ] && [ -f "$NEW" ] || { echo "usage: $0 <image> <initramfs>" >&2; exit 2; }

# offset partisi pertama dari MBR
PART_OFF=$(python3 - "$IMG" <<'PY'
import struct, sys
with open(sys.argv[1], 'rb') as f:
    mbr = f.read(512)
lba = struct.unpack_from('<I', mbr[446 + 8:446 + 12])[0]
print(lba * 512)
PY
)
echo "boot partition offset: $PART_OFF byte"

command -v mdir >/dev/null && command -v mcopy >/dev/null || {
  echo "ERROR: butuh mtools (mdir/mcopy)" >&2; exit 1; }

DEVSZ="@@$PART_OFF"
echo "--- isi partisi boot (sebelum) ---"
mdir -i "$IMG$DEVSZ" :: | head -40 || true

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
if mdir -i "$IMG$DEVSZ" ::initramfs >/dev/null 2>&1; then
  mcopy -i "$IMG$DEVSZ" ::initramfs "$TMP/initramfs.orig"
  echo "backup initramfs lama: $(stat -c%s "$TMP/initramfs.orig") byte"
fi

mcopy -o -i "$IMG$DEVSZ" "$NEW" ::initramfs
mcopy -i "$IMG$DEVSZ" ::initramfs "$TMP/initramfs.baru"

echo "--- verifikasi ---"
sha256sum "$NEW" "$TMP/initramfs.baru"
[ "$(sha256sum "$NEW" | cut -d' ' -f1)" = "$(sha256sum "$TMP/initramfs.baru" | cut -d' ' -f1)" ] \
  && echo "OK: initramfs di image = file baru" \
  || { echo "ERROR: initramfs di image berbeda" >&2; exit 1; }
