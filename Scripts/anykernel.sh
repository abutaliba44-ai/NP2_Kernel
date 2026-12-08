# AnyKernel3 Ramdisk Mod Script
# osm0sis @ xda-developers

## AnyKernel setup
properties() { '
kernel.string=NP2 Kernel - NothingOSS ReSukiSU NetHunter
do.devicecheck=1
do.modules=1
do.systemless=1
do.cleanup=1
do.cleanuponabort=0
device.name1=Pong
device.name2=pong
supported.versions=13 - 16
supported.patchlevels=
'; }

# Shell variables
BLOCK=boot;
IS_SLOT_DEVICE=auto;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

## AnyKernel methods (must be after all vars)
. tools/ak3-core.sh;

## AnyKernel boot install
split_boot;
flash_boot;
## end boot install
