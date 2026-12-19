# Saigo GKI — tuning, performance & stability notes

This branch is the daily-driver configuration of Saigo. The notes below cover
what the kernel ships with, which knobs actually matter, and where the
non-obvious behaviour (and the fixes for it) lives.

---

## 1. Release vs. instrumented builds

`arch/arm64/configs/gki_defconfig` now produces a **release** kernel.  It used
to inherit the AOSP *debug* options, which is a poor fit for a daily driver:

| Option | Effect while enabled |
|:--|:--|
| `CONFIG_KASAN` | ~2x slowdown on memory-heavy workloads, big memory overhead |
| `CONFIG_UBSAN` + `CONFIG_UBSAN_TRAP` | any UB report becomes a kernel panic |
| `CONFIG_KFENCE` | random allocation delays + sampling overhead |
| `CONFIG_PAGE_OWNER` | bookkeeping on every page alloc/free |
| `CONFIG_INIT_ON_ALLOC_DEFAULT_ON` | zeroes every allocation (allocator hot path) |
| `CONFIG_PANIC_ON_OOPS` | a single recoverable oops reboots the device |

They are all off in the shipped config.  A single `olddefconfig` no longer
silently re-enables anything, and the CI job fails the build if one of them
comes back.

If you *want* the instrumentation (bring-up, debugging a crash), merge the debug
fragment:

```sh
make ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- O=out gki_defconfig
scripts/kconfig/merge_config.sh -m -O out out/.config arch/arm64/configs/saigo_debug.config
make ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- O=out olddefconfig
```

The GitHub workflow exposes the same thing as the `debug` input.

Two entries that never existed in this tree (`CONFIG_SUSPEND_TO_IDLE`,
`CONFIG_PM_RUNTIME`) were dropped from the defconfig; they were silently
ignored.  `CONFIG_SECURITYFS` (selected by `CONFIG_SECURITY_SAFESETID`) and
`CONFIG_STACKPROTECTOR_PER_TASK` are back at their upstream values.

## 2. SchedHorizon (`schedhorizon` cpufreq governor)

Path: `/sys/devices/system/cpu/cpufreq/schedhorizon/` (a shared tunables object;
some platform drivers expose a per-cluster copy as
`/sys/devices/system/cpu/cpufreq/policy<N>/schedhorizon/` instead).

| File | Meaning |
|:--|:--|
| `efficient_freq` | ascending list of frequencies (kHz) the governor may sit on |
| `up_delay` | per-step delay in ms before the next step is unlocked |
| `rate_limit_us` | minimum interval between two frequency updates |

Example:

```sh
G=/sys/devices/system/cpu/cpufreq/schedhorizon
echo "300000 576000 1017600" > $G/efficient_freq
echo "0 40 80"                > $G/up_delay
```

Behaviour and configuration are strictly validated:

* no steps configured (the default) ⇒ the governor is exactly schedutil;
* entries must be non-zero and strictly ascending, max 16 steps;
* `up_delay` entries are capped at 60000 ms;
* a step whose delay has not expired clamps the request to that step, after the
  delay the next step is unlocked.

Fixes in this branch:

* an unconfigured governor used to request **0 Hz** (the default table was
  `{0}`), which hangs or misbehaves depending on the cpufreq driver;
* `match_nearest_efficient_step()` could return `nsteps` and read one entry past
  the end of both tables; it is now clamped;
* the step tables were `kmalloc()`-ed, swapped under the running fast path and
  `kfree()`-ed, i.e. the scheduler could read freed/uninitialised memory.  They
  are now fixed-size arrays protected by a raw spinlock, and `current_step`
  moved from the (cluster-shared) tunables into the per-policy state so one
  cluster can no longer move another cluster's step;
* `efficient_freq`/`up_delay` parsing accepted trailing garbage, uninitialised
  entries and unbounded counts — replaced with a strict parser;
* leftover `pr_err("Started")`-style debug spam in the write path is gone and
  the `%llu`/`unsigned int` format mismatch is fixed.

## 3. Scheduler: BORE + CASS

* BORE: `/proc/sys/kernel/sched_bore`, `sched_burst_*` (all default on /
  upstream values).
* CASS replaces `select_task_rq_fair`, so it owns wake-up CPU selection for CFS
  and RT tasks.
* `CONFIG_SCHED_PREFER_SILVER` (Oplus-derived "prefer the little cores" filter)
  is only wired into the *original* `select_task_rq_fair`, which CASS replaces —
  so with this config it is inactive.  Its lazy cluster detection also used to
  run from the wake-up path and could race with itself on two CPUs and publish a
  torn cpumask (torn masks contain CPUs `>= nr_cpu_ids`, which crashes every
  `cpu_rq()` user).  Detection now runs exactly once from `late_initcall`.

## 4. Memory

The working-set protection knobs are available as
`/proc/sys/vm/{anon_min_ratio,clean_low_ratio,clean_min_ratio}` (defaults
15/15/10, bounded 0..100).

Fixed in this branch: `shrink_page_list()` used to skip **every** page whenever
*either* class was below its minimum, which stopped all LRU reclaim as soon as
one class was protected and turned reclaimable pressure into an OOM kill.  It
now only skips pages of the protected class, matching what `get_scan_count()`
already did.

## 5. Wakelock blocker (Boeffla)

`/sys/class/misc/boeffla_wakelock_blocker/{wakelock_blocker,wakelock_blocker_default,debug,version}`

* list writes no longer overflow the list buffers by one byte
  (`len == sizeof(list) - 1` was accepted before);
* the `;name;` search string is replaced through RCU instead of being rewritten
  in place while the atomic wakelock path reads it;
* names are matched as whole `;`-separated entries (blocking `wlan` no longer
  kills `wlan_wow_wl`), and the 52-byte on-stack name buffer that overflowed for
  50-character wakelock names is gone.

## 6. I/O, network, power

* `ssg` is built in but not forced as the default elevator; the platform's
  `bfq`/`mq-deadline` choice (via DT/`init`) is left alone.
* BBRv3 (`CONFIG_TCP_CONG_BBRPLUS`) is compiled in and `bbr` is the default
  congestion control.
* idle governor is `teo` (already in `CONFIG_CMDLINE`), RCU is lazy.

## 7. CI

`.github/workflows/main.yml`:

* builds on `v*` tags as well (the release step already expected that);
* ccache across runs, keyed on toolchain/LTO/debug;
* audits the defconfig against the tree's Kconfig files
  (`scripts/saigo-config-audit.py`) so entries that do not exist can no longer
  be silently dropped;
* asserts that every Saigo feature survives `olddefconfig`;
* asserts that no sanitizer option sneaks into a release build;
* publishes a `.sha256` next to the flashable zip and skips releases for
  instrumented builds.

## If it does not boot

1. Flash the **AnyKernel3 zip**, not the bare `Image.lz4` asset. The zip picks
   the right partition and slot; a raw image written with `fastboot flash boot`
   is unbootable on most A/B devices.
2. Recover with your stock boot image (`fastboot flash boot stock_boot.img`, or
   restore the backup you took first).
3. If you can, pull the last kernel log before rebooting: in recovery copy
   `/sys/fs/pstore/console-ramoops*` and `dmesg-ramoops*` off the device. That
   shows what the kernel was doing when it died, which is what a "doesn't boot"
   report needs to be fixable.
