#!/bin/bash
#
# Validation Script for Permanent Boot Solution
# Verifies that the permanent Android boot fix has been properly implemented
#
# Copyright (C) 2024 Raspberry Pi Android BSP Project
# SPDX-License-Identifier: Apache-2.0
#

set -e

DEVICE_DIR="device/raspberrypi/rpi5"
BUILD_TOP=$(pwd)
PRODUCT_OUT="out/target/product/rpi5"

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    local status=$1
    local message=$2
    if [ "$status" = "PASS" ]; then
        echo -e "${GREEN}✓ PASS${NC}: $message"
    elif [ "$status" = "FAIL" ]; then
        echo -e "${RED}✗ FAIL${NC}: $message"
        return 1
    elif [ "$status" = "WARN" ]; then
        echo -e "${YELLOW}⚠ WARN${NC}: $message"
    else
        echo -e "${BLUE}ℹ INFO${NC}: $message"
    fi
}

validate_fstab_content() {
    echo -e "\n${BLUE}=== FSTAB CONTENT VALIDATION ===${NC}"

    local fstab_file="$DEVICE_DIR/fstab.rpi5"

    if [ ! -f "$fstab_file" ]; then
        print_status "FAIL" "fstab.rpi5 not found at $fstab_file"
        return 1
    fi

    # Check for required partitions
    if grep -q "/dev/block/mmcblk0p2.*system" "$fstab_file"; then
        print_status "PASS" "System partition (/dev/block/mmcblk0p2) configured"
    else
        print_status "FAIL" "System partition not configured in fstab"
        return 1
    fi

    if grep -q "/dev/block/mmcblk0p3.*vendor" "$fstab_file"; then
        print_status "PASS" "Vendor partition (/dev/block/mmcblk0p3) configured"
    else
        print_status "FAIL" "Vendor partition not configured in fstab"
        return 1
    fi

    if grep -q "/dev/block/mmcblk0p4.*data" "$fstab_file"; then
        print_status "PASS" "Data partition (/dev/block/mmcblk0p4) configured"
    else
        print_status "FAIL" "Data partition not configured in fstab"
        return 1
    fi

    print_status "INFO" "fstab.rpi5 content validation complete"
}

validate_deployment_configuration() {
    echo -e "\n${BLUE}=== DEPLOYMENT CONFIGURATION VALIDATION ===${NC}"

    local makefile="$DEVICE_DIR/aospcar_rpi5.mk"

    # Check ramdisk deployment
    if grep -q "fstab.rpi5.*TARGET_COPY_OUT_RAMDISK" "$makefile"; then
        print_status "PASS" "fstab.rpi5 configured for ramdisk deployment"
    else
        print_status "FAIL" "fstab.rpi5 not configured for ramdisk deployment"
        return 1
    fi

    # Check vendor deployment
    if grep -q "fstab.rpi5.*TARGET_COPY_OUT_VENDOR" "$makefile"; then
        print_status "PASS" "fstab.rpi5 configured for vendor deployment"
    else
        print_status "FAIL" "fstab.rpi5 not configured for vendor deployment"
        return 1
    fi

    # Check root deployment
    if grep -q "fstab.rpi5:root/fstab.rpi5" "$makefile"; then
        print_status "PASS" "fstab.rpi5 configured for root deployment"
    else
        print_status "WARN" "fstab.rpi5 not configured for root deployment (may be optional)"
    fi
}

validate_properties() {
    echo -e "\n${BLUE}=== PROPERTY CONFIGURATION VALIDATION ===${NC}"

    local makefile="$DEVICE_DIR/aospcar_rpi5.mk"

    # Check ro.hardware property
    if grep -q "ro.hardware=rpi5" "$makefile"; then
        print_status "PASS" "ro.hardware property set to rpi5"
    else
        print_status "FAIL" "ro.hardware property not set correctly"
        return 1
    fi

    # Check ro.boot.fstab_suffix property
    if grep -q "ro.boot.fstab_suffix=rpi5" "$makefile"; then
        print_status "PASS" "ro.boot.fstab_suffix property set to rpi5"
    else
        print_status "FAIL" "ro.boot.fstab_suffix property not set correctly"
        return 1
    fi
}

