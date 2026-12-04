```
  ____        _
 / ___|  __ _(_) __ _  ___
 \___ \ / _` | |/ _` |/ _ \
  ___) | (_| | | (_| | (_) |
 |____/ \__,_|_|\__, |\___/
                |___/
```

# Saigo GKI — android12-5.10

[![Build Saigo GKI Kernel](https://github.com/Muchyutaka/Saigo-5.10/actions/workflows/build.yml/badge.svg)](https://github.com/Muchyutaka/Saigo-5.10/actions/workflows/build.yml)

Custom Android Generic Kernel Image (GKI 2.0) based on the **android12-5.10**
Android Common Kernel, at **Linux 5.10.276** — the final 5.10 LTS release.

```
uname -r  →  5.10.276-Saigo-Muchyutaka
```

## Features

| Area | What's inside |
|---|---|
| Scheduler | **BORE** (Burst-Oriented Response Enhancer) + **CASS** (Capacity Aware Superset Scheduler) + **SchedHorizon** cpufreq governor (boost/kungfu/util/wake-boost), prefer-silver |
| Networking | **BBRv3** (KMI-safe 5.10 port, default congestion control) + BBRplus, Westwood, HTCP, BIC; WireGuard |
| Root | **SukiSU-Nova** built-in (`CONFIG_KSU=y`) with **KPM** support — use the [official Nova manager](https://github.com/SukiSU-Nova/SukiSU-Nova/releases). Nova's hiding stack (mount/selinux/uts/avc/cpu spoof) is managed from the app's Kernel Extension Center |
| Toolchain | AOSP **clang-r574158 (clang 21.0.0)** by default; r584948 / r614150 selectable in CI |
| Optimization | **ThinLTO + Polly + -O3**, CFI, Shadow Call Stack, RCU lazy, TEO + NAP idle governors, **SSG** I/O scheduler (default), Boeffla wakelock blocker, WQ power-efficient, DAMON sysfs, tuned anon/clean watermarks |
| KMI | android12 **KMI 9** preserved — BORE uses `ANDROID_KABI` reserved padding; vendor modules keep loading (release string is ignored for CRC'd modules) |
| Installer | AnyKernel3 zip with a cool ASCII banner; kernel-only swap, GKI ramdisk untouched |
| Extras | Boot-time ASCII logo in dmesg, exFAT, DAMON monitoring, ADIOS/BFQ/Kyber I/O schedulers available |

> Kernel-side SUSFS is intentionally **not** patched in (its enable patch
> targets tiann/KernelSU, not Nova). Nova's built-in hiding extensions cover
> the same ground and are configured from the manager.

## Building

### GitHub Actions (recommended)

1. Push this repo to GitHub (or use this one).
2. **Actions → "Build Saigo GKI Kernel" → Run workflow**.
   - `clang_version`: `r574158` (default, clang 21.0.0 — fetched from its pinned AOSP commit) — `r547379` (clang 20, safest), or newer `r584948`/`r614150`/`r639965`.
   - `lto`: `thin` (default) / `full` / `none`.
   - `polly`: on by default.
   - `create_release`: publish a GitHub Release with the zip.
3. Download the `Saigo-5.10.276-Saigo-Muchyutaka-AnyKernel3` artifact.

Pushes to `main` and `v*` tags also trigger builds; tags publish releases.

### Locally

```sh
# AOSP clang r574158 in PATH (or CLANG_PATH=/path/to/clang-r574158/bin)
sudo apt install bc bison build-essential cpio flex kmod libelf-dev libssl-dev lz4 python3 zip
scripts/saigo/build.sh
```

Outputs `out/arch/arm64/boot/Image{,.lz4}` and `dist/Saigo-*-AnyKernel3-local.zip`.

## Flashing

1. **Back up your stock boot image first.**
2. Flash the AnyKernel3 zip with **KernelFlasher / Horizon Kernel Flasher / TWRP**
   on a GKI 2.0 device running an **android12-5.10** kernel.
3. Reboot, install the **SukiSU-Nova manager APK**, grant root, enjoy.

The installer prints the Saigo ASCII banner, swaps only the kernel inside
`boot` (A/B slots auto-detected), and leaves the GKI ramdisk, vendor_boot and
vbmeta handling to AnyKernel3's defaults.

## Repo layout (Saigo-specific)

```
.github/workflows/build.yml   CI: clang fetch → defconfig → build → AK3 zip → release
anykernel/anykernel.sh        installer script + ASCII banner (overlaid onto AnyKernel3)
drivers/kernelsu/             vendored SukiSU-Nova (see SAIGO-VENDOR.md)
scripts/saigo/build.sh        local build mirroring CI
init/main.c                   boot ASCII banner
arch/arm64/configs/gki_defconfig   all Saigo tuning lives here
ANDROID_KERNEL_PATCHES.md     upstream ACK patch-submission guide
```

## Credits

- Google / AOSP — Android Common Kernel & clang prebuilts
- [firelzrd](https://github.com/firelzrd/bore-scheduler) — BORE scheduler
- [kerneltoast](https://github.com/kerneltoast) — CASS scheduler
- SchedHorizon authors — horizon cpufreq governor
- Google BBR team — BBRv3 (5.10 KMI-safe port)
- [SukiSU-Nova](https://github.com/SukiSU-Nova/SukiSU-Nova) (ShirkNeko & contributors) — kernel root + KPM
- [osm0sis](https://github.com/osm0sis/AnyKernel3) — AnyKernel3
- AnyaKernel staging — base tuning this fork builds on

## Disclaimer

Flash at your own risk. This kernel modifies scheduling, memory and network
behavior and ships kernel-level root. Keep a stock boot backup. Not affiliated
with Google or the Android Open Source Project.
