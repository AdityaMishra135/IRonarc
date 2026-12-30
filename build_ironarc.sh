#!/usr/bin/env bash
# Build script for IRonarc Kernel (Linux 5.10.276) by IRONHIDE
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
KSUN_REPO="${KSUN_REPO:-https://github.com/pershoot/KernelSU-Next.git}"
KSUN_BRANCH="${KSUN_BRANCH:-dev-susfs}"
KSUN_COMMIT="${KSUN_COMMIT:-3eb37b1053d05cad7d2fc1e03b37a46eb6724935}"
KSUN_DIR="${KSUN_DIR:-${ROOT_DIR}/KernelSU-Next}"
ENABLE_KSUN="${ENABLE_KSUN:-1}"
BBG_REPO="${BBG_REPO:-https://github.com/vc-teahouse/Baseband-guard.git}"
BBG_COMMIT="${BBG_COMMIT:-48d9fdea643bcb41d204541400e9d8656b97a54f}"
BBG_DIR="${BBG_DIR:-${ROOT_DIR}/Baseband-guard}"
ENABLE_BBG="${ENABLE_BBG:-1}"
CLANG_DIR="${CLANG_DIR:-}"
RELEASE_DATE="${RELEASE_DATE:-$(date -u +%Y%m%d)}"
RELEASE_TAG="${RELEASE_TAG:-gki}"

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

if [[ "${ENABLE_KSUN}" == "1" ]]; then
    if [[ ! -d "${KSUN_DIR}/.git" ]]; then
        echo "[IRonarc] Cloning KernelSU-Next (${KSUN_BRANCH}) from ${KSUN_REPO}..."
        git clone --no-single-branch -b "${KSUN_BRANCH}" "${KSUN_REPO}" "${KSUN_DIR}"
    fi
    if ! git -C "${KSUN_DIR}" cat-file -e "${KSUN_COMMIT}^{commit}" 2>/dev/null; then
        git -C "${KSUN_DIR}" fetch --tags origin "${KSUN_BRANCH}"
    fi
    if git -C "${KSUN_DIR}" cat-file -e "${KSUN_COMMIT}^{commit}" 2>/dev/null; then
        git -C "${KSUN_DIR}" checkout -f -B "${KSUN_BRANCH}" "${KSUN_COMMIT}"
    else
        echo "[IRonarc] WARN: pinned commit ${KSUN_COMMIT} not found (upstream rebased?); using origin/${KSUN_BRANCH}"
        git -C "${KSUN_DIR}" checkout -f -B "${KSUN_BRANCH}" "origin/${KSUN_BRANCH}"
    fi
    KSUN_REL="$(python3 -c 'import os,sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))' "${KSUN_DIR}/kernel" "${ROOT_DIR}/drivers")"
    ln -sfn "${KSUN_REL}" "${ROOT_DIR}/drivers/kernelsu"
    echo "[IRonarc] KernelSU-Next ready at $(git -C "${KSUN_DIR}" rev-parse --short HEAD) (${KSUN_BRANCH})"
fi

if [[ "${ENABLE_BBG}" == "1" ]]; then
    if [[ ! -d "${BBG_DIR}/.git" ]]; then
        echo "[IRonarc] Cloning Baseband-guard from ${BBG_REPO}..."
        git clone "${BBG_REPO}" "${BBG_DIR}"
    fi
    if ! git -C "${BBG_DIR}" cat-file -e "${BBG_COMMIT}^{commit}" 2>/dev/null; then
        git -C "${BBG_DIR}" fetch origin main || true
    fi
    if git -C "${BBG_DIR}" cat-file -e "${BBG_COMMIT}^{commit}" 2>/dev/null; then
        git -C "${BBG_DIR}" checkout -f "${BBG_COMMIT}"
    else
        echo "[IRonarc] WARN: pinned BBG commit ${BBG_COMMIT} not found; using origin/main"
        git -C "${BBG_DIR}" checkout -f origin/main
    fi
    BBG_REL="$(python3 -c 'import os,sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))' "${BBG_DIR}" "${ROOT_DIR}/security")"
    ln -sfn "${BBG_REL}" "${ROOT_DIR}/security/baseband-guard"
    echo "[IRonarc] Baseband-guard ready at $(git -C "${BBG_DIR}" rev-parse --short HEAD)"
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
RELEASE_ID="${KERNEL_NAME}-${FULL_VER}_${RELEASE_DATE}_${RELEASE_TAG}"