validate_config_txt() {
    echo -e "\n${BLUE}=== CONFIG.TXT VALIDATION ===${NC}"

    local config_file="$DEVICE_DIR/boot/config.txt"

    if [ ! -f "$config_file" ]; then
        print_status "FAIL" "config.txt not found at $config_file"
        return 1
    fi

    # Check that device tree overlay is disabled
    if grep -q "^dtoverlay=android-fstab" "$config_file"; then
        print_status "FAIL" "Device tree overlay still enabled (should be commented out)"
        return 1
    else
        print_status "PASS" "Device tree overlay properly disabled"
    fi

    # Check for comments indicating permanent solution
    if grep -q "PERMANENT SOLUTION\|file-based approach" "$config_file"; then
        print_status "PASS" "Config file updated with permanent solution comments"
    else
        print_status "WARN" "Config file may not have permanent solution documentation"
    fi
}

validate_build_output() {
    echo -e "\n${BLUE}=== BUILD OUTPUT VALIDATION ===${NC}"

    if [ ! -d "$PRODUCT_OUT" ]; then
        print_status "WARN" "Build output directory not found - please run build first"
        return 0
    fi

    # Check ramdisk fstab deployment
    local ramdisk_img="$PRODUCT_OUT/ramdisk.img"
    if [ -f "$ramdisk_img" ]; then
        print_status "PASS" "ramdisk.img exists"

        # Extract and check ramdisk contents
        local temp_dir=$(mktemp -d)
        cd "$temp_dir"
        lz4 -d "$BUILD_TOP/$ramdisk_img" ramdisk.cpio 2>/dev/null
        cpio -idm < ramdisk.cpio 2>/dev/null

        if [ -f "fstab.rpi5" ]; then
            print_status "PASS" "fstab.rpi5 found in ramdisk"
        else
            print_status "FAIL" "fstab.rpi5 not found in ramdisk"
            cd "$BUILD_TOP"
            rm -rf "$temp_dir"
            return 1
        fi

        cd "$BUILD_TOP"
        rm -rf "$temp_dir"
    else
        print_status "WARN" "ramdisk.img not found - build may be incomplete"
    fi

    # Check for old overlay files (should not exist)
    if find "$PRODUCT_OUT" -name "android-fstab.dtbo" | grep -q .; then
        print_status "WARN" "Old android-fstab.dtbo files still present in build output"
    else
        print_status "PASS" "No old device tree overlay files in build output"
    fi
}

validate_boot_image() {
    echo -e "\n${BLUE}=== BOOT IMAGE VALIDATION ===${NC}"

    local boot_img="$PRODUCT_OUT/boot.img"
    if [ -f "$boot_img" ]; then
        print_status "PASS" "boot.img exists"

        local size=$(stat -c%s "$boot_img")
        if [ $size -gt 1000000 ]; then  # > 1MB
            print_status "PASS" "boot.img has reasonable size ($size bytes)"
        else
            print_status "FAIL" "boot.img size too small ($size bytes)"
            return 1
        fi
    else
        print_status "WARN" "boot.img not found - build may be incomplete"
    fi
}

# Main validation execution
echo -e "${BLUE}=========================================="
echo "Pi5 Android Boot - PERMANENT SOLUTION VALIDATION"
echo -e "==========================================${NC}"

TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

run_test() {
    local test_name=$1
    shift
    TOTAL_TESTS=$((TOTAL_TESTS + 1))

    if "$@"; then
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        FAILED_TESTS=$((FAILED_TESTS + 1))
        echo -e "${RED}Test '$test_name' FAILED${NC}"
    fi
}

# Run all validation tests
run_test "FSTAB Content" validate_fstab_content
run_test "Deployment Configuration" validate_deployment_configuration
run_test "Properties" validate_properties
run_test "Config.txt" validate_config_txt
run_test "Build Output" validate_build_output
run_test "Boot Image" validate_boot_image

# Summary
echo -e "\n${BLUE}=== VALIDATION SUMMARY ===${NC}"
echo -e "Total tests: $TOTAL_TESTS"
echo -e "${GREEN}Passed: $PASSED_TESTS${NC}"
if [ $FAILED_TESTS -gt 0 ]; then
    echo -e "${RED}Failed: $FAILED_TESTS${NC}"
    echo
    echo -e "${RED}❌ VALIDATION FAILED${NC}"
    echo "Please review the failed tests above and fix the issues."
    exit 1
else
    echo -e "${RED}Failed: $FAILED_TESTS${NC}"
    echo
    echo -e "${GREEN}✅ VALIDATION PASSED${NC}"
    echo "Permanent boot solution properly implemented!"
    echo
    echo "Next steps:"
    echo "1. Clean build: make clean && make -j\$(nproc)"
    echo "2. Flash image to SD card"
    echo "3. Boot and verify Android starts successfully"
fi