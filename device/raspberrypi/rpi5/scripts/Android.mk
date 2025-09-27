# Copyright (C) 2024 The Android Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");

LOCAL_PATH := $(call my-dir)

# Deploy device tree overlays for Pi bootloader integration
include $(CLEAR_VARS)
LOCAL_MODULE := deploy_rpi5_overlays
LOCAL_MODULE_CLASS := EXECUTABLES
LOCAL_SRC_FILES := deploy_overlays.sh
LOCAL_MODULE_PATH := $(TARGET_OUT_EXECUTABLES)
include $(BUILD_PREBUILT)

# Custom target to deploy overlays as part of build process
.PHONY: deploy-overlays
deploy-overlays: $(LOCAL_INSTALLED_MODULE)
	@echo "=== Deploying RPI5 Device Tree Overlays ==="
	$(LOCAL_INSTALLED_MODULE)

# Add overlay deployment to droidcore target
droidcore: deploy-overlays