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
  -e HID_GENERIC

# Match the stock kernel release EXACTLY, otherwise the stock vendor modules
# refuse to load (vermagic mismatch) and the phone bootloops.
STOCK_LOCALVERSION="${STOCK_LOCALVERSION:--android12-9-00029-g6315c5776365-ab15925896}"
./scripts/config --file out/.config \
  --set-str LOCALVERSION "${STOCK_LOCALVERSION}" \
  -d LOCALVERSION_AUTO
: > .scmversion
export LOCALVERSION=""

make ${MAKE_ARGS} olddefconfig

JOBS=$(( $(nproc) / 2 ))
[ "${JOBS}" -lt 1 ] && JOBS=1

make -j"${JOBS}" ${MAKE_ARGS} modules_prepare || true

EXPECTED_RELEASE="${EXPECTED_RELEASE:-5.10.252${STOCK_LOCALVERSION}}"
KR="$(make ${MAKE_ARGS} -s kernelrelease | tail -n1)"
echo "Kernel release: ${KR}"
echo "Expected      : ${EXPECTED_RELEASE}"
if [ "${KR}" != "${EXPECTED_RELEASE}" ]; then
  echo "ERROR: kernel release does not match the stock kernel; refusing to build"
  exit 1
fi
make -j1 ${MAKE_ARGS} vmlinux
make -j"${JOBS}" ${MAKE_ARGS} Image
