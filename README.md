<p align="center">
  <img src="assets/ironarc-banner.svg" alt="IRonarc Kernel by IRONHIDE" width="100%" />
</p>

# IRonarc Kernel

Custom Android 12 GKI kernel (**Linux 5.10.276**, `android12-5.10-lts`, **KMI gen 9**) for **Xiaomi `sky` / SM4450** (Redmi 12 5G / POCO M6 Pro 5G), maintained and built by **IRONHIDE**.

- **Kernel Name:** `IRonarc`
- **Display Version (`/proc/version`):** `IRonarc-5.10.276_<YYYYMMDD>_gki`
- **Underlying `uname -r`:** `5.10.276-android12-9-IRonarc` (kept KMI-safe for Android/BPF/netd/modules)
- **Build Identity:** `IRONHIDE@IRonarc`
- **Branch:** `IRonarc-5.10.276`
- **Base:** Android Common Kernel `android12-5.10-lts` (`5d61024e7d2e`)
- **Toolchain:** AOSP Clang `r416183b` (`LLVM=1 LLVM_IAS=1`, Full LTO, Clang CFI, `MODVERSIONS`)

---

## Highlights

- Clean GKI 5.10 (`android12-9` KMI) compatibility with stock `vendor_dlkm`
- Built-in **KernelSU-Next** (`dev-susfs`) with **SUSFS v2.4.0** (path/mount/kstat/map/symbol hiding, uname & bootconfig spoofing, open redirect, priority UID filter)
- **Baseband Guard (BBG)** anti-format protection for modem / EFS / persist partitions (`BBG_BLOCK_BOOT` and `BBG_BLOCK_RECOVERY` kept off for safe flashing)
- **Networking & Hotspot:** TCP **BBR** + `fq` default qdisc (`cubic` kept available), **CAKE**, **TTL / HL** targets, **IPSet** (`HASH_IP`, `HASH_NET`), **WireGuard**
- **Balanced battery tweaks:** `CONFIG_WQ_POWER_EFFICIENT_DEFAULT=y`, **TEO** cpuidle default, `CONFIG_PM_WAKELOCKS_GC=y`, and opt-in `/sys/power/ironarc_wl_blocker` (empty by default)
- Native **`CLOSE_RANGE_CLOEXEC`** support included in `5.10.276`
- Automated GitHub Actions builds & **GitHub Releases** with date-stamped AnyKernel3 zip only (`IRonarc-5.10.276_<YYYYMMDD>_gki.zip`)

---

## Building via GitHub Actions

1. Push to branch **`IRonarc-5.10.276`**, or go to **Actions → Build IRonarc Kernel → Run workflow**.
2. Optional input:
   - **`build_modules`** (default: `false`) — also compile GKI kernel modules
3. Download **`IRonarc-5.10.276_<YYYYMMDD>_gki.zip`** directly from **Releases** (or the matching Actions artifact).

---

## Building Locally (Ubuntu 24.04 / Debian)

```bash
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  bc binutils-aarch64-linux-gnu binutils-arm-linux-gnueabi \
  bison build-essential cpio curl device-tree-compiler flex \
  git libelf-dev libncurses-dev libssl-dev lz4 python3 \
  rsync unzip zip zlib1g-dev

mkdir -p toolchain/clang-r416183b
curl -sSL "https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86/+archive/refs/tags/android-12.1.0_r1/clang-r416183b.tar.gz" \
  | tar -xz -C toolchain/clang-r416183b

# Default: IRonarc-5.10.276_<YYYYMMDD>_gki.zip
./build_ironarc.sh

# Custom date / tag override
RELEASE_DATE=20261230 RELEASE_TAG=gki ./build_ironarc.sh
```

---

## Flashing

1. Back up your current `boot` partition first.
2. Download **`IRonarc-5.10.276_<YYYYMMDD>_gki.zip`** from **Releases** (or extract from the Actions artifact).
3. Flash **`IRonarc-5.10.276_<YYYYMMDD>_gki.zip`** via recovery (TWRP / OrangeFox) or a kernel flasher app.
4. Install the matching **KernelSU-Next Manager** APK (and optionally the `susfs4ksu` userspace module for SUSFS controls).

AnyKernel3 uses `split_boot` / `flash_boot`, so your ramdisk remains untouched.

---

## Credits

- **IRONHIDE** — Maintainer & builder
- **Sky Aosp Devs** — Base credit
- [`android.googlesource.com/kernel/common`](https://android.googlesource.com/kernel/common) — Android Common Kernel (`android12-5.10-lts`)
- [KernelSU-Next](https://github.com/KernelSU-Next/KernelSU-Next) / [pershoot/KernelSU-Next](https://github.com/pershoot/KernelSU-Next) — Built-in root
- [susfs4ksu](https://gitlab.com/simonpunk/susfs4ksu) — simonpunk (`gki-android12-5.10` v2.4.0)
- [Baseband-guard](https://github.com/vc-teahouse/Baseband-guard) — Anti-format partition guard
- [AnyKernel3](https://github.com/osm0sis/AnyKernel3) — osm0sis
