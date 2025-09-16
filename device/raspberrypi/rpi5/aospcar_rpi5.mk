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
    frameworks/native/data/etc/android.hardware.usb.host.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.host.xml

# Kernel and Device Tree packages
PRODUCT_PACKAGES += \
    rpi5_kernel_image \
    rpi5_dtb_bcm2712_rpi_5_b \
    android_i2c_sensor_overlay \
    android_nvme_overlay \
    android_sdcard_overlay \
    android_usb_overlay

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