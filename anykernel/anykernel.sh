### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers
## IRonarc Kernel by IRONHIDE

### AnyKernel setup
# global properties
properties() { '
kernel.string=IRonarc Kernel 5.10.226 | __IRONARC_VERSION__ | by IRONHIDE
do.devicecheck=0
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=0
device.name1=sky
device.name2=river
device.name3=
device.name4=
device.name5=
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
'; } # end properties


### AnyKernel install
# boot shell variables (Android 12+ GKI 5.10 boot header v4)
BLOCK=boot;
IS_SLOT_DEVICE=auto;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

# import functions/variables and setup patching - see for reference (DO NOT REMOVE)
. tools/ak3-core.sh;

ui_print " ";
ui_print "  ___ ____";
ui_print " |_ _|  _ \\ ___  _ __   __ _ _ __ ___";
ui_print "  | || |_) / _ \\| '_ \\ / _\` | '__/ __|";
ui_print "  | ||  _ < (_) | | | | (_| | | | (__";
ui_print " |___|_| \\_\\___/|_| |_|\\__,_|_|  \\___|";
ui_print " ";
ui_print "  IRonarc Kernel | Linux 5.10.226";
ui_print "  Version    : 5.10.226-android12-9-IRonarc";
ui_print "  Release    : __IRONARC_VERSION__ (__IRONARC_DATE__)";
ui_print "  Maintainer : IRONHIDE";
ui_print " ";

# boot install (split_boot/flash_boot leaves init_boot/ramdisk untouched)
split_boot;
flash_boot;
## end boot install
