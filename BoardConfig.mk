#
# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/motorola/marvel

# Build
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
BUILD_BROKEN_MISSING_REQUIRED_MODULES := true
BUILD_BROKEN_DUP_RULES := true
BUILD_BROKEN_PREBUILT_ELF_FILES := true
BUILD_BROKEN_TREBLE_SYSPROP_NEVERALLOW := true
BUILD_BROKEN_VENDOR_PROPERTY_NAMESPACE := true
TARGET_USES_VULKAN := true
TARGET_DISABLE_VIBRATOR := true

# Board API Level
BOARD_API_LEVEL_PROP_OVERRIDE := 202404

# A/B & Virtual A/B
AB_OTA_UPDATER := true

AB_OTA_PARTITIONS += \
    boot \
    dtbo \
    init_boot \
    product \
    recovery \
    system \
    system_dlkm \
    system_ext \
    vbmeta \
    vbmeta_system \
    vendor \
    vendor_dlkm \
    vendor_boot

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a-dotprod
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := oryon

# Audio
# Using prebuilt audio HAL from vendor partition
# AUDIO_FEATURE_ENABLED_DLKM := true
# AUDIO_FEATURE_ENABLED_DTS_EAGLE := false
# AUDIO_FEATURE_ENABLED_GEF_SUPPORT := true
# AUDIO_FEATURE_ENABLED_HW_ACCELERATED_EFFECTS := false
# AUDIO_FEATURE_ENABLED_INSTANCE_ID := true
# AUDIO_FEATURE_ENABLED_PAL_HIDL := true
# AUDIO_FEATURE_ENABLED_PROXY_DEVICE := true
# BOARD_SUPPORTS_OPENSOURCE_STHAL := true
# BOARD_SUPPORTS_SOUND_TRIGGER := true
# BOARD_USES_ALSA_AUDIO := true
# TARGET_PROVIDES_AUDIO_HAL := true
# TARGET_PROVIDES_LIBAGM := true
# TARGET_PROVIDES_LIBAR_PAL := true

# Bootloader & Assert Devices
TARGET_BOOTLOADER_BOARD_NAME := marvel
TARGET_OTA_ASSERT_DEVICE := marvel,marvel_g,XT2605,XT2605-1,XT2605-2,XT2605-3,XT2605-4
TARGET_NO_BOOTLOADER := true

# Display (1220 x 2712 @ 144Hz)
TARGET_SCREEN_DENSITY := 440

# Init boot
BOARD_INIT_BOOT_HEADER_VERSION := 4
BOARD_MKBOOTIMG_INIT_ARGS += --header_version $(BOARD_INIT_BOOT_HEADER_VERSION)

# Filesystem Config
TARGET_FS_CONFIG_GEN := $(DEVICE_PATH)/config.fs

# GPS
BOARD_VENDOR_QCOM_GPS_LOC_API_HARDWARE := default

# Kernel (RETEU A171WEH.36-31 prebuilt GKI and matching DT)
MARVEL_RETEU := $(DEVICE_PATH)/prebuilt/reteu-a171weh.36-31
MARVEL_RETEU_EARLY := $(MARVEL_RETEU)/vendor_boot
MARVEL_RETEU_INPUTS := $(addprefix $(MARVEL_RETEU)/, \
    .verified kernel dtb/marvel.dtb dtbo.img vendor_dlkm.img system_dlkm.img \
    vendor_boot/modules.load vendor_boot/modules.load.recovery vendor_boot/modules.blocklist)
ifneq ($(filter-out $(wildcard $(MARVEL_RETEU_INPUTS)),$(MARVEL_RETEU_INPUTS)),)
$(error Missing RETEU boot assets. Run python3 $(DEVICE_PATH)/tools/prepare-reteu.py <stock CFC zip>)
endif

BOARD_BOOT_HEADER_VERSION := 4
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_PAGESIZE := 4096
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_RAMDISK_USE_LZ4 := true
BOARD_USES_GENERIC_KERNEL_IMAGE := true
TARGET_KERNEL_VERSION := 6.1
TARGET_PREBUILT_KERNEL := $(MARVEL_RETEU)/kernel
# Existing source-HAL header input is out of scope for the boot phase.
TARGET_PREBUILT_KERNEL_HEADERS := $(DEVICE_PATH)/prebuilt/kernel-headers.tar.gz
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_PREBUILT_DTBIMAGE_DIR := $(MARVEL_RETEU)/dtb
BOARD_PREBUILT_DTBOIMAGE := $(MARVEL_RETEU)/dtbo.img

