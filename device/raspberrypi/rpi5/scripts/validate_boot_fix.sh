#!/bin/bash
#
# Industrial Boot Fix Validation Script
# Validates that all components of the Android BSP boot fix are properly implemented
#
# Copyright (C) 2024 The Android Open Source Project

set -e

echo "=== Android BSP Boot Fix Validation ==="
echo "Validating industrial-grade boot solution implementation..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Validation results
TOTAL_CHECKS=0
PASSED_CHECKS=0
FAILED_CHECKS=0

# Function to perform validation check
validate_check() {
    local description="$1"
    local command="$2"
    local expected_result="$3"

    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    echo -n "  [$TOTAL_CHECKS] $description... "

    if eval "$command" >/dev/null 2>&1; then
        if [[ "$expected_result" == "pass" ]]; then
            echo -e "${GREEN}✓ PASS${NC}"
            PASSED_CHECKS=$((PASSED_CHECKS + 1))
        else
            echo -e "${RED}✗ FAIL${NC} (unexpected success)"
            FAILED_CHECKS=$((FAILED_CHECKS + 1))
        fi
    else
        if [[ "$expected_result" == "fail" ]]; then
            echo -e "${GREEN}✓ PASS${NC} (expected failure)"
            PASSED_CHECKS=$((PASSED_CHECKS + 1))
        else
            echo -e "${RED}✗ FAIL${NC}"
            FAILED_CHECKS=$((FAILED_CHECKS + 1))
        fi
    fi
}

echo ""
echo ">>> Validating Source Configuration Files..."

validate_check "fstab.rpi5 exists with first_stage_mount flags" \
    "grep -q 'first_stage_mount' device/raspberrypi/rpi5/fstab.rpi5" "pass"

validate_check "android-fstab.dts contains firmware/android structure" \
    "grep -A 5 'firmware' device/raspberrypi/rpi5/android-fstab.dts | grep -q 'android'" "pass"

validate_check "BoardConfig.mk has AVB enabled" \
    "grep -q 'BOARD_AVB_ENABLE := true' device/raspberrypi/rpi5/BoardConfig.mk" "pass"

validate_check "config.txt includes android-fstab overlay" \
    "grep -q 'dtoverlay=android-fstab' device/raspberrypi/rpi5/boot/config.txt" "pass"

echo ""
echo ">>> Validating Device Tree Overlays..."

validate_check "android-fstab.dtbo source file exists" \
    "test -f device/raspberrypi/rpi5/kernel/arch/arm64/boot/dts/overlays/android-fstab.dtbo" "pass"

validate_check "android-usb.dtbo source file exists" \
    "test -f device/raspberrypi/rpi5/kernel/arch/arm64/boot/dts/overlays/android-usb.dtbo" "pass"

validate_check "android-fstab.dtbo contains fstab structure" \
    "fdtdump device/raspberrypi/rpi5/kernel/arch/arm64/boot/dts/overlays/android-fstab.dtbo | grep -q fstab" "pass"

echo ""
echo ">>> Validating Build Output..."

validate_check "Build output system overlays directory exists" \
    "test -d out/target/product/rpi5/system/boot/overlays" "pass"

validate_check "android-fstab.dtbo deployed to system" \
    "test -f out/target/product/rpi5/system/boot/overlays/android-fstab.dtbo" "pass"

validate_check "android-fstab.dtbo deployed to root" \
    "test -f out/target/product/rpi5/root/boot/overlays/android-fstab.dtbo" "pass"

validate_check "First stage ramdisk contains fstab.rpi5" \
    "test -f out/target/product/rpi5/ramdisk/first_stage_ramdisk/fstab.rpi5" "pass"

echo ""
echo ">>> Validating Deployment Scripts..."

validate_check "Deployment script exists and is executable" \
    "test -x device/raspberrypi/rpi5/scripts/deploy_overlays.sh" "pass"

validate_check "Android.mk build integration exists" \
    "test -f device/raspberrypi/rpi5/scripts/Android.mk" "pass"

validate_check "Deployment script can validate overlays" \
    "device/raspberrypi/rpi5/scripts/deploy_overlays.sh | grep -q 'All critical overlays validated successfully'" "pass"

echo ""
echo ">>> Validating Kernel Command Line Configuration..."

validate_check "BoardConfig.mk includes enable_dt_fstab=1" \
    "grep -q 'androidboot.enable_dt_fstab=1' device/raspberrypi/rpi5/BoardConfig.mk" "pass"

validate_check "BoardConfig.mk includes fstab_root=/first_stage_ramdisk" \
    "grep -q 'androidboot.fstab_root=/first_stage_ramdisk' device/raspberrypi/rpi5/BoardConfig.mk" "pass"

validate_check "BoardConfig.mk includes init_fatal_reboot_target=recovery" \
    "grep -q 'androidboot.init_fatal_reboot_target=recovery' device/raspberrypi/rpi5/BoardConfig.mk" "pass"

echo ""
echo ">>> Validating Documentation..."

validate_check "Boot solution documentation exists" \
    "test -f device/raspberrypi/rpi5/ANDROID_BSP_BOOT_SOLUTION.md" "pass"

validate_check "Documentation contains troubleshooting section" \
    "grep -q 'Troubleshooting' device/raspberrypi/rpi5/ANDROID_BSP_BOOT_SOLUTION.md" "pass"

echo ""
echo "=== VALIDATION SUMMARY ==="
echo "Total Checks: $TOTAL_CHECKS"
echo -e "Passed: ${GREEN}$PASSED_CHECKS${NC}"
echo -e "Failed: ${RED}$FAILED_CHECKS${NC}"

if [[ $FAILED_CHECKS -eq 0 ]]; then
    echo ""
    echo -e "${GREEN}🎉 ALL VALIDATIONS PASSED!${NC}"
    echo "The industrial Android BSP boot solution is properly implemented."
    echo ""
    echo "Next steps:"
    echo "1. Rebuild the system: make -j\$(nproc)"
    echo "2. Flash system.img to SD card partition 2"
    echo "3. Deploy overlays to boot partition: scripts/deploy_overlays.sh /mnt/boot"
    echo "4. Boot the system and verify successful Android boot"
    echo ""
    exit 0
else
    echo ""
    echo -e "${RED}❌ VALIDATION FAILED!${NC}"
    echo "$FAILED_CHECKS validation checks failed."
    echo "Please review the failed checks above and correct the issues."
    echo ""
    exit 1
fi