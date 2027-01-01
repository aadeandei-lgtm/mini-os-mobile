# Kernel MSM8953 (mido) -- SKELETON

Folder ini menyiapkan kernel untuk **Xiaomi Redmi Note 4X (mido, Snapdragon 625 / MSM8953)**.
Belum ada kernel yang dibangun. JANGAN menebak alamat repo/commit: isi `SUMBER.txt`
dengan sumber yang kamu pilih dan pin commit SHA-nya.

## Isi
- `SUMBER.txt` -- daftar repo + commit + folder patch (format sama dengan qcom-msm8937).
- `build.sh` -- salin dari `../../qcom-msm8937/kernel/build.sh` lalu sesuaikan:
  - `ARCH=arm64`, `CROSS_COMPILE=aarch64-linux-gnu-`, clang + lld.
  - DTB mido: `msm8953-mtp.dtb` / `xiaomi-mido` (cek di `arch/arm64/boot/dts/qcom/`).
  - Pembungkus `Image.gz-dtb` (kernel mido menggunakan appended DTB).
- `config` -- `.config` dari kernel stock mido, lalu:
  - `CONFIG_ARCH_MSM8953=y` (wajib; config msm8937 justru `is not set`)
  - pastikan binderfs, ashmem, PSI, MEMCG, CGROUPS, ZRAM, USER_NS aktif
    (lihat `../../../pmos/kernel-fragment.config` sebagai acuan minimal).

## Sumber kernel mido yang dikenal (pilih satu, pin commitnya)
- LineageOS kernel mido: `https://github.com/LineageOS/android_kernel_xiaomi_msm8953`
- Mi-Thorium / Hyper kernel mido (varian lain)

## Cek cepat sebelum build
```bash
grep -E '^CONFIG_ARCH_MSM8953=' config        # harus =y
grep -E '^CONFIG_ANDROID_BINDERFS=|^CONFIG_ASHMEM=' config
```

## Catatan
- mido memakai **appended DTB** (Image.gz + dtb) seperti Redmi 3S, bukan FIT image.
- mido bootloader (fastboot Xiaomi) butuh `boot.img` sesuai `boot-meta.json` -- isi dulu file itu dari stock.
