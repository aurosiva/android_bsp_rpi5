#!/bin/bash
# Raspberry Pi 5 Android BSP - Proper Partition Creation Script
# This script creates the correct GPT partition layout for any SD card size

set -e

if [ $# -eq 0 ]; then
    echo "Usage: $0 <device> (e.g., /dev/mmcblk0 or /dev/sda)"
    exit 1
fi

DEVICE="$1"

if [ ! -b "$DEVICE" ]; then
    echo "Error: $DEVICE is not a valid block device"
    exit 1
fi

echo "Creating proper Android GPT partition table for $DEVICE"
echo "WARNING: This will destroy all existing data on $DEVICE"
read -p "Continue? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "Aborted"
    exit 1
fi

# Get total disk size in sectors
TOTAL_SECTORS=$(blockdev --getsz "$DEVICE")
SECTOR_SIZE=512

echo "Total disk sectors: $TOTAL_SECTORS"
echo "Sector size: $SECTOR_SIZE bytes"

# Calculate partition sizes (in sectors)
BOOT_SIZE=131072       # 64MB  (FAT32 boot partition)
SYSTEM_SIZE=5242880    # 2.5GB (Android system)
VENDOR_SIZE=524288     # 256MB (Android vendor)
METADATA_SIZE=32768    # 16MB  (Android metadata)

# Calculate data partition (remaining space minus GPT overhead)
GPT_OVERHEAD=2048      # 1MB for GPT headers
AVAILABLE_SECTORS=$((TOTAL_SECTORS - GPT_OVERHEAD))
DATA_SIZE=$((AVAILABLE_SECTORS - BOOT_SIZE - SYSTEM_SIZE - VENDOR_SIZE - METADATA_SIZE))

echo "Partition layout:"
echo "  Boot:     $BOOT_SIZE sectors (64MB)"
echo "  System:   $SYSTEM_SIZE sectors (2.5GB)"
echo "  Vendor:   $VENDOR_SIZE sectors (256MB)"
echo "  Data:     $DATA_SIZE sectors (~$((DATA_SIZE * 512 / 1024 / 1024 / 1024))GB)"
echo "  Metadata: $METADATA_SIZE sectors (16MB)"

# Create new GPT partition table with proper geometry
sgdisk -Z "$DEVICE"  # Zap existing partition table
sgdisk -o "$DEVICE"  # Create new GPT

# Create partitions with proper alignment
sgdisk -n 1:2048:$((2048 + BOOT_SIZE - 1)) -t 1:0700 -c 1:"boot" "$DEVICE"

SYSTEM_START=$((2048 + BOOT_SIZE))
sgdisk -n 2:$SYSTEM_START:$((SYSTEM_START + SYSTEM_SIZE - 1)) -t 2:8300 -c 2:"system" "$DEVICE"

VENDOR_START=$((SYSTEM_START + SYSTEM_SIZE))
sgdisk -n 3:$VENDOR_START:$((VENDOR_START + VENDOR_SIZE - 1)) -t 3:8300 -c 3:"vendor" "$DEVICE"

DATA_START=$((VENDOR_START + VENDOR_SIZE))
sgdisk -n 4:$DATA_START:$((DATA_START + DATA_SIZE - 1)) -t 4:8300 -c 4:"userdata" "$DEVICE"

METADATA_START=$((DATA_START + DATA_SIZE))
sgdisk -n 5:$METADATA_START:$((METADATA_START + METADATA_SIZE - 1)) -t 5:8300 -c 5:"metadata" "$DEVICE"

# Verify partition table
sgdisk -v "$DEVICE"
sgdisk -p "$DEVICE"

echo "Partition table created successfully!"
echo ""
echo "Next steps:"
echo "1. Format boot partition:     mkfs.vfat ${DEVICE}p1"
echo "2. Format system partition:   mkfs.ext4 ${DEVICE}p2"
echo "3. Format vendor partition:   mkfs.ext4 ${DEVICE}p3"
echo "4. Format data partition:     mkfs.ext4 ${DEVICE}p4"
echo "5. Format metadata partition: mkfs.ext4 ${DEVICE}p5"