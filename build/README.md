# Build files

QNX build and run entry points. Full instructions are in
[../docs/BUILD.md](../docs/BUILD.md).

| File | Purpose | Status |
| --- | --- | --- |
| `build-qnx.sh` | Cross-compile patched upstream htop for QNX 8.0 (`QNX_HOST`, `QNX_TARGET`, `HTOP_SRC`) | Verified 15 Dec 2026: clean build, zero warnings, reproducible BuildID |
| `qemu-proof.build` | Minimal QNX 8.0 IFS buildfile for QEMU serial console | Verified 15 Dec 2026 end to end in QEMU |
| `run-qemu.sh` | Render the buildfile, build the IFS with `mkifs`, boot QEMU | Verified 15 Dec 2026 end to end; `mkifs` needs an activated SDP licence (exit 129 without one) |

Rules for this directory:

- Reference the SDP only through `QNX_HOST` and `QNX_TARGET`. Never commit
  absolute paths from a developer machine.
- Never commit a QNX licence key, licence file, password, or activation
  data.
