#
# Copyright (C) 2024 The Android Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
#

# Inherit from AOSP automotive base
$(call inherit-product, packages/services/Car/car_product/build/car.mk)

# Inherit from generic ARM64 configuration
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)

# Device specific configurations
PRODUCT_NAME := aospcar_rpi5
PRODUCT_DEVICE := rpi5
PRODUCT_BRAND := Android
PRODUCT_MODEL := AOSP Car on Raspberry Pi 5
PRODUCT_MANUFACTURER := raspberrypi

# Product characteristics
PRODUCT_CHARACTERISTICS := automotive

# System properties
PRODUCT_PROPERTY_OVERRIDES += \
    ro.sf.lcd_density=240 \
    ro.opengles.version=196610 \
    ro.hardware.gralloc=drm \
    ro.hardware.hwcomposer=drm

# Copy device specific files
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.bluetooth.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.bluetooth.xml \
    frameworks/native/data/etc/android.hardware.wifi.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.xml \
    frameworks/native/data/etc/android.hardware.usb.host.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.host.xml \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.accessory.xml

# Boot configuration files - FIXED: Deploy to boot partition
PRODUCT_COPY_FILES += \
    device/raspberrypi/rpi5/boot/config.txt:$(TARGET_COPY_OUT_SYSTEM)/boot/config.txt \
    device/raspberrypi/rpi5/boot/cmdline.txt:$(TARGET_COPY_OUT_SYSTEM)/boot/cmdline.txt \
    device/raspberrypi/rpi5/kernel/arch/arm64/boot/dts/overlays/android-fstab.dtbo:$(TARGET_COPY_OUT_SYSTEM)/boot/overlays/android-fstab.dtbo \
    device/raspberrypi/rpi5/kernel/arch/arm64/boot/dts/overlays/android-fstab.dtbo:root/boot/overlays/android-fstab.dtbo

# CRITICAL FIX: Deploy overlays to actual boot partition (mmcblk0p1)
# This ensures Pi bootloader can access the device tree overlay during early boot
PRODUCT_COPY_FILES += \
    device/raspberrypi/rpi5/boot/config.txt:boot/config.txt \
    device/raspberrypi/rpi5/boot/cmdline.txt:boot/cmdline.txt \
    device/raspberrypi/rpi5/kernel/arch/arm64/boot/dts/overlays/android-fstab.dtbo:boot/overlays/android-fstab.dtbo

# DIRECT SYSTEM BOOT + INDUSTRIAL APPROACH
# Removed complex device tree overlays following clean direct boot approach
# Standard Android hardware detection will handle device discovery without custom overlays
# This eliminates boot complexity and overlay loading issues

# RAMDISK BOOT + FSTAB APPROACH - CRITICAL FIX
# Android init needs fstab in ramdisk for first stage mount fallback
# Deploy fstab to all locations for comprehensive coverage
PRODUCT_COPY_FILES += \
    device/raspberrypi/rpi5/fstab.rpi5:$(TARGET_COPY_OUT_RAMDISK)/fstab.rpi5 \
    device/raspberrypi/rpi5/fstab.rpi5:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.rpi5 \
    device/raspberrypi/rpi5/fstab.rpi5:$(TARGET_COPY_OUT_SYSTEM)/etc/fstab.rpi5 \
    device/raspberrypi/rpi5/fstab.rpi5:root/fstab.rpi5

# DIRECT SYSTEM BOOT + INDUSTRIAL INIT CONFIGURATION
# Simplified init scripts for direct system boot (no first stage mount complexity)
# Init scripts deploy to system and vendor for direct access
PRODUCT_COPY_FILES += \
    device/raspberrypi/rpi5/init.rpi5.rc:$(TARGET_COPY_OUT_SYSTEM)/etc/init/init.rpi5.rc \
    device/raspberrypi/rpi5/init.rpi5.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.rpi5.rc \
    device/raspberrypi/rpi5/init.rpi5.usb.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.rpi5.usb.rc

