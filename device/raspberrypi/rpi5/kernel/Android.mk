# Copyright (C) 2024 The Android Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");

LOCAL_PATH := $(call my-dir)

# Prebuilt kernel Image
include $(CLEAR_VARS)
LOCAL_MODULE := kernel
LOCAL_MODULE_CLASS := EXECUTABLES
LOCAL_MODULE_PATH := $(PRODUCT_OUT)
LOCAL_SRC_FILES := arch/arm64/boot/Image
include $(BUILD_PREBUILT)

# Prebuilt Device Tree Blobs
DTB_FILES := $(shell find $(LOCAL_PATH)/arch/arm64/boot/dts/broadcom -name "*.dtb" 2>/dev/null | sed 's|$(LOCAL_PATH)/||')
$(foreach dtb_file,$(DTB_FILES), \
  $(eval include $(CLEAR_VARS)) \
  $(eval LOCAL_MODULE := $(notdir $(basename $(dtb_file)))) \
  $(eval LOCAL_MODULE_CLASS := ETC) \
  $(eval LOCAL_MODULE_PATH := $(PRODUCT_OUT)) \
  $(eval LOCAL_SRC_FILES := $(dtb_file)) \
  $(eval include $(BUILD_PREBUILT)) \
)

# Prebuilt Device Tree Overlays
DTBO_FILES := $(shell find $(LOCAL_PATH)/arch/arm64/boot/dts/overlays -name "*.dtbo" 2>/dev/null | sed 's|$(LOCAL_PATH)/||')
$(foreach dtbo_file,$(DTBO_FILES), \
  $(eval include $(CLEAR_VARS)) \
  $(eval LOCAL_MODULE := $(notdir $(basename $(dtbo_file)))) \
  $(eval LOCAL_MODULE_CLASS := ETC) \
  $(eval LOCAL_MODULE_PATH := $(PRODUCT_OUT)) \
  $(eval LOCAL_SRC_FILES := $(dtbo_file)) \
  $(eval include $(BUILD_PREBUILT)) \
)