#!/bin/bash
cd "$KERNEL_DIR"

echo "-- Exporting device patches..."
# 4.14 kernels के लिए LTO fixup (TheSillyOk द्वारा, Perf Neon द्वारा प्रमाणित)
LTO_PATCH="https://github.com/TheSillyOk/kernel_ls_patches/raw/refs/heads/master/fix_lto.patch"

# Qualcomm drivers में enum cast fix (sweet के समान, SM8150 पर भी लागू)
QCA_ENUM_PATCH="https://github.com/riarumoda/android_kernel_xiaomi_sm6150/commit/7cadc70cfaa62ddff85e7ce1ea9cfb868762e5fe.patch"

echo "-- Applying patches..."
apply_patches "$LTO_PATCH"
apply_patches "$QCA_ENUM_PATCH"

# Specific tweaks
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

# tune default configs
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
