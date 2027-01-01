# Xiaomi Redmi Note 4X (`mido` / MSM8953)

SKELETON porting untuk Mini OS + DockDroid di **Redmi Note 4X (mido)**.
Target arsitektur build: `aarch64-unknown-linux-musl` (arm64, Snapdragon 625).

## Status
- [x] Skeleton `device.toml`, `boot-meta.json` (TODO -- harus diisi dari HP asli)
- [x] Folder kernel `platforms/qcom-msm8953/`
- [ ] Baca hardware dari HP (adb) -- butuh mido tersambung USB
- [ ] boot.img stock mido -> isi `boot-meta.json`
- [ ] Kernel mido (ARCH_MSM8953) + fragment binderfs/ashmem/PSI/MEMCG
- [ ] Uji RAM (`fastboot boot`) -- hanya setelah checklist lolos

## Yang WAJIB dibaca dari HP asli (jangan ditebak)
```bash
adb shell getprop ro.product.device                 # mido
adb shell getprop ro.board.platform                 # msm8953
adb shell cat /proc/device-tree/compatible          # -> device.toml compatible
adb shell getprop ro.sf.lcd_density                 # 480 -> ui_width 540
adb shell cat /proc/partitions                      # userdata, boot, system
adb shell ls /dev/block/by-name/                    # userdata
adb shell cat /proc/config.gz | zcat | grep -E 'BINDER|ASHMEM|PSI|MEMCG|CGROUPS'
adb shell getprop ro.boot.bootdevice                # boot device
```

## Uji build (tanpa HP)
Binary arm64 sudah bisa dibangun di sandbox ssh10 (8 core/16 GB):
```bash
cd 04-mini-os
cargo build --release --target aarch64-unknown-linux-musl -p os-init
```
Hasil `os-init` arm64: 28 MB (dibangun 2027-01-01, sandbox sbx_001mb7...).

## Uji di HP
Ikuti `../../devices/_template/CHECKLIST.md`. Selalu `fastboot boot` (RAM) sebelum
`fastboot flash boot` permanen.
