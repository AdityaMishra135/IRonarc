<p align="center">
  <img src="assets/ironarc-banner.svg" alt="IRonarc Kernel by IRONHIDE" width="100%" />
</p>

# IRonarc Kernel

Custom Android 12 GKI kernel (**Linux 5.10.276**, `android12-5.10-lts`, **KMI gen 9**) for **Xiaomi `sky` / SM4450** (Redmi 12 5G / POCO M6 Pro 5G), tuned for **maximum KMI-safe battery life** and maintained by **IRONHIDE**.

- **Kernel Name:** `IRonarc` (**PowerSaver**)
- **Display Version (`/proc/version`):** `IRonarc-5.10.276_<YYYYMMDD>_powersaver`
- **Underlying `uname -r`:** `5.10.276-android12-9-IRonarc` (kept KMI-safe for Android/BPF/netd/modules)
- **Build Identity:** `IRONHIDE@IRonarc`
- **Branch:** `IRonarc-PowerSaver`
- **Base:** Android Common Kernel `android12-5.10-lts` (`5d61024e7d2e`)
- **Toolchain:** AOSP Clang `r416183b` (`LLVM=1 LLVM_IAS=1`, Full LTO, Clang CFI, `MODVERSIONS`)

---

## Highlights

- **100% KMI-safe** `android12-9` compatibility with stock `vendor_dlkm`
- **Workqueue power efficiency** (`CONFIG_WQ_POWER_EFFICIENT_DEFAULT=y`) — avoids waking sleeping cores for unbound work
- **TEO cpuidle governor** set as default (`.rating = 21` over `menu`) for better mobile idle prediction
- **Userspace wakelock GC** enabled (`CONFIG_PM_WAKELOCKS_GC=y`) to clean up stale wakeup sources
- **Opt-in wakelock blocker** (`/sys/power/ironarc_wl_blocker`, empty by default — safe out of the box)
- **Coalesced periodic writebacks** (`dirty_writeback_interval = 15s`, `dirty_expire_interval = 60s`) for fewer idle flash/CPU wakeups
- **Relaxed RCU boost delay** (`CONFIG_RCU_BOOST_DELAY=1500`) to cut unnecessary background boost wakeups
- **TCP BBR + `fq` default qdisc** (`CONFIG_TCP_CONG_BBR=y`, `CONFIG_DEFAULT_BBR=y`, `CONFIG_DEFAULT_FQ=y`, keeping `cubic` available) for faster burst completion and lower radio tail drain
- **Built-in KernelSU-Next** (`dev-susfs`) + **SUSFS v2.4.0** with `CONFIG_KSU_SUSFS_ENABLE_LOG` off by default to avoid kmsg/logd overhead
- Native **`CLOSE_RANGE_CLOEXEC`** support included in `5.10.276`

### Optional: Using the Wakelock Blocker
The blocker starts **empty** so calls, alarms, Wi-Fi, and notifications stay untouched. To block specific noisy wakelocks (exact names separated by `;`):
```bash
echo "wakelock_a;wakelock_b" > /sys/power/ironarc_wl_blocker
# Clear all:
echo "none" > /sys/power/ironarc_wl_blocker
```

---

## Building via GitHub Actions

1. Push to branch **`IRonarc-PowerSaver`**, or go to **Actions → Build IRonarc Kernel → Run workflow**.
2. Optional input:
   - **`build_modules`** (default: `false`) — also compile GKI kernel modules
3. Download the **`IRonarc-5.10.276_<YYYYMMDD>_powersaver`** artifact from the completed run.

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

# Default: IRonarc-5.10.276_<YYYYMMDD>_powersaver.zip
./build_ironarc.sh

# Custom date / tag override
RELEASE_DATE=20261230 RELEASE_TAG=powersaver ./build_ironarc.sh
```

---

## Flashing

1. Back up your current `boot` partition first.
2. Extract the downloaded GitHub Actions artifact zip.
3. Flash the inner **`IRonarc-5.10.276_<YYYYMMDD>_powersaver.zip`** via recovery (TWRP / OrangeFox) or a kernel flasher app.
4. Install the matching **KernelSU-Next Manager** APK (and optionally the `susfs4ksu` userspace module for SUSFS controls).

AnyKernel3 uses `split_boot` / `flash_boot`, so your ramdisk remains untouched.

---

## Credits

- **IRONHIDE** — Maintainer & builder
- **Sky Aosp Devs** — Base credit
- [`android.googlesource.com/kernel/common`](https://android.googlesource.com/kernel/common) — Android Common Kernel (`android12-5.10-lts`)
- [KernelSU-Next](https://github.com/KernelSU-Next/KernelSU-Next) / [pershoot/KernelSU-Next](https://github.com/pershoot/KernelSU-Next) — Built-in root
- [susfs4ksu](https://gitlab.com/simonpunk/susfs4ksu) — simonpunk (`gki-android12-5.10` v2.4.0)
- [AnyKernel3](https://github.com/osm0sis/AnyKernel3) — osm0sis
