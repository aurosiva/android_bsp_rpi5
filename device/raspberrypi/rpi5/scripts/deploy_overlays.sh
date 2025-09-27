#!/bin/bash
#
# Industrial-Grade Device Tree Overlay Deployment Script
# Ensures critical Android overlays are deployed to Pi boot partition
#
# Copyright (C) 2024 The Android Open Source Project
# Licensed under the Apache License, Version 2.0

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEVICE_DIR="$(dirname "$SCRIPT_DIR")"
OVERLAY_SRC_DIR="$DEVICE_DIR/kernel/arch/arm64/boot/dts/overlays"
BUILD_OUTPUT_DIR="${ANDROID_PRODUCT_OUT:-out/target/product/rpi5}"

echo "=== Industrial Android BSP Overlay Deployment ==="
echo "Device Directory: $DEVICE_DIR"
echo "Overlay Source: $OVERLAY_SRC_DIR"
echo "Build Output: $BUILD_OUTPUT_DIR"

# Critical Android overlays that must be deployed
CRITICAL_OVERLAYS=(
    "android-fstab.dtbo"
    "android-usb.dtbo"
    "android-i2c-sensor.dtbo"
    "android-nvme.dtbo"
    "android-sdcard.dtbo"
)

# Function to validate overlay files exist
validate_overlays() {
    echo ">>> Validating overlay source files..."
    local missing=0
    for overlay in "${CRITICAL_OVERLAYS[@]}"; do
        if [[ -f "$OVERLAY_SRC_DIR/$overlay" ]]; then
            echo "✓ $overlay found"
        else
            echo "✗ CRITICAL: $overlay missing from $OVERLAY_SRC_DIR"
            missing=$((missing + 1))
        fi
    done

    if [[ $missing -gt 0 ]]; then
        echo "ERROR: $missing critical overlays are missing!"
        echo "Please build the kernel modules first: make dtbs"
        return 1
    fi

    echo ">>> All critical overlays validated successfully"
    return 0
}

# Function to deploy overlays to build output
deploy_to_build_output() {
    echo ">>> Deploying overlays to build output directories..."

    # Create overlay directories in build output
    mkdir -p "$BUILD_OUTPUT_DIR/system/boot/overlays"
    mkdir -p "$BUILD_OUTPUT_DIR/root/boot/overlays"

    for overlay in "${CRITICAL_OVERLAYS[@]}"; do
        echo "Deploying $overlay..."

        # Copy to system partition overlay directory
        cp "$OVERLAY_SRC_DIR/$overlay" "$BUILD_OUTPUT_DIR/system/boot/overlays/"

        # Copy to root overlay directory
        cp "$OVERLAY_SRC_DIR/$overlay" "$BUILD_OUTPUT_DIR/root/boot/overlays/"

        echo "✓ $overlay deployed to build output"
    done

    echo ">>> Build output deployment completed"
}

# Function to deploy overlays to SD card boot partition (if mounted)
deploy_to_sd_card() {
    local boot_mount_point="$1"

    if [[ -z "$boot_mount_point" ]]; then
        echo ">>> Skipping SD card deployment (no mount point specified)"
        echo ">>> To deploy to SD card, run: $0 /path/to/boot/partition"
        return 0
    fi

    if [[ ! -d "$boot_mount_point" ]]; then
        echo ">>> Skipping SD card deployment (mount point $boot_mount_point not found)"
        return 0
    fi

    echo ">>> Deploying overlays to SD card boot partition: $boot_mount_point"

    # Create overlays directory on boot partition
    mkdir -p "$boot_mount_point/overlays"

    for overlay in "${CRITICAL_OVERLAYS[@]}"; do
        echo "Deploying $overlay to SD card..."
        cp "$OVERLAY_SRC_DIR/$overlay" "$boot_mount_point/overlays/"
        echo "✓ $overlay deployed to SD card"
    done

    # Verify config.txt has overlay references
    if [[ -f "$boot_mount_point/config.txt" ]]; then
        echo ">>> Verifying config.txt overlay references..."
        for overlay in "${CRITICAL_OVERLAYS[@]}"; do
            overlay_name="${overlay%.dtbo}"
            if grep -q "dtoverlay=$overlay_name" "$boot_mount_point/config.txt"; then
                echo "✓ $overlay_name referenced in config.txt"
            else
                echo "⚠ WARNING: $overlay_name not referenced in config.txt"
                echo "  Add this line to config.txt: dtoverlay=$overlay_name"
            fi
        done
    fi

    echo ">>> SD card deployment completed"
}

# Function to create deployment summary
create_deployment_summary() {
    echo ""
    echo "=== DEPLOYMENT SUMMARY ==="
    echo "Critical overlays deployed:"
    for overlay in "${CRITICAL_OVERLAYS[@]}"; do
        echo "  • $overlay"
    done

    echo ""
    echo "Deployment locations:"
    echo "  • Build output: $BUILD_OUTPUT_DIR/system/boot/overlays/"
    echo "  • Build output: $BUILD_OUTPUT_DIR/root/boot/overlays/"

    if [[ -n "$1" && -d "$1" ]]; then
        echo "  • SD card: $1/overlays/"
    fi

    echo ""
    echo "Next steps:"
    echo "1. Flash the updated system.img to SD card partition 2"
    echo "2. Ensure boot partition (mmcblk0p1) has overlays directory"
    echo "3. Verify config.txt references all required overlays"
    echo "4. Boot system and check for successful DT fstab loading"
    echo ""
}

# Main deployment workflow
main() {
    echo "Starting industrial overlay deployment..."

    # Validate source overlays exist
    if ! validate_overlays; then
        exit 1
    fi

    # Deploy to build output directories
    deploy_to_build_output

    # Deploy to SD card if mount point provided
    deploy_to_sd_card "$1"

    # Create summary
    create_deployment_summary "$1"

    echo "=== DEPLOYMENT COMPLETED SUCCESSFULLY ==="
}

# Execute main function with all arguments
main "$@"