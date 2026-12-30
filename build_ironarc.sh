#!/usr/bin/env bash
# Build script for IRonarc Kernel (Linux 5.10.226-android12-9-IRonarc) by IRONHIDE
# Exact base: AOSP android12-5.10-2024-11_r3 (4968e29b7f9287a83b91a18cb497dca5c34f8506)
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${ROOT_DIR}"

KERNEL_NAME="IRonarc"
BUILDER_NAME="IRONHIDE"

OUT_DIR="${OUT_DIR:-${ROOT_DIR}/out}"
DIST_DIR="${DIST_DIR:-${OUT_DIR}/dist}"
JOBS="${JOBS:-$(nproc --all)}"
CLEAN="${CLEAN:-0}"
BUILD_MODULES="${BUILD_MODULES:-0}"
SKIP_ANYKERNEL="${SKIP_ANYKERNEL:-0}"
ANYKERNEL_REPO="${ANYKERNEL_REPO:-https://github.com/osm0sis/AnyKernel3.git}"
ANYKERNEL_DIR="${ANYKERNEL_DIR:-${ROOT_DIR}/AnyKernel3}"
CLANG_DIR="${CLANG_DIR:-}"

export ARCH=arm64
export SUBARCH=arm64
export KBUILD_BUILD_USER="${KBUILD_BUILD_USER:-${BUILDER_NAME}}"
export KBUILD_BUILD_HOST="${KBUILD_BUILD_HOST:-${KERNEL_NAME}}"
export LOCALVERSION="${LOCALVERSION-}"

if [[ -n "${CLANG_DIR}" ]]; then
    if [[ ! -d "${CLANG_DIR}/bin" ]]; then
        echo "ERROR: CLANG_DIR=${CLANG_DIR} does not contain a bin/ directory" >&2
        exit 1
    fi
    export PATH="${CLANG_DIR}/bin:${PATH}"
elif [[ -d "${ROOT_DIR}/toolchain/clang-r416183b/bin" ]]; then
    export PATH="${ROOT_DIR}/toolchain/clang-r416183b/bin:${PATH}"
fi

if ! command -v clang >/dev/null 2>&1; then
    echo "ERROR: clang not found. Install AOSP clang-r416183b or set CLANG_DIR." >&2
    exit 1
fi

if [[ "${CLEAN}" == "1" ]]; then
    echo "[IRonarc] Cleaning output directory: ${OUT_DIR}"
    rm -rf "${OUT_DIR}"
fi

mkdir -p "${OUT_DIR}" "${DIST_DIR}"

KVERSION="$(awk -F'= *' '/^VERSION *=/ {print $2; exit}' Makefile)"
KPATCHLEVEL="$(awk -F'= *' '/^PATCHLEVEL *=/ {print $2; exit}' Makefile)"
KSUBLEVEL="$(awk -F'= *' '/^SUBLEVEL *=/ {print $2; exit}' Makefile)"
FULL_VER="${KVERSION}.${KPATCHLEVEL}.${KSUBLEVEL}"
BUILD_DATE="$(date -u +%Y%m%d-%H%M)"

cat <<'BANNER'
============================================================
 ___ ____
|_ _|  _ \ ___  _ __   __ _ _ __ ___
 | || |_) / _ \| '_ \ / _` | '__/ __|
 | ||  _ < (_) | | | | (_| | | | (__
|___|_| \_\___/|_| |_|\__,_|_|  \___|
============================================================
BANNER
echo "  Kernel      : ${KERNEL_NAME} (${FULL_VER}-android12-9)"
echo "  Builder     : ${KBUILD_BUILD_USER}@${KBUILD_BUILD_HOST}"
echo "  Base Credit : Venkat3620"
echo "  AOSP Tag    : android12-5.10-2024-11_r3 (4968e29b7f92)"
echo "  Jobs        : ${JOBS}"
echo "  Clang       : $(clang --version | head -n 1)"
echo "  Out dir     : ${OUT_DIR}"
echo "============================================================"

MAKE_FLAGS=(
    -j"${JOBS}"
    O="${OUT_DIR}"
    ARCH=arm64
    LLVM=1
    LLVM_IAS=1
    CROSS_COMPILE=aarch64-linux-gnu-
    CROSS_COMPILE_COMPAT=arm-linux-gnueabi-
    DEPMOD=depmod
    KBUILD_BUILD_USER="${KBUILD_BUILD_USER}"
    KBUILD_BUILD_HOST="${KBUILD_BUILD_HOST}"
    LOCALVERSION="${LOCALVERSION}"
)

echo "[IRonarc] Applying gki_defconfig..."
make "${MAKE_FLAGS[@]}" gki_defconfig

BUILD_TARGETS=(Image Image.gz Image.lz4)
if [[ "${BUILD_MODULES}" == "1" ]]; then
    BUILD_TARGETS+=(modules)
fi

echo "[IRonarc] Building targets: ${BUILD_TARGETS[*]}"
make "${MAKE_FLAGS[@]}" "${BUILD_TARGETS[@]}"

KERNEL_RELEASE="$(cat "${OUT_DIR}/include/config/kernel.release")"
echo "[IRonarc] Built kernelrelease: ${KERNEL_RELEASE}"

BOOT_OUT="${OUT_DIR}/arch/arm64/boot"
for img in Image Image.gz Image.lz4; do
    if [[ -f "${BOOT_OUT}/${img}" ]]; then
        cp -f "${BOOT_OUT}/${img}" "${DIST_DIR}/${img}"
    fi
done

if [[ "${SKIP_ANYKERNEL}" == "1" ]]; then
    echo "[IRonarc] SKIP_ANYKERNEL=1 set; artifacts saved to ${DIST_DIR}"
    ls -lh "${DIST_DIR}"
    exit 0
fi

if [[ ! -d "${ANYKERNEL_DIR}" ]]; then
    echo "[IRonarc] Cloning AnyKernel3 from ${ANYKERNEL_REPO}..."
    git clone --depth 1 "${ANYKERNEL_REPO}" "${ANYKERNEL_DIR}"
fi

if [[ -f "${ROOT_DIR}/anykernel/anykernel.sh" ]]; then
    cp -f "${ROOT_DIR}/anykernel/anykernel.sh" "${ANYKERNEL_DIR}/anykernel.sh"
    chmod +x "${ANYKERNEL_DIR}/anykernel.sh"
fi

rm -f "${ANYKERNEL_DIR}"/Image* "${ANYKERNEL_DIR}"/*.dtb "${ANYKERNEL_DIR}"/*.dtbo "${ANYKERNEL_DIR}"/*.zip
cp -f "${BOOT_OUT}/Image" "${ANYKERNEL_DIR}/Image"

ZIP_NAME="${KERNEL_NAME}-${FULL_VER}-android12-9-${BUILD_DATE}.zip"
(
    cd "${ANYKERNEL_DIR}"
    zip -r9 "${DIST_DIR}/${ZIP_NAME}" . \
        -x '.git*' -x 'README.md' -x '*.zip'
)

echo "============================================================"
echo "  Build complete!"
echo "  Release : ${KERNEL_RELEASE}"
echo "  Zip     : ${DIST_DIR}/${ZIP_NAME}"
echo "============================================================"
ls -lh "${DIST_DIR}"
