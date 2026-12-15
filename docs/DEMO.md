# Demo video (under 3 minutes)

Requirement: a publicly viewable demo video under 3 minutes showing htop
genuinely building for and running on QNX 8.0 under QEMU. Recorded
15 Dec 2026, runtime 2:29, 1920x1080. No simulated data, no mock
terminal output. Narration in English, natural voice, captions switch per sentence and match the narration exactly, with each
visual timed to the sentence it illustrates.

## Scenes (actual recording)

| Order | Scene | Narration |
| --- | --- | --- |
| 1 | Opening card: "Welcome" | "Hello, and welcome. In this short demo, I'll show you htop running on QNX 8.0, from the patch and the cross-build to a live process list under QEMU." |
| 2 | Title card: "htop for QNX 8.0", upstream URL | "This is htop, the interactive process viewer, ported to QNX 8.0. Upstream has no QNX platform, so on QNX it used to show no processes at all. This port fixes that." |
| 3 | Repository tour: `patches/`, `build/`, `docs/`, `LICENSE`, patch line count | "The repository holds one patch against upstream commit 1a9a496, the QNX build files, and the instructions. Upstream is referenced by URL, not forked, and everything is GPL-2.0." |
| 4 | Terminal: cross-compiler version, `file` output with QNX interpreter and BuildID | "The patch adds a QNX backend that reads processes from procfs with devctl calls. It cross-compiles cleanly with the SDP GCC, with zero warnings, and the binary's interpreter is the QNX loader, so this is a real QNX executable." |
| 5 | QEMU boots the mkifs image; `pidin info`, `htop --version` | "Now the same binary goes into a minimal QNX 8.0 image built with mkifs, booted in QEMU on the serial console. pidin info confirms QNX 8.0 on x86_64, and htop reports its version." |
| 6 | Inside QNX: `TERM=xterm /proc/boot/htop`, tree, sort, filter | "And here is htop itself, listing procnto, the serial driver, the shell, and htop, with live CPU and memory meters. Tree view works. Sorting works. Filtering works." |
| 7 | Quit htop, back to ksh, `pidin info` again | "Quitting returns cleanly to the shell, and pidin info still shows QNX 8.0 running." |
| 8 | Limitations card | "Honest limits: the CPU meter is aggregate because QNX procfs has no per-CPU counters, and resident memory is private memory, the closest analogue. Both are documented in the code." |
| 9 | Closing card | "htop for QNX 8.0: a real backend, a clean cross-build, and a live process list on QNX. Reproduce it from docs/BUILD.md." |
| 10 | Thank-you card | "Thank you for watching. The patch, the build files, and the full instructions are in the repository, ready to reproduce." |

## Recording checklist

- [x] Build shown is the real build output (compiler version, `file`).
- [x] QEMU boot and htop run are the real serial session; no error
      frames, no private paths on screen (checked frame by frame).
- [x] Process list clearly shows QNX system processes, values changing.
- [x] No licence key, password, private path, or personal data on screen.
- [x] Narration natural and synced per sentence, captions match narration
      exactly, runtime 2:29, audio mean -21.8 dB, max -3.1 dB, no clipping.
- [ ] Video public; confirm it plays logged out, then add the URL to the
      README evidence map and the Devpost submission.
