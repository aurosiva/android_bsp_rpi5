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
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_CMDLINE := console=ttyAMA10,115200 kgdboc=ttyAMA10,115200 root=/dev/mmcblk0p2 rootfstype=ext4 elevator=deadline rootwait
BOARD_MKBOOTIMG_ARGS := --kernel_offset 0x00080000 --ramdisk_offset 0x02000000 --tags_offset 0x01f00000

# Partitions
BOARD_BOOTIMAGE_PARTITION_SIZE := 134217728      # 128MB
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 3221225472   # 3GB  
BOARD_USERDATAIMAGE_PARTITION_SIZE := 8589934592 # 8GB
BOARD_CACHEIMAGE_PARTITION_SIZE := 268435456     # 256MB
BOARD_VENDORIMAGE_PARTITION_SIZE := 268435456    # 256MB

BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4

TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := false

# Recovery
TARGET_RECOVERY_FSTAB := device/raspberrypi/rpi5/recovery/recovery.fstab
BOARD_HAS_NO_SELECT_BUTTON := true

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
