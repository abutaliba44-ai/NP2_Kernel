#!/usr/bin/env bash
set -euo pipefail

KERNEL_DIR="${KERNEL_DIR:-kernel}"
DEFCONFIG="${DEFCONFIG:-gki_defconfig}"
DEFCONFIG_FRAGS="${DEFCONFIG_FRAGS:-vendor/waipio_GKI.config}"

cd "${KERNEL_DIR}"
mkdir -p out

ARCH=arm64 ./scripts/kconfig/merge_config.sh -m -O out \
  "arch/arm64/configs/${DEFCONFIG}" \
  $(for f in ${DEFCONFIG_FRAGS}; do echo "arch/arm64/configs/${f}"; done)

./scripts/config --file out/.config \
  -e USB_GADGET \
  -e USB_CONFIGFS \
  -e USB_CONFIGFS_UEVENT \
  -e USB_CONFIGFS_F_HID \
  -e HID \
  -e HIDRAW \
  -e HID_GENERIC \
  -e CFG80211 \
  -e MAC80211

make ${MAKE_ARGS} olddefconfig

JOBS=$(( $(nproc) / 2 ))
[ "${JOBS}" -lt 1 ] && JOBS=1

make -j"${JOBS}" ${MAKE_ARGS} modules_prepare || true
make -j1 ${MAKE_ARGS} vmlinux
make -j"${JOBS}" ${MAKE_ARGS} Image
