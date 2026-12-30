<p align="center">
  <img src="assets/ironarc-banner.svg" alt="IRonarc 5.10.226 Kernel by IRONHIDE" width="100%" />
</p>

# IRonarc Kernel (`5.10.226-android12-9-IRonarc`)

Exact-match Android 12 GKI kernel (**Linux 5.10.226**, `android12-5.10`, **KMI generation 9**) for **Xiaomi `sky` / SM4450** (`23076RN4BI` — Redmi 12 5G / POCO M6 Pro 5G), maintained and built by **IRONHIDE**.

- **Branch:** `IRonarc` (separate from `main`, which stays on `6.6.166-IRonarc-4k`)
- **Kernel Name:** `IRonarc`
- **Maintainer / Builder:** `IRONHIDE`
- **Kernel Version:** `5.10.226-android12-9-IRonarc`
- **Build String:** `IRONHIDE@IRonarc`
- **Exact Upstream Tag:** `android12-5.10-2024-11_r3` (`4968e29b7f9287a83b91a18cb497dca5c34f8506`) — exact commit matching `5.10.226-android12-9-00047-g4968e29b7f92-ab12786767`
- **Kernel Base Credit:** **Venkat3620**
- **Toolchain:** AOSP Clang `r416183b` (`LLVM=1 LLVM_IAS=1`, `CONFIG_LTO_CLANG_FULL=y`, `CONFIG_CFI_CLANG=y`, `CONFIG_MODVERSIONS=y`)

---

## Build via GitHub Actions

Pushing to branch **`IRonarc`** automatically triggers [`.github/workflows/build-ironarc.yml`](.github/workflows/build-ironarc.yml) and uploads the **`IRonarc-5.10.226-android12-9`** artifact containing:
- `IRonarc-5.10.226-android12-9-<timestamp>.zip` — AnyKernel3 flashable zip (extract the outer GitHub artifact zip first!)
- `Image`, `Image.gz`, `Image.lz4`

You can also trigger a manual build from **Actions → Build IRonarc 5.10.226 Kernel → Run workflow**.

---

## Build Locally (Ubuntu 24.04 / Debian)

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

./build_ironarc.sh
```

---

## Flashing

Back up your current `boot` partition first! Extract the outer GitHub Actions artifact zip, then flash the inner **`IRonarc-5.10.226-android12-9-<timestamp>.zip`** via recovery (TWRP / OrangeFox) or a kernel flasher app. AnyKernel3 uses `split_boot` / `flash_boot`, so your ramdisk / root stays untouched.

---

## Changes From Upstream

- `Makefile`: `NAME = IRonarc` (version remains `5.10.226`)
- `include/uapi/linux/close_range.h`, `fs/file.c`: Backported `CLOSE_RANGE_CLOEXEC` (`1U << 2`) from Linux 5.11 (KMI-safe) so Android 15/16/17 `posix_spawn(..., POSIX_SPAWN_CLOEXEC_DEFAULT)` calls work without `EINVAL` / exit `127`
- `arch/arm64/configs/gki_defconfig`: `CONFIG_LOCALVERSION="-android12-9-IRonarc"` and `# CONFIG_LOCALVERSION_AUTO is not set` (keeps exact `android12-9` KVER prefix with no `-g<sha>`/`-dirty`)
- `build.config.common`: defaults `KBUILD_BUILD_USER=IRONHIDE`, `KBUILD_BUILD_HOST=IRonarc`, `LOCALVERSION=""`
- `build_ironarc.sh`: local build and AnyKernel3 packaging script (`clang-r416183b`)
- `anykernel/anykernel.sh`: AnyKernel3 config with IRonarc banner & `Venkat3620` credit
- `assets/ironarc-banner.svg`: IRonarc 5.10.226 README banner
- `.github/workflows/build-ironarc.yml`: GitHub Actions CI workflow for branch `IRonarc`
- `.gitignore`: un-ignores `.github/` and ignores local `out/`, `toolchain/`, `AnyKernel3/`

Upstream Android Common Kernel submission documentation is preserved in [`README.android.md`](README.android.md).

---

## Credits

- **Venkat3620** — Kernel base credit
- [`android.googlesource.com/kernel/common`](https://android.googlesource.com/kernel/common/+/refs/tags/android12-5.10-2024-11_r3) — Exact `android12-5.10-2024-11_r3` (`4968e29b7f92`) source
- **IRONHIDE** — IRonarc maintainer & builder
