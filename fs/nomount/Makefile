# Makefile for NoMount

ifeq ($(filter /%,$(src)),)
NM_REAL_PATH := $(realpath $(srctree)/$(src))
else
NM_REAL_PATH := $(realpath $(src))
endif

# Vendored as plain files (no .git), so the upstream git commit-count probe
# can't work here. Leave NOMOUNT_COMMIT_COUNT unset; version stays at the base.
# Source: maxsteeel/nomount dev @ 588906ee06537c179b16fc3130859d9a95efce9e.

obj-$(CONFIG_NOMOUNT) += nomount.o
ccflags-y += -std=gnu11 -Wno-declaration-after-statement -O3 -fno-stack-protector

ifeq ($(shell grep -qE '\(\*[[:space:]]*__get\)' $(srctree)/include/linux/xattr.h 2>/dev/null && echo 1 || echo 0),1)
ccflags-y += -DNM_HAS_XATTR__GET
endif

# Older kernels may backport the four-argument statx/getattr API.
ifeq ($(shell grep -qE 'vfs_getattr_nosec([^;]*,){3}' $(srctree)/include/linux/fs.h 2>/dev/null && echo 1 || echo 0),1)
ccflags-y += -DNM_HAS_GETATTR_REQUEST_MASK
endif
