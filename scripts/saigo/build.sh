#!/usr/bin/env bash
# Saigo GKI local build -- mirrors .github/workflows/build.yml
#
# Requirements: AOSP clang (default r574158) in PATH or CLANG_PATH, plus
# bc bison flex libelf-dev libssl-dev lz4 python3 zip git cpio kmod and
# binutils-aarch64-linux-gnu (for clang --prefix/--gcc-toolchain discovery).
#
# Usage:
#   scripts/saigo/build.sh                 # thin LTO + Polly + O3 (repo defaults)
#   LTO=full scripts/saigo/build.sh        # full LTO
#   POLLY=false scripts/saigo/build.sh     # disable Polly
#   CLANG_PATH=/path/to/clang-r574158/bin scripts/saigo/build.sh
#
# Output: out/arch/arm64/boot/Image{,.lz4} and an AnyKernel3 zip in dist/

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

OUT="${OUT:-out}"
LTO="${LTO:-thin}"
POLLY="${POLLY:-true}"
JOBS="${JOBS:-$(nproc)}"

if [ -n "${CLANG_PATH:-}" ]; then
  export PATH="$CLANG_PATH:$PATH"
fi
command -v clang >/dev/null || { echo "error: clang not found (set CLANG_PATH)"; exit 1; }
clang --version | head -n1

# CROSS_COMPILE is required on 5.10 even with LLVM=1: without it the top-level
# Makefile never passes --target to clang (Makefile:590) and the build fails
# with "unknown register name 'x0' in asm". LLVM=1 still selects clang/lld.
MAKE_ARGS=(ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- O="$OUT" LOCALVERSION=)

echo "==> gki_defconfig"
make "${MAKE_ARGS[@]}" gki_defconfig

case "$LTO" in
  full)
    sed -i 's/^CONFIG_LTO_CLANG_THIN=y/# CONFIG_LTO_CLANG_THIN is not set/; s/^# CONFIG_LTO_CLANG_FULL is not set/CONFIG_LTO_CLANG_FULL=y/' "$OUT/.config" ;;
  none)
    sed -i 's/^CONFIG_LTO=y/# CONFIG_LTO is not set/; s/^CONFIG_LTO_CLANG_THIN=y/# CONFIG_LTO_CLANG_THIN is not set/; s/^# CONFIG_LTO_NONE is not set/CONFIG_LTO_NONE=y/' "$OUT/.config" ;;
esac
[ "$POLLY" = "false" ] && sed -i 's/^CONFIG_LLVM_POLLY=y/# CONFIG_LLVM_POLLY is not set/' "$OUT/.config"

make "${MAKE_ARGS[@]}" olddefconfig

RELEASE="$(make -s "${MAKE_ARGS[@]}" kernelrelease)"
echo "==> kernel release: $RELEASE"
[ "$RELEASE" = "5.10.276-Saigo-Muchyutaka" ] || echo "warning: unexpected release string"

echo "==> building (-j$JOBS)"
make -j"$JOBS" "${MAKE_ARGS[@]}" \
  KBUILD_BUILD_USER=Muchyutaka KBUILD_BUILD_HOST=Saigo \
  Image Image.lz4

echo "==> packaging AnyKernel3"
mkdir -p dist
AK3="$(mktemp -d)"
git clone --depth=1 https://github.com/osm0sis/AnyKernel3 "$AK3/ak3"
rm -rf "$AK3/ak3/.git" "$AK3/ak3/ramdisk" "$AK3/ak3/modules" "$AK3/ak3/patch"
cp anykernel/anykernel.sh "$AK3/ak3/anykernel.sh"
cp "$OUT/arch/arm64/boot/Image" "$AK3/ak3/Image"
{
  echo "Build: local ($(date -u +%Y-%m-%d' '%H:%M' UTC'))"
  echo "Toolchain: $(clang --version | head -n1)"
  echo "LTO: $LTO | Polly: $POLLY"
  echo "Commit: $(git rev-parse --short HEAD 2>/dev/null || echo unknown)"
} > "$AK3/ak3/buildinfo.txt"
ZIP="dist/Saigo-$RELEASE-AnyKernel3-local.zip"
(cd "$AK3/ak3" && zip -r9 "$ROOT/$ZIP" . -x '*.git*')
rm -rf "$AK3"

echo "==> done: $ZIP"
ls -lh "$OUT/arch/arm64/boot/Image" "$OUT/arch/arm64/boot/Image.lz4" "$ZIP"
