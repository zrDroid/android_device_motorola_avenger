#
# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

TARGET_DISABLE_EPPE := true

# Stock Thermal V1 owns Motorola-specific skin sensors and trip monitoring.
# The separate CAF namespace has only its alternate HAL and fuzzer in this
# file; omit that one Blueprint for Marvel, not the shared thermal APIs.
PRODUCT_SOURCE_ROOT_DIRS += -hardware/qcom-caf/thermal/Android.bp

# Keep RETEU's OTA postinstall script and supplicant configuration at their
# original paths. These two source Blueprints define only the alternate
# script/config, not shared libraries or the Wi-Fi HAL.
PRODUCT_SOURCE_ROOT_DIRS += \
    -system/extras/checkpoint_gc/Android.bp \
    -hardware/qcom-caf/wlan/qcwcn/config/Android.bp

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from crDroid (installed at vendor/lineage).
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Inherit from device configuration
$(call inherit-product, device/motorola/marvel/device.mk)

IS_PHONE := true

# Product metadata
PRODUCT_NAME := lineage_marvel
PRODUCT_DEVICE := marvel
PRODUCT_BRAND := motorola
PRODUCT_MODEL := motorola edge 70 fusion
PRODUCT_MANUFACTURER := motorola
PRODUCT_GMS_CLIENTID_BASE := android-motorola
