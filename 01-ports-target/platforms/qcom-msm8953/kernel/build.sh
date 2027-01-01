#!/bin/sh
# Bangun kernel mido (MSM8953) dari nol. Jalankan di Linux aarch64/x86_64 dengan
# clang + lld + make (mis. sandbox ssh10 atau WSL Ubuntu):
#   sh build.sh [folder-kerja]
# Hasil: <folder-kerja>/kernel-Image.gz-dtb
#
# REPO_LOKAL=<source kernel yang sudah ada> mengambil dari disk, tanpa internet.
# CONFIG_FRAGMENT=<file> (default: minios.fragment di folder ini) ditambahkan ke .config.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=${1:-/root/kernel-mido}
SRC=$WORK/src
DEFCONFIG=${DEFCONFIG:-msm8953_defconfig}
FRAGMENT=${CONFIG_FRAGMENT:-$HERE/minios.fragment}

grep -v '^#' "$HERE/SUMBER.txt" | while read -r dir repo commit patch; do
    [ -z "$repo" ] && continue
    dst=$SRC; [ "$dir" = . ] || dst=$SRC/$dir
    [ -d "$dst/.git" ] && continue
    [ -n "${REPO_LOKAL:-}" ] && repo=file://$REPO_LOKAL/$dir
    git init -q "$dst"
    git -C "$dst" fetch -q --depth 1 "$repo" "$commit"
    git -C "$dst" checkout -q FETCH_HEAD
    [ "$patch" = - ] || for p in "$HERE/patches/$patch"/*.patch; do git -C "$dst" apply "$p"; done
done

mkdir -p "$SRC/out"
# Prefer clang/lld (kernel Android msm8953 dibangun dengan clang).
if command -v clang >/dev/null 2>&1 && command -v ld.lld >/dev/null 2>&1; then
    m() { make -C "$SRC" O=out ARCH=arm64 CC=clang LD=ld.lld AR=llvm-ar NM=llvm-nm \
        OBJCOPY=llvm-objcopy OBJDUMP=llvm-objdump STRIP=llvm-strip \
        CLANG_TRIPLE=aarch64-linux-gnu- CROSS_COMPILE=aarch64-linux-gnu- "$@"; }
else
    m() { make -C "$SRC" O=out ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- "$@"; }
fi
m "$DEFCONFIG"
# Tambahkan fragment (binderfs/ashmem/PSI/MEMCG/...) lalu biarkan make menyelesaikan konflik.
if [ -f "$FRAGMENT" ]; then
    cat "$FRAGMENT" >> "$SRC/out/.config"
fi
m olddefconfig
m -j"$(nproc)" Image.gz

# mido memakai appended DTB (Image.gz-dtb): ambil DTB mido dari build.
DTB=$(find "$SRC/out/arch/arm64/boot/dts/qcom" -name 'msm8953-qrd-sku3.dtb' -o -name 'msm8953-mtp.dtb' 2>/dev/null | head -1)
[ -n "$DTB" ] || DTB=$(find "$SRC/out/arch/arm64/boot/dts/qcom" -name '*.dtb' 2>/dev/null | head -1)
cat "$SRC/out/arch/arm64/boot/Image.gz" "$DTB" > "$WORK/kernel-Image.gz-dtb"
echo "Selesai: $WORK/kernel-Image.gz-dtb (dtb: $DTB)"
