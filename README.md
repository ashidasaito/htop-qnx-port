# htop for QNX 8.0

A QNX porting layer for [htop](https://github.com/htop-dev/htop), the
cross-platform interactive process viewer. This repository is not a fork of
htop and does not vendor the upstream source tree. It contains only the QNX
patch, QNX build files, and build and run instructions needed to build
htop for QNX 8.0 and run it under QEMU.

> Status, 15 Dec 2026: the QNX backend is implemented, cross-compiles
> cleanly for QNX 8.0 x86_64, and runs on QNX 8.0 under QEMU with a live
> process list (evidence below).

## Upstream

- Project: htop, https://htop.dev/
- Source: https://github.com/htop-dev/htop
- Pinned upstream revision: commit `1a9a496` (the revision the patch in
  `patches/` was developed and built against)
- Licence: GPL-2.0-or-later upstream. See [LICENSE](LICENSE).

Fetch upstream separately:

```sh
git clone https://github.com/htop-dev/htop.git
cd htop
git checkout 1a9a496
git apply ../htop-qnx-port/patches/0001-qnx-platform.patch
```

## What the port does

Upstream htop has no QNX platform; a QNX (`nto`) host falls back to the
`unsupported` platform, which shows no processes. The patch adds a real
QNX backend:

- `qnx/QNXProcessTable.c` enumerates `/proc` and reads each process with
  the `DCMD_PROC_INFO`, `DCMD_PROC_STATUS`, `DCMD_PROC_MAPDEBUG_BASE`,
  and `DCMD_PROC_MAPINFO` devctl calls (`sys/procfs.h`, `sys/dcmd_proc.h`),
  plus `/proc/<pid>/cmdline`. CPU percent comes from per-process
  utime+stime deltas; resident memory is QNX `private_mem`, the closest
  analogue to RSS.
- `qnx/QNXMachine.c` reads CPU count and total RAM from the QNX syspage;
  used memory and aggregate CPU busy percent are summed over `/proc`
  (per-CPU counters are not exposed by QNX procfs, so every CPU meter
  shows the same aggregate; documented in code).
- `qnx/Platform.c` provides the default screen, the real QNX signal
  table, and uptime from `CLOCK_MONOTONIC`.
- `configure.ac` recognises a `nto*|qnx*` host triplet and selects the
  QNX platform; `Makefile.am` gains the matching conditional block.
- `qnx/build-qnx.sh` is a reproducible manual cross-build for hosts
  without autotools: it generates the `config.h` that
  `./configure --host=x86_64-pc-nto-qnx8.0.0` would produce and compiles
  the common sources plus the QNX backend in one GCC invocation.

## Build evidence (verified 15 Dec 2026)

Clean rebuild from scratch, zero compiler warnings, identical BuildID on
rebuild. Compiler: `x86_64-pc-nto-qnx8.0.0-gcc` 12.2.0 from the QNX SDP
8.0, with `QNX_HOST` and `QNX_TARGET` set.

```
build-qnx/htop: ELF 64-bit LSB pie executable, x86-64, dynamically linked,
interpreter /usr/lib/ldqnx-64.so.2,
BuildID[md5/uuid]=e81595104f30131315ae6d4cca31e7a7, with debug_info
size 323184 bytes; NEEDED: libncursesw.so.1, libm.so.3, libc.so.6
```

The QNX interpreter path confirms this is a QNX binary, not a host binary.
Full instructions: [docs/BUILD.md](docs/BUILD.md).

## Run evidence (verified 15 Dec 2026)

`build/run-qemu.sh` builds a minimal QNX 8.0 x86_64 IFS image with
`mkifs` (serial console, `pidin`, ksh, htop plus `libncursesw`, `libm`,
`libregex`, and terminfo) and boots it in QEMU with
`-machine pc -cpu max -m 256 -nographic -serial mon:stdio`. Verified
output from the serial console:

```
QNX-PROOF: procnto up, starting serial driver
QNX-PROOF: serial console on /dev/ser1
CPU:X86_64 Release:8.0.0  FreeMem:246MB/255MB
Processes: 4, Threads: 15
...
htop 3.6.0-dev
QNX-PROOF: dropping to ksh on serial console
```

Interactively, `TERM=xterm /proc/boot/htop` lists the real QNX
processes (`procnto-smp-instr`, `pipe`, `devc-ser8250`, `ksh`, and
htop itself) with live CPU and memory meters; tree view (F5), sort
menu (F6), and filter (F4) all respond, and `q` returns cleanly to
ksh. The demo video shows this run end to end.

Two IFS details matter on hosts whose SDP tree was extracted from a
Windows zip, where Unix exec bits are lost: every program and library
in `build/qemu-proof.build` carries `[perms=+x]`, otherwise procnto
refuses to start them (EACCES, then ELIBEXEC for the interpreter), and
`libncursesw` needs `libregex.so.1` in the image.

## Evidence map

| Requirement | Evidence | Status |
| --- | --- | --- |
| New repository in the submission period with patches/porting layer, QNX build files, build/run instructions (not a fork) | This repository; upstream by URL above | Ready to publish |
| Upstream referenced by URL; no vendored upstream tree | Upstream section; `patches/` only | Done |
| Public repository with visible open-source licence | [LICENSE](LICENSE) (full GPL-2.0 text) | Ready to publish |
| Builds for QNX 8.0 | Build evidence above | Done, verified 15 Dec 2026 |
| Runs on QNX 8.0 under QEMU with a live process list | Run evidence above; demo video | Done, verified 15 Dec 2026 |
| Demo video under 3 minutes, publicly viewable | [docs/DEMO.md](docs/DEMO.md) script; recorded 2:29 | Recorded; public URL to be added on publish |
| Patch applies to pinned upstream revision | `git apply --check` + apply on clean `1a9a496` checkout | Done, verified 15 Dec 2026 |

## Known limitations

- Verified on target 15 Dec 2026: process list, cmdline names, moving
  CPU percent, and memory meter all behave as documented below.
- Aggregate-only CPU meter (no per-CPU counters in QNX procfs), no load
  average, no swap meter, resident memory is `private_mem`, not true RSS.
- `DCMD_PROC_MAPINFO` count-then-fill and `/proc/<pid>/cmdline` are
  inferred from SDP headers and the shipped `pidin` binary; both fail
  soft to resident memory and comm respectively.
- The autotools route is wired but untested on a host without
  autoconf/automake; the manual script is the proven path.

## Licence

GPL-2.0-or-later. See [LICENSE](LICENSE). htop is copyright its upstream
authors; this porting layer is distributed under the same licence.
