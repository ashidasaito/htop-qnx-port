#!/bin/sh
# build-qnx.sh - cross-compile patched upstream htop for QNX 8.0.
#
# Wrapper around the proven manual build that the patch adds to the
# upstream tree (qnx/build-qnx.sh). Verified 15 Dec 2026: clean build,
# zero warnings, reproducible BuildID. See docs/BUILD.md.
#
# Required environment:
#   QNX_HOST    SDP host directory,   e.g. /path/to/qnx/host/linux/x86_64
#   QNX_TARGET  SDP target directory, e.g. /path/to/qnx/target/qnx
#   HTOP_SRC    patched upstream htop checkout (default: ../htop)
#
# Never put a QNX licence key or activation data in this script.

set -eu

HTOP_SRC=${HTOP_SRC:-../htop}

missing=0
for var in QNX_HOST QNX_TARGET; do
    eval "value=\${$var:-}"
    if [ -z "$value" ]; then
        echo "error: $var is not set" >&2
        missing=1
    elif [ ! -d "$value" ]; then
        echo "error: $var=$value is not a directory" >&2
        missing=1
    fi
done
if [ "$missing" -ne 0 ]; then
    echo "Set QNX_HOST and QNX_TARGET to your QNX SDP 8.0 host/target dirs." >&2
    exit 1
fi
if [ ! -f "$HTOP_SRC/qnx/build-qnx.sh" ]; then
    echo "error: $HTOP_SRC/qnx/build-qnx.sh not found" >&2
    echo "Fetch upstream htop, check out 1a9a496, apply patches/ first." >&2
    exit 1
fi

cd "$HTOP_SRC"
sh qnx/build-qnx.sh
echo "Built: $HTOP_SRC/build-qnx/htop"
