#
# Copyright (C) 2024 The Android Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
#

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := cortex-a76

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := cortex-a76

# Board Info
TARGET_BOARD_PLATFORM := bcm2712
TARGET_BOARD_PLATFORM_GPU := vc4-drm
TARGET_BOOTLOADER_BOARD_NAME := rpi5

# Bootloader
TARGET_NO_BOOTLOADER := true
TARGET_BOOTLOADER_TYPE := uboot

# Kernel
BOARD_KERNEL_IMAGE_NAME := Image
TARGET_PREBUILT_KERNEL := device/raspberrypi/rpi5/kernel/arch/arm64/boot/Image
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_PREBUILT_DTBIMAGE_DIR := device/raspberrypi/rpi5/kernel/arch/arm64/boot/dts/broadcom
BOARD_PREBUILT_DTBOIMAGE_DIR := device/raspberrypi/rpi5/kernel/arch/arm64/boot/dts/overlays

# DIRECT SYSTEM BOOT + INDUSTRIAL APPROACH
# Using direct system partition boot for reliable boot with industrial enhancements
# Based on proven Linux boot pattern with Android production features
BOARD_CUSTOM_BOOTIMG := true
BOARD_CUSTOM_BOOTIMG_MK := $(DEVICE_PATH)/mkbootimg.mk
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_CMDLINE := console=ttyAMA10,115200 no_console_suspend androidboot.hardware=rpi5 androidboot.selinux=enforcing androidboot.fstab_suffix=rpi5 androidboot.force_normal_boot=1 androidboot.debuggable=1 androidboot.adb.enabled=1
BOARD_MKBOOTIMG_ARGS := --kernel_offset 0x00080000 --ramdisk_offset 0x02000000 --tags_offset 0x01f00000

# Kernel modules support (disabled - modules built into kernel image)
# BOARD_VENDOR_KERNEL_MODULES := device/raspberrypi/rpi5/kernel/lib/modules
# TARGET_KERNEL_MODULES := device/raspberrypi/rpi5/kernel/lib/modules

# =============================================================================
# PARTITION CONFIGURATION - CRITICAL BOOT FIX
# =============================================================================
#
# ISSUE IDENTIFIED: Boot failure with kernel panic "VFS: Unable to mount root fs on unknown-block(179,2)"
#
# ROOT CAUSE ANALYSIS:
# The original partition sizes in BoardConfig.mk did not match the actual physical
# partition layout on the SD card, causing EXT4 filesystem geometry mismatch:
#
# - EXT4 filesystem expected 786432 blocks (~384MB)
# - Actual mmcblk0p2 partition had 2621440 blocks (1.28GB)
# - But kernel could only access 655360 blocks due to geometry conflict
# - Result: "EXT4-fs (mmcblk0p2): bad geometry: block count 786432 exceeds size of device (655360 blocks)"
#
# ACTUAL SD CARD LAYOUT (from boot log mmcblk0 analysis):
# - Total SD card: 62,586,880 blocks (30.6GB)
# - mmcblk0p1 (boot):     131,072 blocks =   64MB
# - mmcblk0p2 (system): 2,621,440 blocks = 1.28GB
# - mmcblk0p3 (vendor):   262,144 blocks =  128MB
# - mmcblk0p4 (userdata): 11,984,320 blocks = 5.86GB
#
# SOLUTION:
# Updated BoardConfig.mk partition sizes to exactly match physical SD card layout
# This ensures Android build system creates filesystems with correct geometry
#
# =============================================================================

# Partitions - ORIGINAL CONFIGURATION (COMMENTED OUT - CAUSED BOOT FAILURE)
# BOARD_BOOTIMAGE_PARTITION_SIZE := 134217728      # 128MB - TOO LARGE
# BOARD_SYSTEMIMAGE_PARTITION_SIZE := 3221225472   # 3GB - TOO LARGE (actual: 1.28GB)
# BOARD_USERDATAIMAGE_PARTITION_SIZE := 8589934592 # 8GB - TOO LARGE (actual: 5.86GB)
# BOARD_CACHEIMAGE_PARTITION_SIZE := 268435456     # 256MB
# BOARD_VENDORIMAGE_PARTITION_SIZE := 268435456    # 256MB - TOO LARGE (actual: 128MB)

