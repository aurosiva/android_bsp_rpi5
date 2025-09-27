# Raspberry Pi 5 Firmware Files

This directory should contain the following firmware files for RPi5 boot:

## Required files:
- `bootcode.bin` (if needed - RPi5 has this in EEPROM)
- `start5.elf` - GPU firmware for RPi5
- `fixup5.dat` - GPU memory configuration for RPi5

## Optional files:
- `start5_x.elf` - Extended memory split version
- `fixup5_x.dat` - Extended memory configuration
- `start5_db.elf` - Debug version
- `fixup5_db.dat` - Debug configuration

## Download from:
```bash
wget https://github.com/raspberrypi/firmware/raw/master/boot/start5.elf
wget https://github.com/raspberrypi/firmware/raw/master/boot/fixup5.dat
```

The Android build system will automatically copy these files to the boot partition.