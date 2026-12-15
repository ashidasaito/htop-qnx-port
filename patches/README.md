# Patches

One QNX porting patch against upstream htop
(https://github.com/htop-dev/htop). This repository does not vendor the
upstream source tree; fetch upstream separately and apply the patch on top.

## Pinned upstream revision

- Commit `1a9a496` of https://github.com/htop-dev/htop

## Patch series

1. `0001-qnx-platform.patch` (1,149 lines): the complete QNX port.
   - New `qnx/` platform backend: process enumeration via `/proc` and
     `DCMD_PROC_*` devctl calls, CPU and memory meters from the QNX
     syspage and procfs, QNX signal table, platform defaults.
   - `configure.ac`: `nto*|qnx*` host case selecting the QNX platform,
     including the feature-test macros QNX headers require
     (`_QNX_SOURCE`, `_POSIX_C_SOURCE=200809L`, `_XOPEN_SOURCE=700`).
   - `Makefile.am`: QNX platform sources and headers under an
     `HTOP_QNX` conditional.
   - `qnx/build-qnx.sh`: reproducible manual cross-build for hosts
     without autotools.

Verified 15 Dec 2026: `git apply --check` and apply succeed on a clean
checkout of the pinned revision; cross-compiled cleanly with zero
warnings for QNX 8.0 x86_64 and run on QNX 8.0 under QEMU with a live
process list (see the top-level README evidence).

## How to apply

```sh
git clone https://github.com/htop-dev/htop.git
cd htop
git checkout 1a9a496
git apply --check ../htop-qnx-port/patches/0001-qnx-platform.patch
git apply ../htop-qnx-port/patches/0001-qnx-platform.patch
```

Then build per [../docs/BUILD.md](../docs/BUILD.md).

## Patch hygiene

- No generated files, binaries, or unmodified upstream copies.
- Upstream copyright and licence notices preserved; new files carry
  GPLv2+ headers matching upstream.
- Never commit a QNX licence key, licence file, or activation data.
