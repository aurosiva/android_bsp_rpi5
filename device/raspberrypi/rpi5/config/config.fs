# File system configuration for Raspberry Pi 5
# This file defines proper permissions for critical Android binaries
# Fixes boot issue: "Starting init: /etc/init exists but couldn't execute it (error -13)"

# Critical system binaries - ensure execute permissions
[/system/bin/init]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/system/bin/toybox]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/system/bin/linker]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/system/bin/linker64]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/system/bin/sh]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

# Essential filesystem utilities
[/system/bin/e2fsck]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/system/bin/fsck.ext4]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/system/bin/mkfs.ext4]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/system/bin/resize2fs]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/system/bin/tune2fs]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

# RASPBERRY VANILLA + INDUSTRIAL APPROACH - Removed first stage mount utilities
# Pure ramdisk root approach eliminates need for first stage mount configuration

# Root directory files
[/init]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

# Library directories
[/system/lib/]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/system/lib64/]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/lib/]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/lib64/]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

# Configuration directories and linker config
[/linkerconfig/]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/linkerconfig/ld.config.txt]
mode: 0644
user: AID_ROOT
group: AID_ROOT
caps: 0

[/system/etc/linkerconfig/]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/system/etc/linkerconfig/ld.config.txt]
mode: 0644
user: AID_ROOT
group: AID_ROOT
caps: 0

# Device nodes and special directories
[/dev/]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/proc/]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0

[/sys/]
mode: 0755
user: AID_ROOT
group: AID_ROOT
caps: 0