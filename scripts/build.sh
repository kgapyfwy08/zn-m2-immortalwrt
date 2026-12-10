#!/usr/bin/env bash
# Reproducible official ImmortalWrt (master + Linux 6.18.67 LTS) build script for ZN M2 (qualcommax/ipq60xx)
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="${WORK_DIR:-$ROOT_DIR/build/immortalwrt}"
OUT_DIR="${OUT_DIR:-$ROOT_DIR/out}"

IMMORTALWRT_REPO="${IMMORTALWRT_REPO:-https://github.com/immortalwrt/immortalwrt.git}"
IMMORTALWRT_COMMIT="${IMMORTALWRT_COMMIT:-3fa0682adfb7909da58c5e5431b56f884b7575a0}"
JOBS="${JOBS:-$(nproc)}"

mkdir -p "$(dirname "$WORK_DIR")" "$OUT_DIR"

if [ ! -d "$WORK_DIR/.git" ]; then
    echo "==> Initializing ImmortalWrt repo ($IMMORTALWRT_COMMIT)..."
    mkdir -p "$WORK_DIR"
    git -C "$WORK_DIR" init
    git -C "$WORK_DIR" remote add origin "$IMMORTALWRT_REPO"
fi

echo "==> Checking out pinned ImmortalWrt commit $IMMORTALWRT_COMMIT..."
if ! git -C "$WORK_DIR" rev-parse --verify "${IMMORTALWRT_COMMIT}^{commit}" >/dev/null 2>&1; then
    git -C "$WORK_DIR" fetch --depth=1 origin "$IMMORTALWRT_COMMIT"
fi
git -C "$WORK_DIR" checkout -f "$IMMORTALWRT_COMMIT"
git -C "$WORK_DIR" clean -fd -e dl -e .ccache

echo "==> Applying ZN-M2 patches..."
for p in "$ROOT_DIR"/immortalwrt/patches/*.patch; do
    [ -f "$p" ] || continue
    echo "    applying $(basename "$p")"
    git -C "$WORK_DIR" apply "$p"
done

echo "==> Copying ZN-M2 overlay files..."
cp -a "$ROOT_DIR"/immortalwrt/overlay/. "$WORK_DIR/"

cd "$WORK_DIR"

echo "==> Updating and installing feeds..."
./scripts/feeds update -a
./scripts/feeds install -a

echo "==> Configuring zn_m2..."
cp "$ROOT_DIR/immortalwrt/defconfig" .config
rm -rf tmp
make defconfig

echo "==> Downloading sources..."
make download -j8

echo "==> Building ImmortalWrt firmware with $JOBS jobs..."
make -j"$JOBS" || make -j1 V=s

BIN_DIR="$WORK_DIR/bin/targets/qualcommax/ipq60xx"
cp "$BIN_DIR/immortalwrt-qualcommax-ipq60xx-zn_m2-squashfs-factory.ubi" \
   "$OUT_DIR/zn-m2-immortalwrt-squashfs-factory.ubi"
cp "$BIN_DIR/immortalwrt-qualcommax-ipq60xx-zn_m2-squashfs-sysupgrade.bin" \
   "$OUT_DIR/zn-m2-immortalwrt-squashfs-sysupgrade.bin"
cp "$BIN_DIR/immortalwrt-qualcommax-ipq60xx-zn_m2.manifest" \
   "$OUT_DIR/zn-m2-immortalwrt.manifest"

(
    cd "$OUT_DIR"
    sha256sum \
        zn-m2-immortalwrt-squashfs-factory.ubi \
        zn-m2-immortalwrt-squashfs-sysupgrade.bin \
        zn-m2-immortalwrt.manifest > SHA256SUMS
)

echo "==> Build complete! Outputs in $OUT_DIR:"
ls -lh "$OUT_DIR"
