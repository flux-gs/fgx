#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Usage: $0 /path/to/patched-mame [jobs]"
}

if [[ $# -lt 1 || $# -gt 2 ]]; then
    usage >&2
    exit 2
fi

MAME_DIR="$1"
if [[ ! -f "$MAME_DIR/src/devices/bus/a2bus/a2fpga.cpp" ]]; then
    echo "Run apply_mame.sh before building: $MAME_DIR" >&2
    exit 1
fi

if [[ $# -eq 2 ]]; then
    JOBS="$2"
elif [[ -n "${A2FPGA_MAME_JOBS:-}" ]]; then
    JOBS="$A2FPGA_MAME_JOBS"
elif command -v sysctl >/dev/null 2>&1; then
    JOBS="$(sysctl -n hw.logicalcpu 2>/dev/null || echo 4)"
else
    JOBS="$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)"
fi

MAME_MAKE_ARGS=(
    -j"$JOBS"
    SUBTARGET=a2fpga
    SOURCES=src/mame/apple/apple2gs.cpp
)

IS_AMPLE_MAME=0
if [[ "$(uname -s)" == "Darwin" &&
      ( -f "$MAME_DIR/src/osd/sdl3/ample.mm" ||
        -f "$MAME_DIR/src/osd/sdl/ample.mm" ) ]]; then
    IS_AMPLE_MAME=1
    # Keep objects compiled with AMPLE separate from an existing stock build.
    MAME_MAKE_ARGS+=(
        "BUILDDIR=${A2FPGA_MAME_BUILDDIR:-build-a2fpga-ample}"
    )
    if [[ -n "${ARCHOPTS:-}" ]]; then
        MAME_MAKE_ARGS+=("ARCHOPTS=$ARCHOPTS -DAMPLE")
    else
        MAME_MAKE_ARGS+=("ARCHOPTS=-DAMPLE")
    fi
fi

make -C "$MAME_DIR" "${MAME_MAKE_ARGS[@]}"

MAME_BIN="$MAME_DIR/a2fpga"
if [[ ! -x "$MAME_BIN" ]]; then
    echo "Build completed without the expected executable: $MAME_BIN" >&2
    exit 1
fi

"$MAME_BIN" apple2gs -sl3 a2fpga -listdevices |
    grep -F "A2FPGA IIgs Video and Sound Card" >/dev/null

if (( IS_AMPLE_MAME != 0 )); then
    strings "$MAME_BIN" | grep -Fx "buildSpeedMenu" >/dev/null
    strings "$MAME_BIN" | grep -Fx "buildSpecialMenu" >/dev/null
    echo "Verified Ample's native Speed and Special menus."
fi

echo "Built and verified $MAME_BIN"
