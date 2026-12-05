# T1101 vendor-module / KMI findings (static analysis only)

This file records verified evidence about the Tecno Megapad 11 (T1101,
MT6789/Helio G99) stock firmware. It is **not** a claim that this universal
GKI kernel supports T1101 hardware, and it changes no kernel behaviour.

## Stock firmware identity

- ROM: `Tecno-MegaPad-11-T1101-27`
- Fingerprint: `TECNO/T1101-OP/TECNO-T1101:12/SP1A.210812.016/260410V931:user/release-keys`
- `boot.img` SHA-256 `cd5014801188c3cf846fa643b8939abdb82053920d9c9fa05caa0fb25c0267ef`
- `vendor_boot.img` SHA-256 `3e5ad0ed1db71cc8deb17b65a0592f2fc6336e4bc5bd55d47dcee2674a92cf1f`
- `dtbo.img` SHA-256 `6759b2941f89e1d3fe76761db601a9e6be25547d79c49e76e0fdb2295f43e7ca`
- `vendor_dlkm.img` SHA-256 `e402d28aa1f1a5e75e69f0324026b42ddd69f233a8c8878229e835235523b098`

Original firmware was not modified. Working copies and the full analysis
scripts/outputs live outside this repository in
`/home/yutaka/firmware_analysis/T1101/`.

## Verified mismatch

| Property | Stock T1101 modules | Built Saigo kernel (CI artifact) |
|---|---|---|
| Kernel release | `5.10.237-android12-9-g9d8141349139-dirty` | `5.10.276-Saigo-Muchyutaka` |
| Vermagic | `... SMP preempt mod_unload modversions aarch64` | `... SMP preempt mod_unload modversions aarch64` |
| Compiler | Clang 12.0.5, full LTO | Clang 21.0.0, ThinLTO |
| Modules | 203 (200 at 5.10.237, 3 prebuilts at 4.19.191) | — |

Static symbol analysis: 156 of 203 vendor modules reference symbols absent
from the Saigo `System.map` (examples: `mtk_ipi_register`, `mtk_smi_larb_get`,
`cmdq_pkt_create`, `dmabuf_to_secure_handle`). The release string in the
vermagic also differs, so the module loader will reject stock modules without
forcing ABI checks, which this project explicitly does not do.

## Consequences for this repository

- Adding MT6789 drivers or T1101 device trees to the universal GKI kernel
  would not fix the mismatch and would harm universal support.
- The device-specific drivers for this SoC live in `vendor_dlkm`; their source
  (`kernel/tecno/T1101` per the device tree's `BoardConfig.mk`) is not present
  in this repository or locally.
- No T1101-specific config was enabled. `gki_defconfig`, device support and
  build targets are unchanged.
- The workflow now records the kernel vermagic and the full `.config` in the
  build artifacts so this comparison can be repeated for any future build.

## Validation status

`STATICALLY CHECKED` / `DEVICE TEST REQUIRED`. No flashing, no runtime module
loading test, no claim of working hardware support.
