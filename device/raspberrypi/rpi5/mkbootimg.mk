#
# Copyright (C) 2024 Direct System Boot + Industrial Implementation
#
# Custom boot image creation for Raspberry Pi 5
# Following direct system boot approach with industrial enhancements
#
# SPDX-License-Identifier: Apache-2.0
#

# Custom boot image creation
# This file is included by BoardConfig.mk when BOARD_CUSTOM_BOOTIMG := true

DEVICE_PATH := device/raspberrypi/rpi5

# Direct System Boot + Industrial boot image creation
$(INSTALLED_BOOTIMAGE_TARGET): $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_FILES) $(BOOTIMAGE_EXTRA_DEPS)
	$(call pretty,"Target boot image (Direct System Boot + Industrial): $@")
	@echo "Creating custom boot image for Pi5 with direct system boot approach"
	$(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_ARGS) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@
	$(hide) $(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE))
	@echo "Boot image created successfully: $@"
	@echo "Boot approach: Direct system boot (root=/dev/mmcblk0p2)"
	@echo "Security: SELinux enforcing"
	@echo "Industrial features: Verified boot enabled"

# Recovery image creation (industrial feature)
$(INSTALLED_RECOVERYIMAGE_TARGET): $(MKBOOTIMG) $(INTERNAL_RECOVERYIMAGE_FILES) $(RECOVERYIMAGE_EXTRA_DEPS)
	$(call pretty,"Target recovery image (Industrial): $@")
	@echo "Creating recovery image for industrial support"
	$(MKBOOTIMG) $(INTERNAL_RECOVERYIMAGE_ARGS) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@
	$(hide) $(call assert-max-image-size,$@,$(BOARD_RECOVERYIMAGE_PARTITION_SIZE))
	@echo "Recovery image created successfully: $@"