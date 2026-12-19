<div align="center">
  <img src="assets/banner.jpg" alt="Saigo Banner" width="100%" />
</div>

<div align="center">

# Saigo GKI

> *"Built with intent. Driven daily."*

**A custom GKI kernel based on `5.10.276 (EOL)` for `android12-5.10`, built for daily use with root,hiding and more baked in.**

Forked from [ip2na/anya-kernel](https://github.com/ip2na/anya-kernel)

</div>

---

## Features

- **Kernel:** Linux 5.10.276 (EOL), Android 12 GKI, KMI 9
- **Toolchain:** AOSP Clang 21, ThinLTO, Polly, `-O3`
- **Root & System:** SukiSU-Nova, SUSFS, NoMount


### Additions

- **Scheduling:** BORE + CASS with SchedHorizon governor
- **Networking:** BBRv3 (default TCP congestion control), WireGuard
- **Extras:** SSG I/O scheduler, Boeffla Wakelock Blocker, exFAT, DAMON

---

## Tuning & debug

- The shipped config follows AOSP's GKI config, instrumentation included
  (KASAN/KFENCE/UBSAN). The de-instrumented performance config exists but is
  not shipped: it did not boot on every device yet (see `TUNING.md`).
- cpufreq governor knobs: `/sys/devices/system/cpu/cpufreq/schedhorizon/`
  (`efficient_freq`, `up_delay`, `rate_limit_us`).
- scheduler: `/proc/sys/kernel/sched_bore`, `sched_burst_*`.
- memory: `/proc/sys/vm/{anon_min_ratio,clean_low_ratio,clean_min_ratio}`.
- wakelocks: `/sys/class/misc/boeffla_wakelock_blocker/wakelock_blocker`.

Details on every knob, plus the performance/stability fixes in this branch, are
in [TUNING.md](TUNING.md).

---

## Small Q&A

<details open>
<summary><b>Q: Is this a personal project?</b></summary>
<br>
Yes. It's a fork with tweaks that I daily drive.
</details>

<details open>
<summary><b>Q: How do I flash it?</b></summary>
<br>
Back up your stock boot, then flash the zip in any custom recovery, or in a kernel flasher app if you're already rooted.
</details>

<details open>
<summary><b>Q: Which devices is it for?</b></summary>
<br>
Only android12-5.10 GKI devices. Flash at your own risk.
</details>

---

## Sources & Credits

Full credit and appreciation go to the upstream developers whose work made this build possible:

- **Forked From:** [ip2na/anya-kernel](https://github.com/ip2na/anya-kernel)
- **Common Kernel & Clang:** Google / AOSP
- **Schedulers:** firelzrd (BORE), kerneltoast (CASS) and the SchedHorizon developers
- **Networking:** Google's BBR team
- **Root & Hiding:** SukiSU-Nova (ShirkNeko et al.), simonpunk (susfs4ksu), [sidex15](https://github.com/sidex15/ksu_module_susfs) and [maxsteeel](https://github.com/maxsteeel/nomount)
- **Installer:** osm0sis (AnyKernel3)
- **Banner Art:** erynecad

---

<div align="center">

Built with dedication by **Muchyutaka**

</div>
