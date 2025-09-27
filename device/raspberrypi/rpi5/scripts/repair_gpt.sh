#!/bin/bash
#
# Industrial GPT Repair Script for Raspberry Pi 5 Android
# Addresses critical GPT corruption identified in boot logs
#
# CRITICAL ISSUE FIXED:
# Boot log error: "GPT:29999999 != 125173759"
# Root cause: Secondary GPT header misaligned, causing boot instability
#
# USAGE: Run this script BEFORE first Android boot or during maintenance
# NOT to be run during Android boot process
#

set -euo pipefail

# Configuration
DEVICE="${1:-/dev/mmcblk0}"
BACKUP_DIR="/tmp/gpt_backup_$(date +%Y%m%d_%H%M%S)"
LOG_FILE="/tmp/gpt_repair.log"

# Logging function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

# Error handling
error_exit() {
    log "ERROR: $1"
    exit 1
}

# Validation function
validate_device() {
    if [ ! -b "$DEVICE" ]; then
        error_exit "Device $DEVICE not found or not a block device"
    fi

    if [ ! -w "$DEVICE" ]; then
        error_exit "No write permission for device $DEVICE (run as root?)"
    fi
}

# Check required tools
check_tools() {
    for tool in sgdisk blockdev; do
        if ! command -v "$tool" >/dev/null 2>&1; then
            error_exit "Required tool '$tool' not found. Install gdisk package."
        fi
    done
}

# Main repair function
main() {
    log "=== Raspberry Pi 5 Android GPT Repair Tool ==="
    log "Target device: $DEVICE"
    log "Log file: $LOG_FILE"

    # Safety checks
    validate_device
    check_tools

    # Create backup directory
    mkdir -p "$BACKUP_DIR"
    log "Backup directory: $BACKUP_DIR"

    # 1. Create backup
    log "Creating backup of current partition table..."
    if ! sgdisk --backup="$BACKUP_DIR/gpt_backup.sgdisk" "$DEVICE"; then
        error_exit "Failed to create GPT backup"
    fi

    if ! dd if="$DEVICE" of="$BACKUP_DIR/mbr_backup.bin" bs=512 count=1 2>/dev/null; then
        error_exit "Failed to create MBR backup"
    fi

    log "Backup completed successfully"

    # 2. Analyze current state
    log "Analyzing current partition structure..."
    DISK_SECTORS=$(blockdev --getsz "$DEVICE")
    DISK_SIZE_GB=$((DISK_SECTORS * 512 / 1024 / 1024 / 1024))
    SECONDARY_GPT_SECTOR=$((DISK_SECTORS - 1))

    log "Disk sectors: $DISK_SECTORS"
    log "Disk size: ${DISK_SIZE_GB}GB"
    log "Secondary GPT should be at sector: $SECONDARY_GPT_SECTOR"

    # 3. Verify GPT state
    log "Verifying GPT integrity..."
    if sgdisk --verify "$DEVICE" >/dev/null 2>&1; then
        log "GPT verification PASSED - no repair needed"
        return 0
    fi

    log "GPT verification FAILED - repair required"

    # 4. Attempt repair
    log "Attempting GPT repair..."
    if sgdisk --move-second-header "$DEVICE"; then
        log "Secondary GPT header moved successfully"
    else
        error_exit "Failed to move secondary GPT header"
    fi

    # 5. Verify repair
    log "Verifying repair..."
    if sgdisk --verify "$DEVICE"; then
        log "✓ GPT repair successful - verification passed"
    else
        error_exit "GPT repair failed - verification still failing"
    fi

    # 6. Final validation
    log "Final partition layout:"
    sgdisk --print "$DEVICE" | tee -a "$LOG_FILE"

    # 7. Force kernel to re-read partition table
    log "Forcing partition table re-read..."
    if command -v partprobe >/dev/null 2>&1; then
        partprobe "$DEVICE" 2>/dev/null || true
    fi

    if [ -f "/sys/block/$(basename "$DEVICE")/uevent" ]; then
        echo change > "/sys/block/$(basename "$DEVICE")/uevent" 2>/dev/null || true
    fi

    log "=== GPT Repair Completed Successfully ==="
    log "Backup location: $BACKUP_DIR"
    log ""
    log "NEXT STEPS:"
    log "1. Reboot system to test partition table fixes"
    log "2. Monitor Android boot for 'ReadFstabFromDt()' success"
    log "3. Verify all partitions mount correctly"
    log ""
    log "If problems persist, restore backup with:"
    log "sgdisk --load-backup=\"$BACKUP_DIR/gpt_backup.sgdisk\" \"$DEVICE\""
}

# Script entry point
if [ $# -eq 0 ]; then
    echo "Usage: $0 [device]"
    echo "Example: $0 /dev/mmcblk0"
    echo ""
    echo "WARNING: This script modifies partition tables!"
    echo "Ensure you have backups before proceeding."
    exit 1
fi

# Confirmation prompt
read -p "This will modify partition table on $DEVICE. Continue? [y/N] " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Operation cancelled."
    exit 0
fi

# Run main function
main "$@"