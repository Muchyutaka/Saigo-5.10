#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0
"""
Audit a kernel defconfig against the Kconfig files in the tree.

`make olddefconfig` silently drops entries for symbols that do not exist, which
is how the Saigo defconfig ended up carrying options copied from another tree
(CONFIG_SUSPEND_TO_IDLE, CONFIG_PM_RUNTIME, CONFIG_MEMFD_ASHMEM_SHIM, ...).
This script reports them up front so they can be fixed instead of ignored.

Usage: scripts/saigo-config-audit.py [defconfig ...]

Exit status is non-zero when an entry has no Kconfig definition.
"""

import os
import re
import sys

SYMBOL_RE = re.compile(r"\s*(?:menu)?config\s+([A-Za-z0-9_]+)\s*$")
ENTRY_RE = re.compile(r"(?:# )?(CONFIG_[A-Za-z0-9_]+)(?: is not set|=)")


def kconfig_symbols(root):
    symbols = set()
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [d for d in dirnames
                       if d not in (".git", "out", "build", "dist")]
        for name in filenames:
            if name != "Kconfig" and not name.startswith("Kconfig."):
                continue
            path = os.path.join(dirpath, name)
            try:
                with open(path, errors="ignore") as handle:
                    for line in handle:
                        match = SYMBOL_RE.match(line)
                        if match:
                            symbols.add(match.group(1))
            except OSError as err:
                print(f"warning: cannot read {path}: {err}", file=sys.stderr)
    return symbols


def audit(defconfig, symbols):
    missing = []
    with open(defconfig, errors="ignore") as handle:
        for lineno, line in enumerate(handle, 1):
            match = ENTRY_RE.match(line)
            if match and match.group(1)[len("CONFIG_"):] not in symbols:
                missing.append((lineno, match.group(1)))
    return missing


def main(argv):
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    defconfigs = argv[1:] or [
        os.path.join("arch", "arm64", "configs", "gki_defconfig"),
        os.path.join("arch", "arm64", "configs", "saigo_debug.config"),
    ]

    # Walk the whole tree: options live in arch/, init/, usr/, crypto/,
    # sound/, drivers/, ... and it is easy to miss a directory.
    symbols = kconfig_symbols(root)

    status = 0
    for defconfig in defconfigs:
        path = defconfig if os.path.isabs(defconfig) else os.path.join(root, defconfig)
        if not os.path.exists(path):
            print(f"skip {defconfig}: not found", file=sys.stderr)
            continue

        missing = audit(path, symbols)
        if missing:
            status = 1
            print(f"{defconfig}: {len(missing)} entr(ies) without a Kconfig definition")
            for lineno, symbol in missing:
                print(f"  {defconfig}:{lineno}: {symbol}")
        else:
            print(f"{defconfig}: OK ({len(symbols)} symbols known)")

    return status


if __name__ == "__main__":
    sys.exit(main(sys.argv))
