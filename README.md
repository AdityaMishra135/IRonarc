<p align="center">
  <img src="assets/ironarc-banner.svg" alt="IRonarc Kernel by IRONHIDE" width="100%" />
</p>

# IRonarc Kernel

Custom Android 12 GKI kernel (**Linux 5.10.226**, `android12-5.10`, **KMI gen 9**) for **Xiaomi `sky` / SM4450** (Redmi 12 5G / POCO M6 Pro 5G), maintained and built by **IRONHIDE**.

- **Kernel Name:** `IRonarc`
- **Kernel Version:** `5.10.226-android12-9-IRonarc`
- **Build Identity:** `IRONHIDE@IRonarc`
- **Branch:** `IRonarc` *(default branch `main` hosts the `6.6.166-IRonarc-4k` tree)*
- **Base:** Android Common Kernel `android12-5.10-2024-11_r3` (`4968e29b7f92`)
- **Toolchain:** AOSP Clang `r416183b` (`LLVM=1 LLVM_IAS=1`, Full LTO, Clang CFI, `MODVERSIONS`)

---

## Highlights

- Clean GKI 5.10 (`android12-9` KMI) compatibility with stock `vendor_dlkm`
- Backported **`CLOSE_RANGE_CLOEXEC`** (`1U << 2`) from Linux 5.11 so Android 15/16/17 `posix_spawn(..., POSIX_SPAWN_CLOEXEC_DEFAULT)` calls succeed natively without `-EINVAL` / exit `127`
- Automated GitHub Actions builds with versioned AnyKernel3 packaging (`IRonarc-5.10.226_<YYYYMMDD>-<version>.zip`)
- Dynamic swap allocation for reliable Full LTO linking on CI runners

---

## Building via GitHub Actions

1. Push to branch **`IRonarc`**, or go to **Actions → Build IRonarc Kernel → Run workflow**.
2. Optional inputs:
   - **`release_version`** (default: `v1.0`) — sets the release tag in the zip and artifact name, e.g. `IRonarc-5.10.226_20261230-v1.0.zip`
   - **`build_modules`** (default: `false`) — also compile GKI kernel modules
3. Download the **`IRonarc-5.10.226_<YYYYMMDD>-<version>`** artifact from the completed run.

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

# Default: IRonarc-5.10.226_<YYYYMMDD>-v1.0.zip
./build_ironarc.sh

# Custom version / date
RELEASE_VERSION=v1.1 RELEASE_DATE=20261230 ./build_ironarc.sh
```

---

## Flashing

1. Back up your current `boot` partition first.
2. Extract the downloaded GitHub Actions artifact zip.
3. Flash the inner **`IRonarc-5.10.226_<YYYYMMDD>-<version>.zip`** via recovery (TWRP / OrangeFox) or a kernel flasher app.

AnyKernel3 uses `split_boot` / `flash_boot`, so your ramdisk and root remain untouched.

---

## Key Changes

- `Makefile`: `NAME = IRonarc` (`5.10.226`)
- `arch/arm64/configs/gki_defconfig`: `CONFIG_LOCALVERSION="-android12-9-IRonarc"`, `# CONFIG_LOCALVERSION_AUTO is not set`
- `build.config.common`: defaults `KBUILD_BUILD_USER=IRONHIDE`, `KBUILD_BUILD_HOST=IRonarc`, `LOCALVERSION=""`
- `include/uapi/linux/close_range.h`, `fs/file.c`: KMI-safe backport of `CLOSE_RANGE_CLOEXEC`
- `build_ironarc.sh`, `anykernel/anykernel.sh`: versioned AnyKernel3 packaging and clean flash output
- `.github/workflows/build-ironarc.yml`: CI workflow with `release_version` support and Full LTO swapfile

Upstream Android Common Kernel documentation is preserved in [`README.android.md`](README.android.md).

---

## Credits

- **IRONHIDE** — Maintainer & builder
- [`android.googlesource.com/kernel/common`](https://android.googlesource.com/kernel/common) — Android Common Kernel (`android12-5.10`)
- [AnyKernel3](https://github.com/osm0sis/AnyKernel3) — osm0sis
