# Building and running htop on QNX 8.0 (QEMU)

Status: build and QEMU run verified end to end 15 Dec 2026. Steps
below are the exact ones used for the verified build and run.

## Prerequisites

- QNX Software Development Platform (SDP) 8.0. Set the two layout
  variables to your own installation (no machine paths are committed):

  ```sh
  export QNX_HOST=/path/to/qnx/host/linux/x86_64
  export QNX_TARGET=/path/to/qnx/target/qnx
  ```

  The cross compiler is `$QNX_HOST/usr/bin/x86_64-pc-nto-qnx8.0.0-gcc`
  (GCC 12.2.0) and refuses to run unless both variables are set.
  `ncursesw` ships in the target: headers at
  `$QNX_TARGET/usr/include/curses.h`, library at
  `$QNX_TARGET/x86_64/usr/lib/libncursesw.so`.

- A QNX licence is required for `mkifs` and `qcc`. The raw GCC
  cross-compilers build without licence activation; image building does
  not. Never commit a licence key, licence file, or activation data.
- QEMU for running the image. Verified host QEMU: 8.2.2, guest
  `-m 256` MiB.

## 1. Fetch upstream and apply the patch

```sh
git clone https://github.com/htop-dev/htop.git
cd htop
git checkout 1a9a496
git apply ../htop-qnx-port/patches/0001-qnx-platform.patch
```

## 2. Cross-compile for QNX 8.0

Proven path (no autotools needed):

```sh
export QNX_HOST=/path/to/qnx/host/linux/x86_64
export QNX_TARGET=/path/to/qnx/target/qnx
sh qnx/build-qnx.sh
# -> build-qnx/htop
```

The script generates the `config.h` that
`./configure --host=x86_64-pc-nto-qnx8.0.0` (affinity, capabilities,
delayacct, sensors, and libunwind off, `CURSES_LIBS=-lncursesw`) would
produce, then compiles `htop.c`, the common sources, the generic
helpers, and the four `qnx/*.c` files in one GCC invocation.

Verified result: ELF64 x86-64 pie, interpreter
`/usr/lib/ldqnx-64.so.2`, BuildID
`e81595104f30131315ae6d4cca31e7a7`, 323,184 bytes, NEEDED
`libncursesw.so.1`, `libm.so.3`, `libc.so.6`, zero warnings, identical
BuildID on clean rebuild.

Autotools alternative (wired by the patch, untested on a host without
autoconf/automake): configure with
`--host=x86_64-pc-nto-qnx8.0.0 --disable-affinity
--disable-capabilities --disable-delayacct --disable-sensors
--without-libunwind CURSES_LIBS=-lncursesw` and
`CC=$QNX_HOST/usr/bin/x86_64-pc-nto-qnx8.0.0-gcc`.

## 3. Build the QEMU image and boot

```sh
cd ../htop-qnx-port
HTOP_BIN=/path/to/htop/build-qnx/htop ./build/run-qemu.sh
```

`run-qemu.sh` renders `build/qemu-proof.build` (a minimal QNX 8.0
x86_64 IFS: multiboot, serial console on the 8250 UART, `procnto`,
`devc-ser8250`, `pidin`, ksh, htop with `libncursesw`, `libm`, and
xterm/vt100 terminfo), builds it with `mkifs`, then boots:

```sh
qemu-system-x86_64 -machine pc -cpu max -smp 1 -m 256 \
    -display none -nographic -kernel qemu-proof.ifs -serial mon:stdio
```

The boot script prints `QNX-PROOF:` stage markers, runs `pidin info`,
`pidin`, and `htop --version`, then drops to ksh on the serial console.
From ksh, run `TERM=xterm /proc/boot/htop` for the live process list.

Without an activated SDP licence, `mkifs` exits 129 ("license check
failed") and no image is produced. Activate the licence with the SDP's
own tooling, then re-run. Verified end to end 15 Dec 2026: QNX 8.0
boots, `pidin info` reports Release 8.0.0, `htop --version` prints
3.6.0-dev, and interactive htop lists the live QNX processes.

If procnto refuses to start IFS programs with EACCES (13) or ELIBEXEC
(83), the SDP tree lost its Unix exec bits (common after extracting a
Windows zip). The buildfile already forces `[perms=+x]` on every
program and library, including the runtime linker. `libncursesw` also
needs `libregex.so.1` in the image, or htop fails with
`ldd:FATAL: Could not load library libregex.so.1`.

## 4. Verify on target

- `pidin info` shows CPU X86_64 and Release 8.0.0.
- htop lists real QNX processes (procnto, devc-ser8250, ksh, htop).
- CPU and memory meters show live values that change over time.
- Sorting, filtering, and tree view respond to key input.
- Quitting returns cleanly to ksh.
- Record known broken features in the top-level README limitations.

## Troubleshooting

- `mkifs` exit 129, "license check failed": no activated SDP licence on
  this machine. Activate the licence with the SDP's own tooling, then
  re-run. The full QEMU boot was verified end to end 15 Dec 2026 after
  licence activation.
- Implicit-declaration warnings for `dirfd`/`getpwnam` or a hard
  `PATH_MAX` error: the QNX feature-test macros are missing. The patch
  defines `_QNX_SOURCE`, `_POSIX_C_SOURCE=200809L`, and
  `_XOPEN_SOURCE=700`; do not remove them.
