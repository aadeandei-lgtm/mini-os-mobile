# Checklist Porting — `<brand>-<codename>`

Acuan lengkap: [Porting Docs Readme.md](../../Porting%20Docs%20Readme.md)

## Tahap 1 — Hardware & Bootloader
- [ ] Bootloader unlocked (`flash.locked=0`)
- [ ] Arsitektur `arm64-v8a` & Treble `true`
- [ ] Catat SoC, GPU, resolusi layar, DPI
- [ ] Cek `/proc/config.gz` & `/proc/filesystems`
- [ ] Cek baterai (`capacity` > 30% & `voltage_now` normal)

## Tahap 2 — Backup Anti-Brick
- [ ] Unduh Fastboot ROM stock yang sama persis di luar git
- [ ] Verifikasi isi arsip (`boot.img`, `dtbo.img`, `vbmeta.img`, `recovery.img`, `flash_all.bat`)

## Tahap 3 — Profil Perangkat
- [ ] Ekstrak `boot.img` (& `dtbo.img`/`vbmeta.img` bila ada)
- [ ] Isi `boot-meta.json` dari header asli `boot.img`
- [ ] Isi `device.toml` (tandai yang belum diketahui sebagai `TODO`)

## Tahap 4 & 5 — Kernel (`platforms/<vendor>-<soc>/kernel/`)
- [ ] Isi `SUMBER.txt`
- [ ] Buat `minios.fragment` & `build.sh`
- [ ] Clone & build kernel di WSL2 (`os-project`)
- [ ] Pin commit SHA stabil ke `SUMBER.txt`
- [ ] Verifikasi `.config` hasil build memuat semua `CONFIG_*` container

## Tahap 6 & 7 — Display, HAL & GPU Overlay
- [ ] Verifikasi display backend (`mdp` / `hwc`)
- [ ] Siapkan `vendor-blobs/gpu-overlay/` (git-ignored)

## Tahap 8, 9 & 10 — Runtime, Uji RAM & Flash
- [ ] Pakai ulang `02-dockdroid/android-runtime/arm64/` generik
- [ ] Uji RAM (`fastboot boot`): layar menyala & tampilan depan Mini OS muncul
- [ ] Sentuhan layar, USB RNDIS, SSH berjalan
- [ ] `/run/os-gpu.log` bersih (`0` baris `LAMBAT`)
- [ ] DockDroid status `READY` & bisa buka/tutup app
- [ ] Flash permanen (`fastboot flash boot`) — **hanya setelah semua uji RAM lolos & disetujui user**
