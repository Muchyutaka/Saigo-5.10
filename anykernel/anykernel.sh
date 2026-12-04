### AnyKernel3 Ramdisk Mod Script -- Saigo GKI (android12-5.10)
## osm0sis @ xda-developers (AnyKernel3)
## Saigo packaging by Muchyutaka

### AnyKernel setup
# global properties
properties() { '
kernel.string=Saigo 5.10.276-Saigo-Muchyutaka
do.devicecheck=0
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
device.name1=
device.name2=
device.name3=
device.name4=
device.name5=
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
'; } # end properties

# boot shell variables
# GKI android12-5.10: kernel lives in boot (not init_boot); A/B auto-detected.
BLOCK=boot;
IS_SLOT_DEVICE=auto;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

# import functions/variables and setup patching - see for reference (DO NOT REMOVE)
. tools/ak3-core.sh;

### Saigo install banner
ui_print " ";
ui_print '____________________________________________';
ui_print ' ';
ui_print '   _____       _           ';
ui_print '  / ___/____ _(_)___ _____ ';
ui_print '  \__ \/ __ `/ / __ `/ __ \';
ui_print ' ___/ / /_/ / / /_/ / /_/ /';
ui_print '/____/\__,_/_/\__, /\____/ ';
ui_print '             /____/        ';
ui_print ' ';
ui_print '  5.10.276-Saigo-Muchyutaka';
ui_print '  GKI android12-5.10 (KMI 9)';
ui_print '____________________________________________';
ui_print ' ';
ui_print ' >> BORE + CASS + SchedHorizon scheduler';
ui_print ' >> BBRv3 default TCP congestion control';
ui_print ' >> SukiSU-Nova root + KPM (built-in)';
ui_print ' >> ThinLTO + Polly + O3 (AOSP clang)';
ui_print ' >> SSG I/O scheduler | TEO idle | RCU lazy';
ui_print ' ';
if [ -f "$AKHOME/buildinfo.txt" ]; then
  while IFS= read -r saigo_line; do
    ui_print " $saigo_line";
  done < "$AKHOME/buildinfo.txt";
  ui_print ' ';
fi;
ui_print ' !! GKI 2.0 device with android12-5.10 kernel ONLY';
ui_print ' !! Flash at your own risk. Keep a stock boot backup!';
ui_print ' ';
ui_print '____________________________________________';
ui_print ' ';

# boot install
# split_boot/flash_boot: swap the kernel only, leave the GKI ramdisk untouched
split_boot;
flash_boot;

ui_print ' ';
ui_print '____________________________________________';
ui_print ' ';
ui_print ' Saigo installed. Reboot and enjoy~';
ui_print ' Root: install the SukiSU-Nova manager APK';
ui_print '       (github.com/SukiSU-Nova/SukiSU-Nova)';
ui_print ' ';
ui_print ' 5.10.276-Saigo-Muchyutaka | by Muchyutaka';
ui_print '____________________________________________';
## end boot install
