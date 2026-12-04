# Vendored SukiSU-Nova

This directory is a vendored copy of the SukiSU-Nova kernel-side root solution
(the `kernel/` directory of the upstream repository), integrated in-tree as
`drivers/kernelsu` and built via `CONFIG_KSU`.

## Provenance

| | |
|---|---|
| Upstream | https://github.com/SukiSU-Nova/SukiSU-Nova |
| Branch | `main` |
| Commit | `1439545f12bffe0263690ba862139b70ee5f20cf` (2026-11-17) |
| Upstream tag at vendoring time | `v3.0.0` |
| Commits on main at that commit | 4008 |
| Kernel-side license | GPL-2.0-only (see `LICENSE`) |
| Manager | https://github.com/SukiSU-Nova/SukiSU-Nova/releases (package `com.sukisu.nova`) |

## Local modifications

1. `Kbuild`: the upstream version block queries git history and a live release
   API (`git.zako.shirkneko.top`) at build time. It is replaced with a
   deterministic block pinned to the vendored commit
   (`KSU_VERSION = 30000 + 4008 + 996 = 35004`,
   `KSU_VERSION_FULL = v3.0.0-1439545f@main`), marked with
   `# CI: deterministic KSU_VERSION`. No other source changes.
2. `include/uapi`: upstream this is a symlink to `../../uapi` (the `uapi/`
   directory at the repository root, shared with userspace). Vendoring only
   `kernel/` would leave it dangling, so the symlink is replaced with real
   copies of the eight headers from `uapi/` at the same pinned commit
   (`app_profile.h`, `extension.h`, `feature.h`, `ksu.h`, `manager.h`,
   `selinux.h`, `sulog.h`, `supercall.h`). All `-I$(KSU_KERNEL_DIR)/include`
   lookups of `"uapi/*.h"` resolve against these files.

## Integration points (outside this directory)

- `drivers/Kconfig`: `source "drivers/kernelsu/Kconfig"`
- `drivers/Makefile`: `obj-$(CONFIG_KSU) += kernelsu/`
- `arch/arm64/configs/gki_defconfig`: `CONFIG_KSU=y`, `CONFIG_KPM=y`

## Notes

- Hooks use the `sys_enter` tracepoint + LSM hooks; `CONFIG_KPROBES=y` and
  `CONFIG_EXT4_FS=y` (both in gki_defconfig) satisfy the Kconfig dependencies.
- KPM (kernel patch modules) is enabled; it selects `KALLSYMS`/`KALLSYMS_ALL`,
  which gki_defconfig already enables.
- The official SukiSU-Nova manager signature is pinned in `Kbuild`
  (`KSU_EXPECTED_SIZE` / `KSU_EXPECTED_HASH`); use the official release APK.
- Kernel-side SUSFS (simonpunk/susfs4ksu) is **not** patched in: its enable
   patch targets tiann/KernelSU and does not apply to SukiSU-Nova. Nova ships
   its own hiding stack instead (mount_hide, selinux_hide, uts/avc/cpu spoof
   extensions, managed from the Nova manager's Kernel Extension Center).

## Updating

```sh
git clone https://github.com/SukiSU-Nova/SukiSU-Nova /tmp/nova
rm -rf drivers/kernelsu && mkdir drivers/kernelsu
cp -r /tmp/nova/kernel/. drivers/kernelsu/
# materialize the uapi symlink (see "Local modifications" #2):
rm drivers/kernelsu/include/uapi
mkdir drivers/kernelsu/include/uapi
cp /tmp/nova/uapi/*.h drivers/kernelsu/include/uapi/
# re-apply the deterministic Kbuild version block (see above), then:
# update the commit/count/tag in this file and in Kbuild.
```
