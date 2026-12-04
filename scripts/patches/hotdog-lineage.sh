#!/bin/bash
cd "$KERNEL_DIR"

echo "-- Exporting device patches..."
QCA_ENUM_PATCH="https://github.com/riarumoda/android_kernel_xiaomi_sm6150/commit/7cadc70cfaa62ddff85e7ce1ea9cfb868762e5fe.patch"

apply_safe_patch() {
    local patch_url="$1"
    local name=$(basename "$patch_url")
    echo "-- Checking patch: $name"
    if patch -p1 --dry-run --reverse --silent < <(curl -sL "$patch_url") >/dev/null 2>&1; then
        echo "   -> $name already applied, skipping"
    elif patch -p1 --dry-run --silent < <(curl -sL "$patch_url") >/dev/null 2>&1; then
        echo "   -> Applying $name"
        apply_patches "$patch_url" || { echo "-- ERROR: Failed to apply $name"; exit 1; }
    else
        echo "   -> $name cannot be applied and is not present, skipping"
    fi
}

echo "-- Applying patches..."
apply_safe_patch "$QCA_ENUM_PATCH"

echo "-- Fixing duplicate /dts-v1/ in 18821 dtsi files..."
cp -r arch/arm64/boot/dts/18821 /tmp/dts-backup 2>/dev/null || true
sed -i '/\/dts-v1\/;/d' arch/arm64/boot/dts/18821/*.dtsi

echo "-- Enabling EROFS support..."
echo "CONFIG_EROFS_FS=y" >> $FINAL_DEFCONFIG
echo "CONFIG_EROFS_FS_XATTR=y" >> $FINAL_DEFCONFIG
echo "CONFIG_EROFS_FS_POSIX_ACL=y" >> $FINAL_DEFCONFIG
echo "CONFIG_EROFS_FS_SECURITY=y" >> $FINAL_DEFCONFIG
echo "CONFIG_EROFS_FS_ZIP=y" >> $FINAL_DEFCONFIG

echo "-- Getting rid of the dirty flag..."
sed -i "s/printf '%s' -dirty/:/g" scripts/setlocalversion

echo "-- Disabling IKHeaders..."
sed -i 's/CONFIG_IKHEADERS=y/# CONFIG_IKHEADERS is not set/g' $FINAL_DEFCONFIG

echo "-- Tuning default configs..."
echo "CONFIG_LTO_CLANG=y" >> $FINAL_DEFCONFIG
echo "CONFIG_THINLTO=y" >> $FINAL_DEFCONFIG
echo "CONFIG_MODULE_REL_CRCS=y" >> $FINAL_DEFCONFIG
echo "CONFIG_SECURITY_SELINUX_DEVELOP=y" >> $FINAL_DEFCONFIG
echo "CONFIG_DM_CRYPT=y" >> $FINAL_DEFCONFIG
echo "CONFIG_DM_DEFAULT_KEY=y" >> $FINAL_DEFCONFIG
echo "CONFIG_DM_SNAPSHOT=y" >> $FINAL_DEFCONFIG
echo "CONFIG_DM_UEVENT=y" >> $FINAL_DEFCONFIG
echo "CONFIG_DM_VERITY=y" >> $FINAL_DEFCONFIG
echo "CONFIG_DM_VERITY_FEC=y" >> $FINAL_DEFCONFIG

cd ..
