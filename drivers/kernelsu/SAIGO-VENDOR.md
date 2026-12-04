# vendored SukiSU-Nova

This is the `kernel/` directory of SukiSU-Nova, dropped in as `drivers/kernelsu`
and built with `CONFIG_KSU`. We use the **builtin** branch (manual hooks), not
main, because that's the one that carries the SUSFS support and pairs with the
susfs4ksu inline-hook patches.

- upstream: https://github.com/SukiSU-Nova/SukiSU-Nova
- branch: `builtin`
- commit: `4bec532dd447`
- license: GPL-2.0-only (see LICENSE)
- manager: `com.sukisu.nova`, from the upstream releases

## local changes

The upstream Makefile figures out KSU_VERSION by poking git history and the
GitHub releases API at build time. That doesn't work in a clean CI checkout and
isn't reproducible, so it's replaced with a hard pin:

```
KSU_VERSION      := 35004
KSU_VERSION_FULL := v3.0.0-4bec532d@builtin
```

Nothing else in the Nova source is touched. `include/uapi` is a real directory
on this branch (no symlink to fix up).

## susfs

The SUSFS core lives outside this directory:

- `fs/susfs.c`, `include/linux/susfs.h`, `include/linux/susfs_def.h`
- the `50_add_susfs_in_gki-android12-5.10.patch` hooks applied across fs/,
  kernel/, security/selinux, mm, block, drivers/input

Source is susfs4ksu **v2.4.0**, gki-android12-5.10 branch (simonpunk/susfs4ksu,
taken from a GitHub mirror since the canonical repo is on GitLab). Two small
adaptations were needed for this tree:

- `fs/stat.c` vfs_statx hunk re-applied by hand (our ACK has the `if (error)
  goto out_path` check before the mnt_id assignment, which the patch context
  didn't expect)
- `ksu_su_compat_enabled` is a plain bool in Nova builtin, not a static key, so
  the `static_branch_likely(&ksu_su_compat_enabled)` guards in fs/exec.c,
  fs/open.c, fs/stat.c were changed to plain bool reads
- `ksu_handle_sys_read` in fs/read_write.c passes `&buf, &count` to match Nova's
  3-argument signature

The userspace side is the sidex15/ksu_module_susfs module, flashed separately.

## integration points

- `drivers/Kconfig`: `source "drivers/kernelsu/Kconfig"`
- `drivers/Makefile`: `obj-$(CONFIG_KSU) += kernelsu/`
- `arch/arm64/configs/gki_defconfig`: CONFIG_KSU=y, CONFIG_KPM=y,
  CONFIG_KSU_SUSFS=y + the SUSFS sub-options

## updating

```sh
git clone -b builtin https://github.com/SukiSU-Nova/SukiSU-Nova /tmp/nova
rm -rf drivers/kernelsu && mkdir drivers/kernelsu
cp -r /tmp/nova/kernel/. drivers/kernelsu/
# re-pin the version block in Makefile, update the commit above
```

For susfs, re-copy the three core files from the susfs4ksu gki-android12-5.10
branch and re-apply the 50_add patch (watch the fs/stat.c hunk and the
ksu_su_compat_enabled / ksu_handle_sys_read adaptations noted above).
