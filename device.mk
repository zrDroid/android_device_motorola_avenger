#
# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/motorola/marvel

# Boot animation
TARGET_SCREEN_HEIGHT := 2712
TARGET_SCREEN_WIDTH := 1220
TARGET_SCREEN_DENSITY := 440

PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := 440dpi
PRODUCT_AAPT_PREBUILT_DPI := xxxhdpi xxhdpi xhdpi hdpi

# RETEU launches with Product API 36; its vendor ABI is a separate contract.
PRODUCT_SHIPPING_API_LEVEL := 36
BOARD_SHIPPING_API_LEVEL := 34
# Match the pinned 4 KiB stock kernel and vendor ELF segment alignment.
PRODUCT_MAX_PAGE_SIZE_SUPPORTED := 4096
# The Motorola vendor binaries use the frozen Android 14 VNDK.
PRODUCT_EXTRA_VNDK_VERSIONS += 34
PRODUCT_CHARACTERISTICS := nosdcard

# Inherit device common definitions
$(call inherit-product, $(DEVICE_PATH)/common.mk)

# Touchscreen double-tap wake & gestures
$(call soong_config_set_bool,moto_sensors,legacy_double_tap,true)

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/idc/double-tap.idc:$(TARGET_COPY_OUT_VENDOR)/usr/idc/double-tap.idc \
    $(DEVICE_PATH)/configs/keylayout/double-tap.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/double-tap.kl

# Runtime Resource Overlays (RRO) & Framework Packages
PRODUCT_PACKAGES += \
    MarvelFrameworksOverlay \
    MarvelSystemUIOverlay

# Permissions & Hardware Features
# Note: camera/fingerprint/touch permissions are inherited from common.mk

# Keylayout (Power, Volume Buttons, Assistant)
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/keylayout/gpio-keys.kl:$(TARGET_COPY_OUT_SYSTEM)/usr/keylayout/gpio-keys.kl

# Inherit proprietary blobs from vendor tree
$(call inherit-product, vendor/motorola/marvel/marvel-vendor.mk)