# Critical init binary setup - ensure proper init execution
# Fix error -13: "/etc/init exists but couldn't execute it"
# Note: init binary is automatically included by Android build system

# Linker configuration - Fix missing linker config
PRODUCT_COPY_FILES += \
    device/raspberrypi/rpi5/linkerconfig/ld.config.txt:$(TARGET_COPY_OUT_RAMDISK)/linkerconfig/ld.config.txt \
    device/raspberrypi/rpi5/linkerconfig/ld.config.txt:$(TARGET_COPY_OUT_SYSTEM)/etc/linkerconfig/ld.config.txt \
    device/raspberrypi/rpi5/linkerconfig/ld.config.txt:root/linkerconfig/ld.config.txt

# Recovery configuration
PRODUCT_COPY_FILES += \
    device/raspberrypi/rpi5/init.recovery.rpi5.rc:recovery/root/init.recovery.rpi5.rc

# Device permissions configuration
PRODUCT_COPY_FILES += \
    device/raspberrypi/rpi5/ueventd.rpi5.rc:$(TARGET_COPY_OUT_VENDOR)/ueventd.rc \
    device/raspberrypi/rpi5/ueventd.rpi5.rc:root/ueventd.rpi5.rc

# WiFi Firmware files - using standard naming convention
PRODUCT_COPY_FILES += \
    device/raspberrypi/rpi5/firmware/brcm/brcmfmac43455-sdio.raspberrypi-5-model-b.bin:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/brcmfmac43455-sdio.raspberrypi-5-model-b.bin

# DIRECT SYSTEM BOOT + INDUSTRIAL PACKAGES
# Simplified package list - removed complex overlay packages
# Following direct boot clean approach with essential components only
PRODUCT_PACKAGES += \
    rpi5_kernel_image \
    rpi5_dtb_bcm2712_rpi_5_b

# Audio
PRODUCT_PACKAGES += \
    audio.primary.$(TARGET_BOARD_PLATFORM) \
    audio.r_submix.default \
    audio.usb.default

# Graphics
PRODUCT_PACKAGES += \
    gralloc.$(TARGET_BOARD_PLATFORM) \
    hwcomposer.$(TARGET_BOARD_PLATFORM) \
    libGLES_mesa

# WiFi
PRODUCT_PACKAGES += \
    hostapd \
    wpa_supplicant \
    wpa_supplicant.conf

# Bluetooth
PRODUCT_PACKAGES += \
    bluetooth.default \
    libbt-vendor

# Automotive specific packages
PRODUCT_PACKAGES += \
    CarSettings \
    CarLauncher \
    CarSystemUI \
    CarService

# ADB and USB packages
PRODUCT_HOST_PACKAGES += \
    adbd

# Critical system packages for proper boot
PRODUCT_HOST_PACKAGES += \
    linkerconfig

# DIRECT SYSTEM BOOT + INDUSTRIAL PACKAGES
# Simplified essential packages - no first stage mount dependencies
# Standard Android init handles additional mounting via direct system boot approach
PRODUCT_PACKAGES += \
    linker \
    linker64 \
    e2fsck \
    resize2fs \
    tune2fs \
    fsck.ext4 \
    mkfs.ext4 \
    toolbox \
    toybox

# Additional critical files for proper boot
# Note: fs_config moved to BoardConfig.mk to avoid path truncation

# Default properties for ADB
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    persist.sys.usb.config=adb \
    ro.adb.secure=0 \
    ro.debuggable=1

# PERMANENT SOLUTION PROPERTIES
# Standard Android fstab discovery using ro.hardware property
# This ensures init finds fstab.rpi5 in ramdisk and vendor
PRODUCT_PROPERTY_OVERRIDES += \
    ro.hardware=rpi5 \
    ro.boot.fstab_suffix=rpi5 \
    ro.boottime.init=true