cat <<'BANNER'
============================================================
  ___ ____
 |_ _|  _ \ ___  _ __   __ _ _ __ ___
  | || |_) / _ \| '_ \ / _` | '__/ __|
  | ||  _ < (_) | | | | (_| | | | (__
 |___|_| \_\___/|_| |_|\__,_|_|  \___|
============================================================
BANNER
echo "  Kernel      : ${KERNEL_NAME} Kernel (${FULL_VER})"
echo "  Display     : ${RELEASE_ID}"
echo "  Package     : ${RELEASE_ID}.zip"
echo "  Maintainer  : ${KBUILD_BUILD_USER}@${KBUILD_BUILD_HOST}"
echo "  KSUN+SUSFS  : ${ENABLE_KSUN} (${KSUN_BRANCH}@${KSUN_COMMIT:0:7})"
echo "  BBG         : ${ENABLE_BBG} (${BBG_COMMIT:0:7})"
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

# Write custom /proc/version display string while keeping utsname()->release KMI-safe
mkdir -p "${OUT_DIR}/include/generated"
printf '#define IRONARC_PROC_RELEASE "%s"\n' "${RELEASE_ID}" > "${OUT_DIR}/include/generated/ironarc_version.h"
echo "[IRonarc] Set /proc/version release: ${RELEASE_ID}"

# Generate UAPI headers before compiling so KernelSU-Next preinit runner builds cleanly
if [[ "${ENABLE_KSUN}" == "1" ]]; then
    echo "[IRonarc] Generating UAPI headers for KernelSU-Next preinit..."
    make "${MAKE_FLAGS[@]}" headers
fi

BUILD_TARGETS=(Image Image.gz Image.lz4)
if [[ "${BUILD_MODULES}" == "1" ]]; then
    BUILD_TARGETS+=(modules)
fi

echo "[IRonarc] Building targets: ${BUILD_TARGETS[*]}"
make "${MAKE_FLAGS[@]}" "${BUILD_TARGETS[@]}"

KERNEL_RELEASE="$(cat "${OUT_DIR}/include/config/kernel.release")"
echo "[IRonarc] Built uname release: ${KERNEL_RELEASE}"
echo "[IRonarc] Built /proc/version display: ${RELEASE_ID}"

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
    sed \
        -e "s#__IRONARC_RELEASE__#${RELEASE_ID}#g" \
        -e "s#__IRONARC_DATE__#${RELEASE_DATE}#g" \
        "${ROOT_DIR}/anykernel/anykernel.sh" > "${ANYKERNEL_DIR}/anykernel.sh"
    chmod +x "${ANYKERNEL_DIR}/anykernel.sh"
fi

rm -f "${ANYKERNEL_DIR}"/Image* "${ANYKERNEL_DIR}"/*.dtb "${ANYKERNEL_DIR}"/*.dtbo "${ANYKERNEL_DIR}"/*.zip
cp -f "${BOOT_OUT}/Image" "${ANYKERNEL_DIR}/Image"

ZIP_NAME="${RELEASE_ID}.zip"
(
    cd "${ANYKERNEL_DIR}"
    zip -r9 "${DIST_DIR}/${ZIP_NAME}" . \
        -x '.git*' -x 'README.md' -x '*.zip'
)

echo "============================================================"
echo "  Build complete!"
echo "  Display : ${RELEASE_ID}"
echo "  uname   : ${KERNEL_RELEASE}"
echo "  Zip     : ${DIST_DIR}/${ZIP_NAME}"
echo "============================================================"
ls -lh "${DIST_DIR}"
