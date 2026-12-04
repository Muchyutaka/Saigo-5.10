```
  ____        _
 / ___|  __ _(_) __ _  ___
 \___ \ / _` | |/ _` |/ _ \
  ___) | (_| | | (_| | (_) |
 |____/ \__,_|_|\__, |\___/
                |___/
```

# Saigo

My personal GKI kernel for android12-5.10 devices, sitting on 5.10.276 (the last
5.10 LTS). Built with AOSP clang 21, ThinLTO + Polly + O3, and a bunch of
scheduler/network tweaks I daily drive.

`uname -r` gives you `5.10.276-Saigo-Muchyutaka`.

## what's in it

- BORE + CASS schedulers, SchedHorizon cpufreq governor, prefer-silver
- BBRv3 as the default congestion control (plus bbrplus, westwood, htcp, bic)
- SukiSU-Nova (builtin branch) with KPM, and SUSFS v2.4.0 patched in for hiding
- NoMount path redirection subsystem compiled in (CONFIG_NOMOUNT)
- SSG io sched default, TEO/NAP idle, RCU lazy, boeffla wakelock blocker
- ThinLTO, Polly, -O3, CFI + shadow call stack kept from GKI
- WireGuard, exFAT, DAMON
- AnyKernel3 zip with a silly ASCII banner, kernel-only swap so the GKI ramdisk
  is left alone

KMI 9 is preserved, so vendor modules still load. BORE rides the ANDROID_KABI
reserved padding instead of breaking the layout.

## root + susfs

Root is SukiSU-Nova, grab the manager APK from their releases. SUSFS is compiled
into the kernel (the builtin Nova branch + susfs4ksu v2.4.0 gki-android12-5.10
patches), but you still need the userspace module to actually drive the hiding:
flash [sidex15/ksu_module_susfs](https://github.com/sidex15/ksu_module_susfs) in
the manager like any other module, then configure it from there.

NoMount is also in-kernel; its userspace side is the
[maxsteeel/nomount](https://github.com/maxsteeel/nomount) metamodule, flashed the
same way. It does path redirection / virtual file injection without real mounts.

## building

Easiest is GitHub Actions: Actions -> "Build Saigo GKI Kernel" -> Run workflow.
Defaults are clang r574158, thin LTO, Polly on. Tick create_release if you want
a release with the zip attached. Pushes to main and v* tags build too.

Locally:

```sh
# put AOSP clang r574158 in PATH, or set CLANG_PATH=/path/to/clang-r574158/bin
sudo apt install bc bison build-essential binutils-aarch64-linux-gnu cpio flex \
    kmod libelf-dev libssl-dev lz4 python3 zip
scripts/saigo/build.sh
```

You get `out/arch/arm64/boot/Image{,.lz4}` and a zip in `dist/`.

## flashing

Back up your stock boot first. Flash the AnyKernel3 zip with KernelFlasher /
Horizon Kernel Flasher / TWRP on an android12-5.10 GKI device, reboot, install
the Nova manager + the susfs module. A/B slots are handled automatically.

Only flash this on android12-5.10 GKI devices. Don't come crying to me if you
flash it on something else.

## layout

```
.github/workflows/build.yml   the CI
anykernel/anykernel.sh        installer + banner
drivers/kernelsu/             vendored SukiSU-Nova builtin (see SAIGO-VENDOR.md)
fs/susfs.c                    susfs core
scripts/saigo/build.sh        local build
init/main.c                   boot banner
arch/arm64/configs/gki_defconfig   all the tuning
```

## credits

Google/AOSP for the common kernel and clang, firelzrd for BORE, kerneltoast for
CASS, the SchedHorizon folks, Google's BBR team, SukiSU-Nova (ShirkNeko et al),
simonpunk for susfs4ksu, sidex15 for the susfs module, maxsteeel for NoMount,
osm0sis for AnyKernel3.

## disclaimer

Flash at your own risk. This ships kernel-level root and changes scheduling,
memory and network behaviour. Keep a stock boot backup. Not affiliated with
Google or AOSP.
