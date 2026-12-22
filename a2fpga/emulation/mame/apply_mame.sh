#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PATCH_FILE="$SCRIPT_DIR/patches/mame-0.288-a2fpga.patch"
OVERLAY_DIR="$SCRIPT_DIR/overlay"

usage() {
    echo "Usage: $0 /path/to/mame"
    echo "Puts the A2FPGA card into a clean MAME 0.288 or 0.289 source tree."
}

if [[ $# -ne 1 ]]; then
    usage >&2
    exit 2
fi

MAME_DIR="$1"
if [[ ! -f "$MAME_DIR/makefile" ||
      ! -f "$MAME_DIR/src/devices/bus/a2bus/cards.cpp" ]]; then
    echo "Not a MAME source tree: $MAME_DIR" >&2
    exit 1
fi

if ! grep -q 'BARE_BUILD_VERSION "0.28[89]"' "$MAME_DIR/makefile"; then
    echo "This has been tried with MAME 0.288 and 0.289." >&2
    echo "Refusing to patch a different MAME version: $MAME_DIR" >&2
    exit 1
fi

if [[ -f "$MAME_DIR/src/osd/sdl3/ample.mm" ||
      -f "$MAME_DIR/src/osd/sdl/ample.mm" ]]; then
    MAME_FLAVOR="ample"
    echo "Detected Ample's menu-enabled MAME fork."
else
    MAME_FLAVOR="official"
    echo "Detected official MAME."
fi

# The microcontroller's end of the mailbox, from the code it runs itself.
make -s -C "$SCRIPT_DIR/../../mcu" mame

while IFS= read -r source; do
    relative="${source#"$OVERLAY_DIR"/}"
    destination="$MAME_DIR/$relative"
    if [[ -e "$destination" ]] && ! cmp -s "$source" "$destination"; then
        echo "Refusing to overwrite a different file: $destination" >&2
        exit 1
    fi
done < <(find "$OVERLAY_DIR" -type f -print | sort)

if git -C "$MAME_DIR" apply --check "$PATCH_FILE" 2>/dev/null; then
    git -C "$MAME_DIR" apply "$PATCH_FILE"
elif git -C "$MAME_DIR" apply --reverse --check "$PATCH_FILE" 2>/dev/null; then
    echo "MAME registration patch is already applied."
else
    echo "The patch does not fit this MAME source." >&2
    exit 1
fi

while IFS= read -r source; do
    relative="${source#"$OVERLAY_DIR"/}"
    destination="$MAME_DIR/$relative"
    mkdir -p "$(dirname -- "$destination")"
    install -m 0644 "$source" "$destination"
    echo "Installed $relative"
done < <(find "$OVERLAY_DIR" -type f -print | sort)

echo "A2FPGA MAME integration installed."
if [[ "$MAME_FLAVOR" == "ample" ]]; then
    echo "Ample's native Speed and Special menus are preserved."
else
    echo "Note: official MAME lacks Ample's native Speed and Special menus."
    echo "Use ksherlock/mame branch ample-289-u2 for an Ample build."
fi