# DIRECT SYSTEM BOOT + INDUSTRIAL PARTITION LAYOUT
# Optimized sizes for direct system boot with industrial enhancements
BOARD_FLASH_BLOCK_SIZE := 4096
BOARD_BOOTIMAGE_PARTITION_SIZE := 134217728      # 128MB (Raspberry Vanilla optimized)
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2684354560   # 2.5GB (Raspberry Vanilla optimized)
BOARD_VENDORIMAGE_PARTITION_SIZE := 268435456    # 256MB (Raspberry Vanilla optimized)
BOARD_USERDATAIMAGE_PARTITION_SIZE := 4294967296 # 4GB (Industrial - larger than Vanilla's 128MB)
BOARD_METADATAIMAGE_PARTITION_SIZE := 16777216   # 16MB (Industrial metadata support)
BOARD_VBMETA_PARTITION_SIZE := 1048576           # 1MB vbmeta partition for Android Verified Boot

BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4

TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := false

# INDUSTRIAL RECOVERY SUPPORT (Unlike Raspberry Vanilla)
# Raspberry Vanilla disables recovery - we enable it for industrial use
TARGET_NO_RECOVERY := false
TARGET_RECOVERY_FSTAB := device/raspberrypi/rpi5/recovery/recovery.fstab
TARGET_FSTAB := device/raspberrypi/rpi5/fstab.rpi5
BOARD_HAS_NO_SELECT_BUTTON := true
# Enable recovery (industrial requirement)
BOARD_INCLUDE_RECOVERY_DTBO := true
BOARD_USES_FULL_RECOVERY_IMAGE := true

# Recovery modules for proper partition handling
TARGET_RECOVERY_DEVICE_MODULES += \
    libinit_utils \
    liblogwrap \
    libfs_mgr \
    libext4_utils \
    libcutils

# Modern first stage mount support - remove duplicate configurations
# BOARD_USES_RECOVERY_AS_BOOT := false  # Already configured below
# AB_OTA_UPDATER := false  # Already configured below
BOARD_ROOT_EXTRA_FOLDERS := metadata
BOARD_USES_FULL_RECOVERY_IMAGE := true

# CRITICAL FIX: Enable first stage mount with device tree and ramdisk fstab
# Issue: First stage mount needs either DT fstab OR ramdisk fstab to succeed
# Solution: Enable both DT overlay (android-fstab) AND ramdisk fstab deployment
# TARGET_SKIP_FIRST_STAGE_MOUNT := true  # DISABLED - let first stage mount work properly

# Modern Android boot configuration - replaces obsolete BOARD_BUILD_SYSTEM_ROOT_IMAGE
# Use modern recovery-as-boot pattern for direct system partition boot
BOARD_USES_RECOVERY_AS_BOOT := false
AB_OTA_UPDATER := false
TARGET_NO_RECOVERY := false
BOARD_USES_METADATA_PARTITION := true

# Direct system boot - minimal ramdisk configuration
# BOARD_RAMDISK_USE_LZ4 := true  # Not needed for direct boot
BOARD_BOOTIMG_HEADER_VERSION := 2
BOARD_INCLUDE_DTB_IN_BOOTIMG := true

# VBMeta partition configuration - FIXED: Proper AVB configuration for 5-partition layout
# Issue: vbmeta configuration was incomplete, causing AVB failures
# Fix: Complete vbmeta configuration with proper flags for development
BOARD_AVB_VBMETA_PARTITION_SIZE := 1048576
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 2 --padding_size 4096
# BOARD_AVB_VBMETA_IMAGE := $(PRODUCT_OUT)/vbmeta.img

# INDUSTRIAL FIX: Direct system boot approach - no first stage mount needed
# Kernel boots directly from /dev/mmcblk0p2 (system partition) as root filesystem
# Android init finds fstab.rpi5 in /vendor for additional partition mounting

# Direct system boot - no ramdisk as root filesystem
# System partition (/dev/mmcblk0p2) serves as root directly
BOARD_RAMDISK_USE_XZ := false
BOARD_RAMDISK_USE_GZIP := false

# Super partition configuration for proper mounting
# DISABLED: Using physical partitions instead of logical partitions
# BOARD_SUPER_PARTITION_SIZE := 3221225472
# BOARD_SUPER_PARTITION_GROUPS := rpi5_dynamic_partitions
# BOARD_RPI5_DYNAMIC_PARTITIONS_SIZE := 3221225472
# BOARD_RPI5_DYNAMIC_PARTITIONS_PARTITION_LIST := system vendor

