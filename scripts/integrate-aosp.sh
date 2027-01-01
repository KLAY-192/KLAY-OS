#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="${KLAY_AOSP_DIR:-$ROOT_DIR/.aosp}"

if [[ ! -f "$WORKSPACE/build/envsetup.sh" ]]; then
  echo "AOSP source not found at $WORKSPACE. Run scripts/bootstrap-aosp.sh first." >&2
  exit 1
fi

for product in emulator arm64; do
  SOURCE_PRODUCT="$ROOT_DIR/device/klay/$product"
  DEST_PRODUCT="$WORKSPACE/device/klay/$product"

  if [[ ! -f "$SOURCE_PRODUCT/AndroidProducts.mk" ]]; then
    echo "KLAY $product product registration is missing." >&2
    exit 1
  fi
  if [[ "$product" == "emulator" && ! -f "$SOURCE_PRODUCT/klay_x86_64.mk" ]]; then
    echo "KLAY x86_64 product definition is missing." >&2
    exit 1
  fi
  if [[ "$product" == "arm64" && ! -f "$SOURCE_PRODUCT/klay_arm64.mk" ]]; then
    echo "KLAY ARM64 product definition is missing." >&2
    exit 1
  fi

  mkdir -p "$DEST_PRODUCT"
  cp -a "$SOURCE_PRODUCT/." "$DEST_PRODUCT/"
  mkdir -p "$DEST_PRODUCT/bootanimation"
  python3 "$ROOT_DIR/scripts/generate-bootanimation.py" --output "$DEST_PRODUCT/bootanimation/bootanimation.zip"
done

# The first resource overlay is shared by both product targets and remains
# in its existing location until the overlay tree is moved into a common path.
WALLPAPER="$WORKSPACE/device/klay/emulator/overlay/frameworks/base/core/res/res/drawable-nodpi/default_wallpaper.png"
python3 "$ROOT_DIR/scripts/generate-wallpaper.py" --output "$WALLPAPER"

echo "Integrated KLAY products into AOSP source:"
echo "  $WORKSPACE/device/klay/emulator"
echo "  $WORKSPACE/device/klay/arm64"
echo "Lunch targets:"
echo "  klay_arm64-userdebug (generic ARM64 GSI system image; not universal phone firmware)"
echo "  klay_x86_64-userdebug (development emulator)"
