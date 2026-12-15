#!/bin/sh
# run-qemu.sh - build a minimal QNX 8.0 IFS image with mkifs and boot it
# in QEMU with htop on the serial console.
#
# STATUS: verified end to end 15 Dec 2026 (QNX 8.0 boots, htop lists
# live processes). The mkifs step needs an activated QNX SDP licence;
# without one, mkifs exits 129 ("license check failed"). See
# docs/BUILD.md section 3.
#
# Required environment:
#   QNX_HOST    SDP host directory (mkifs lives under usr/bin)
#   QNX_TARGET  SDP target directory
#   HTOP_BIN    built QNX htop binary (build-qnx/htop from the build)
#
# Never put a QNX licence key, password, or activation data in this
# script or anywhere else in this repository.

set -eu

missing=0
for var in QNX_HOST QNX_TARGET HTOP_BIN; do
    eval "value=\${$var:-}"
    if [ -z "$value" ]; then
        echo "error: $var is not set" >&2
        missing=1
    fi
done
if [ "$missing" -ne 0 ]; then
    exit 1
fi
if [ ! -f "$HTOP_BIN" ]; then
    echo "error: HTOP_BIN=$HTOP_BIN is not a file" >&2
    exit 1
fi

cd "$(dirname "$0")"
sed -e "s|@HTOP_BIN@|$HTOP_BIN|g" \
    -e "s|@QNX_TARGET@|$QNX_TARGET|g" \
    qemu-proof.build > qemu-proof.rendered.build

"$QNX_HOST/usr/bin/mkifs" -v qemu-proof.rendered.build qemu-proof.ifs

exec qemu-system-x86_64 \
    -machine pc -cpu max -smp 1 -m 256 \
    -display none -nographic \
    -kernel qemu-proof.ifs \
    -serial mon:stdio
