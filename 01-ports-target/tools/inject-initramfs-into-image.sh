#!/usr/bin/env bash
# Ganti satu file di partisi boot FAT32 sebuah image disk (tanpa root, pakai mtools).
# usage: inject-initramfs-into-image.sh <image.img> <file-baru> [nama-di-image]
#   default nama-di-image = initramfs
set -euo pipefail
IMG="$1"; NEW="$2"; TARGET="${3:-initramfs}"
[ -f "$IMG" ] && [ -f "$NEW" ] || { echo "usage: $0 <image> <file-baru> [nama-di-image]" >&2; exit 2; }

# offset partisi pertama dari MBR
PART_OFF=$(python3 - "$IMG" <<'PY'
import struct, sys
with open(sys.argv[1], 'rb') as f:
    mbr = f.read(512)
lba = struct.unpack_from('<I', mbr[446 + 8:446 + 12])[0]
print(lba * 512)
PY
)
echo "boot partition offset: $PART_OFF byte (target: $TARGET)"

command -v mdir >/dev/null && command -v mcopy >/dev/null || {
  echo "ERROR: butuh mtools (mdir/mcopy)" >&2; exit 1; }

DEVSZ="@@$PART_OFF"
echo "--- isi partisi boot (sebelum) ---"
mdir -i "$IMG$DEVSZ" :: | head -40 || true

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
if mdir -i "$IMG$DEVSZ" "::$TARGET" >/dev/null 2>&1; then
  mcopy -i "$IMG$DEVSZ" "::$TARGET" "$TMP/orig"
  echo "backup $TARGET lama: $(stat -c%s "$TMP/orig") byte"
fi

mcopy -o -i "$IMG$DEVSZ" "$NEW" "::$TARGET"
mcopy -i "$IMG$DEVSZ" "::$TARGET" "$TMP/baru"

echo "--- verifikasi ---"
sha256sum "$NEW" "$TMP/baru"
[ "$(sha256sum "$NEW" | cut -d' ' -f1)" = "$(sha256sum "$TMP/baru" | cut -d' ' -f1)" ] \
  && echo "OK: $TARGET di image = file baru" \
  || { echo "ERROR: $TARGET di image berbeda" >&2; exit 1; }

# verifikasi tambahan untuk kernel: harus Image ARM64 (MZ + ARMd di offset 56)
if [ "$TARGET" = "vmlinuz" ]; then
  python3 - "$TMP/baru" <<'PY'
import sys
d = open(sys.argv[1], 'rb').read(60)
assert d[:2] == b'MZ' and d[56:60] == b'ARMd', "header Image ARM64 tidak valid"
print("OK: vmlinuz = Image ARM64")
PY
fi
