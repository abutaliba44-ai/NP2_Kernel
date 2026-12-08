#!/usr/bin/env bash
set -euo pipefail

KERNEL_DIR="${KERNEL_DIR:-kernel}"
ANYKERNEL_DIR="${ANYKERNEL_DIR:-AnyKernel3}"
KERNEL_TYPE="${KERNEL_TYPE:-NothingOSS}"

ROOT="$(pwd)"
DIST="${ROOT}/dist"
ZIP_NAME="kernel-${KERNEL_TYPE}-NP2-ReSukiSU.zip"

IMG="${KERNEL_DIR}/out/arch/arm64/boot/Image"
if [ ! -f "${IMG}" ]; then
  echo "ERROR: kernel Image not found at ${IMG}"
  exit 1
fi

cp "${IMG}" "${ANYKERNEL_DIR}/Image"

# Wi-Fi modules go where AnyKernel3 expects them (do.modules=1)
MOD_DIR="${ANYKERNEL_DIR}/modules/system/lib/modules"
mkdir -p "${MOD_DIR}"
if [ -f "rtl88x2bu/88x2bu.ko" ]; then
  cp "rtl88x2bu/88x2bu.ko" "${MOD_DIR}/"
fi
KO_AU="$(find rtl8812au -type f -name '*.ko' -print -quit 2>/dev/null || true)"
if [ -n "${KO_AU}" ]; then
  cp "${KO_AU}" "${MOD_DIR}/"
fi

cp Scripts/anykernel.sh "${ANYKERNEL_DIR}/anykernel.sh"

mkdir -p "${DIST}"
rm -f "${DIST}/${ZIP_NAME}"
( cd "${ANYKERNEL_DIR}" && zip -r9 "${DIST}/${ZIP_NAME}" . -x '.git*' -x 'README.md' -x '*placeholder' )

ls -lh "${DIST}/${ZIP_NAME}"
echo "zip_name=${ZIP_NAME}" >> "${GITHUB_OUTPUT:-/dev/null}"
