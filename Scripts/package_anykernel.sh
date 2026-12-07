#!/usr/bin/env bash
set -euo pipefail

if [ ! -f "${KERNEL_DIR}/out/arch/arm64/boot/Image" ]; then
  echo "ERROR: kernel Image not found"
  exit 1
fi

cp "${KERNEL_DIR}/out/arch/arm64/boot/Image" "${ANYKERNEL_DIR}/"
cp "${KERNEL_DIR}/out/arch/arm64/boot/Image.gz" "${ANYKERNEL_DIR}/" 2>/dev/null || true

# تضمين وحدة 88x2bu.ko إذا تم بناؤها
if [ -f "rtl88x2bu/88x2bu.ko" ]; then
  mkdir -p "${ANYKERNEL_DIR}/modules"
  cp "rtl88x2bu/88x2bu.ko" "${ANYKERNEL_DIR}/modules/"
fi

cp Scripts/anykernel.sh "${ANYKERNEL_DIR}/anykernel.sh"

cd "${ANYKERNEL_DIR}"
KERNEL_TYPE="${KERNEL_TYPE:-NothingOSS}"
ZIP_NAME="kernel-${KERNEL_TYPE}-NP2-ReSukiSU.zip"
zip -r9 "../${ZIP_NAME}" ./*