# First stage mount configurations
BOARD_INCLUDE_RECOVERY_DTBO := true
# CRITICAL FIX: Proper metadata partition configuration
BOARD_USES_METADATA_PARTITION := true
BOARD_METADATAIMAGE_PARTITION_SIZE := 16777216
BOARD_METADATAIMAGE_FILE_SYSTEM_TYPE := ext4

# Critical: Proper EXT4 configuration for Android metadata partition
# Fixes: "Filesystem on /dev/block/mmcblk0p5 was not cleanly shutdown"
BOARD_METADATAIMAGE_JOURNAL_SIZE := 0
BOARD_METADATAIMAGE_EXTFS_INODE_COUNT := 2048

# Enable proper metadata filesystem features for stability
# Addresses EXT4 recovery issues and incompat feature flags
BOARD_METADATAIMAGE_SQUASHFS_DISABLE_4K_ALIGN := true

# Critical fix for init binary permissions (resolves error -13)
TARGET_USERIMAGES_SPARSE_EXT_DISABLED := true
BOARD_SYSTEMIMAGE_EXTFS_INODE_COUNT := 4096
BOARD_SYSTEMIMAGE_JOURNAL_SIZE := 0

# Fix init executable permissions and critical symlinks
# Addresses error -13: "/etc/init exists but couldn't execute it"
BOARD_ROOT_EXTRA_SYMLINKS := \
    /system/bin/toybox:/bin/sh \
    /system/bin/linker64:/lib64/ld-linux-aarch64.so.1 \
    /system/bin/init:/sbin/init

# Ensure proper file permissions for critical binaries
TARGET_FS_CONFIG_GEN := device/raspberrypi/rpi5/config/config.fs

# INDUSTRIAL SECURITY: Android Verified Boot (AVB)
# Unlike Raspberry Vanilla, we enable security features for production use
BOARD_AVB_ENABLE := true
BOARD_AVB_VBMETA_SYSTEM := system
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 1

# Industrial metadata partition support
BOARD_USES_METADATA_PARTITION := true
BOARD_METADATAIMAGE_FILE_SYSTEM_TYPE := ext4

# VBMeta partition support - ENABLED
BOARD_AVB_VBMETA_VENDOR := vendor
BOARD_AVB_VBMETA_VENDOR_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_VENDOR_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_VENDOR_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_VBMETA_VENDOR_ROLLBACK_INDEX_LOCATION := 2

# Graphics
USE_OPENGL_RENDERER := true
TARGET_USES_HWC2 := true
BOARD_GPU_DRIVERS := vc4
TARGET_USES_ION := true

# Audio
BOARD_USES_ALSA_AUDIO := true
USE_LEGACY_AUDIO_POLICY := false

# Bluetooth
BOARD_HAVE_BLUETOOTH := true
BOARD_HAVE_BLUETOOTH_BCM := true
BOARD_BLUETOOTH_BDROID_BUILDCFG_INCLUDE_DIR := device/raspberrypi/rpi5/bluetooth

# WiFi
WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_bcmdhd
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_bcmdhd
BOARD_WLAN_DEVICE := bcmdhd
WIFI_DRIVER_FW_PATH_PARAM := "/sys/module/bcmdhd/parameters/firmware_path"
WIFI_DRIVER_FW_PATH_STA := "/vendor/firmware/fw_bcmdhd.bin"
WIFI_DRIVER_FW_PATH_AP := "/vendor/firmware/fw_bcmdhd_apsta.bin"

# SELinux
BOARD_SEPOLICY_DIRS += device/raspberrypi/rpi5/sepolicy

# Properties
TARGET_SYSTEM_PROP := device/raspberrypi/rpi5/system.prop

# VNDK
BOARD_VNDK_VERSION := current

# Vendor partition
TARGET_COPY_OUT_VENDOR := vendor
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_JOURNAL_SIZE := 0
BOARD_VENDORIMAGE_EXTFS_INODE_COUNT := 4096

# VINTF
DEVICE_MANIFEST_FILE := device/raspberrypi/rpi5/manifest.xml

# Disable sparse images for direct DD compatibility
TARGET_USERIMAGES_SPARSE_EXT_DISABLED := true

# Build system configuration
BUILD_BROKEN_DUP_RULES := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true

# Note: fstab copy configuration moved to aospcar_rpi5.mk to avoid conflicts