# Stock vendor_boot cmdline; mkbootimg supplies its bootconfig token.
BOARD_KERNEL_CMDLINE += \
    video=vfb:640x400,bpp=32,memsize=3072000 \
    nosoftlockup \
    pstore.compress=none \
    page_pinner=on \
    printk.devkmsg=on \
    mem.enable_mglru=1 \
    firmware_class.path=/vendor/firmware_mnt/image

BOARD_BOOTCONFIG += \
    androidboot.hardware=qcom \
    androidboot.memcg=1 \
    androidboot.usbcontroller=a600000.dwc3 \
    androidboot.load_modules_parallel=true \
    androidboot.hypervisor.protected_vm.supported=false \
    androidboot.vendor.qspa=true \
    androidboot.console=0

# Stock order and blocklist; AOSP regenerates dep/alias/softdep metadata.
BOARD_DO_NOT_STRIP_VENDOR_RAMDISK_MODULES := true
BOARD_VENDOR_RAMDISK_KERNEL_MODULES := $(sort $(wildcard $(MARVEL_RETEU_EARLY)/*.ko))
ifneq ($(words $(BOARD_VENDOR_RAMDISK_KERNEL_MODULES)),294)
$(error RETEU vendor boot requires exactly 294 modules; rerun prepare-reteu.py)
endif
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(strip $(shell cat $(MARVEL_RETEU_EARLY)/modules.load))
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_BLOCKLIST_FILE := $(MARVEL_RETEU_EARLY)/modules.blocklist
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD := $(strip $(shell cat $(MARVEL_RETEU_EARLY)/modules.load.recovery))

# Preserve vendor/system DLKM trees, load metadata, signatures and AVB descriptors.
BOARD_PREBUILT_VENDOR_DLKMIMAGE := $(MARVEL_RETEU)/vendor_dlkm.img
BOARD_PREBUILT_SYSTEM_DLKMIMAGE := $(MARVEL_RETEU)/system_dlkm.img

# Metadata
BOARD_USES_METADATA_PARTITION := true

# Platform (Qualcomm Volcano)
BOARD_USES_QCOM_HARDWARE := true
TARGET_BOARD_PLATFORM := volcano

BOARD_ROOT_EXTRA_SYMLINKS := \
    /vendor/fsg:/fsg

# Dynamic Partitions
-include vendor/lineage/config/BoardConfigReservedSize.mk
BOARD_BOOTIMAGE_PARTITION_SIZE := 100663296
BOARD_DTBOIMG_PARTITION_SIZE := 34603008
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 8388608
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 134217728
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 100663296
BOARD_BUILD_VENDOR_RAMDISK_IMAGE := true

BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDOR_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SUPER_PARTITION_SIZE := 23622320128
# Keep the existing smaller virtual-A/B budget; the GPT size is not a group budget.
BOARD_MOT_DP_GROUP_PARTITION_LIST := product system system_ext vendor vendor_dlkm system_dlkm
BOARD_SUPER_PARTITION_GROUPS := mot_dp_group
BOARD_MOT_DP_GROUP_SIZE := 21470642176
BOARD_FLASH_BLOCK_SIZE := 262144

TARGET_COPY_OUT_ODM := vendor/odm
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_DLKM := system_dlkm
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm

# Properties
TARGET_ODM_PROP += $(DEVICE_PATH)/odm.prop
TARGET_PRODUCT_PROP += $(DEVICE_PATH)/product.prop
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/system.prop
TARGET_SYSTEM_EXT_PROP += $(DEVICE_PATH)/system_ext.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# Recovery
# Preserve the fork's dedicated recovery packaging with the matching kernel.
# Stock recovery does not prove that the custom recovery requires a kernel.
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/fstab.qcom
TARGET_RECOVERY_DEVICE_DIRS += $(DEVICE_PATH)/recovery

# TWRP / Custom Recovery Flags
TW_THEME := portrait_hdpi
TARGET_SCREEN_WIDTH := 1220
TARGET_SCREEN_HEIGHT := 2712
TARGET_SCREEN_DENSITY := 440
TW_FRAMERATE := 144
TW_NO_SCREEN_TIMEOUT := true
TW_EXCLUDE_DEFAULT_USB_INIT := true
TW_INCLUDE_FASTBOOTD := true
TW_USE_MODEL_HARDWARE_ID_FOR_DEVICE_ID := true
TW_BRIGHTNESS_PATH := "/sys/class/backlight/panel0-backlight/brightness"
TW_MAX_BRIGHTNESS := 2047
TW_DEFAULT_BRIGHTNESS := 1024
TW_NO_HAPTICS := true
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
TW_USE_FSCRYPT_POLICY := 2

# Keep the existing touch/input support in dedicated recovery, not normal boot.
# Include the stock recovery closure, so the touch modules can resolve early deps.
MARVEL_RECOVERY_LOAD := mmi_annotate.ko mmi_info.ko mmi_relay.ko mmi_stow.ko \
    sensors_class.ko touchscreen_mmi.ko goodix_brl_mmi.ko goodix_fod_mmi.ko rbs_fod_mmi.ko
MARVEL_RECOVERY_MODULES := $(addprefix $(MARVEL_RETEU)/recovery/,$(MARVEL_RECOVERY_LOAD))
ifneq ($(filter-out $(wildcard $(MARVEL_RECOVERY_MODULES)),$(MARVEL_RECOVERY_MODULES)),)
$(error Missing RETEU recovery modules; rerun prepare-reteu.py)
endif
BOARD_DO_NOT_STRIP_RECOVERY_MODULES := true
BOARD_RECOVERY_KERNEL_MODULES := $(BOARD_VENDOR_RAMDISK_KERNEL_MODULES) $(MARVEL_RECOVERY_MODULES)
BOARD_RECOVERY_KERNEL_MODULES_LOAD := $(BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD) $(MARVEL_RECOVERY_LOAD)
BOARD_RECOVERY_KERNEL_MODULES_BLOCKLIST_FILE := $(MARVEL_RETEU_EARLY)/modules.blocklist
BOOT_KERNEL_MODULES := $(BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD)

# RIL
ENABLE_VENDOR_RIL_SERVICE := true

# SELinux
-include device/qcom/sepolicy_vndr/SEPolicy.mk
-include device/evolution/sepolicy/libperfmgr/sepolicy.mk
# Note: device/lineage/sepolicy is redundant when building Evolution X
-include hardware/motorola/sepolicy/qti/SEPolicy.mk
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor

# Development AVB profile for an unlocked device (same convention as Motorola crDroid).
# Build a ROM-owned vbmeta; do not reuse the stock signed parent.
BOARD_AVB_ENABLE := true
BOARD_AVB_ROLLBACK_INDEX := 9
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
BOARD_AVB_VBMETA_SYSTEM := system system_ext product
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 2
BOARD_MOVE_GSI_AVB_KEYS_TO_VENDOR_BOOT := true

# WiFi
BOARD_WLAN_DEVICE := qcwcn
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_WPA_SUPPLICANT_PRIVATE_LIB_EVENT := "ON"
WIFI_DRIVER_STATE_CTRL_PARAM := "/dev/wlan"
WIFI_DRIVER_STATE_OFF := "OFF"
WIFI_DRIVER_STATE_ON := "ON"
WIFI_FEATURE_HOSTAPD_11AX := true
WIFI_HIDL_FEATURE_AWARE := true
WIFI_HIDL_FEATURE_DUAL_INTERFACE := true
WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true
WPA_SUPPLICANT_VERSION := VER_0_8_X

# Security patches of the pinned boot input and RETEU vendor baseline
BOOT_SECURITY_PATCH := 2026-09-01
VENDOR_SECURITY_PATCH := 2026-09-01

# Inherit proprietary vendor configs
-include vendor/motorola/marvel/BoardConfigVendor.mk


# Keep vendor and DLKM hashtree descriptors in the ROM parent, not a chained
# vendor footer. The current vendor fork supplies a test key but no rollback
# location/index for an independent vendor chain. Keep its non-key footer args.
BOARD_AVB_VENDOR_KEY_PATH :=
BOARD_AVB_VENDOR_ALGORITHM :=
