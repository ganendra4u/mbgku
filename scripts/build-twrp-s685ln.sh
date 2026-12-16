#!/usr/bin/env bash
# Build only vendor_boot for the itel S25, retaining stock boot/init_boot.
set -eo pipefail

: "${BUILD_ROOT:?BUILD_ROOT must be set}"
: "${ARTIFACT_DIR:?ARTIFACT_DIR must be set}"
DEVICE_REF="${DEVICE_REF:-recovery}"
mkdir -p "$BUILD_ROOT" "$ARTIFACT_DIR"
cd "$BUILD_ROOT"
export LC_ALL=C
export ALLOW_MISSING_DEPENDENCIES=true
export SOONG_UI_NINJA_ARGS='-j4'

repo init --depth=1 --no-clone-bundle \
    -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git \
    -b twrp-12.1 2>&1 | tee "$ARTIFACT_DIR/repo-init.log"

synced=false
for attempt in 1 2 3; do
    if repo sync -c -j4 --force-sync --no-clone-bundle --no-tags --fail-fast \
        2>&1 | tee "$ARTIFACT_DIR/repo-sync-$attempt.log"; then
        synced=true
        break
    fi
done
if [ "$synced" != true ]; then
    exit 1
fi

git clone --no-checkout --depth=1 \
    https://github.com/ganendra4u/android_device_itel_S685LN.git device/itel/S685LN
git -C device/itel/S685LN fetch --depth=1 origin "$DEVICE_REF"
git -C device/itel/S685LN checkout --detach FETCH_HEAD
git -C device/itel/S685LN rev-parse HEAD > "$ARTIFACT_DIR/source-revisions.txt"
repo manifest -r -o "$ARTIFACT_DIR/manifest.xml"
df -h .
free -h

source build/envsetup.sh
# lunch exports the selected product; a pipeline would discard those exports
# in a subshell and make the next command build the default aosp_arm product.
if lunch twrp_S685LN-eng > "$ARTIFACT_DIR/lunch.log" 2>&1; then
    cat "$ARTIFACT_DIR/lunch.log"
else
    cat "$ARTIFACT_DIR/lunch.log"
    exit 1
fi
if [ "$TARGET_PRODUCT" != twrp_S685LN ] || [ "$TARGET_BUILD_VARIANT" != eng ]; then
    echo "Unexpected build selection: $TARGET_PRODUCT-$TARGET_BUILD_VARIANT" >&2
    exit 1
fi
m vendorbootimage -j4 2>&1 | tee "$ARTIFACT_DIR/build.log"

image="$BUILD_ROOT/out/target/product/S685LN/vendor_boot.img"
test -s "$image"
python3 device/itel/S685LN/tools/validate_vendor_boot.py "$image" \
    2>&1 | tee "$ARTIFACT_DIR/validation.txt"
cp "$image" "$ARTIFACT_DIR/vendor_boot.img"
cd "$ARTIFACT_DIR"
sha256sum vendor_boot.img > SHA256SUMS
