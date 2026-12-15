#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/motorola/marvel

$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

# RETEU display geometry; shared product name, no claims for untested SKUs.
TARGET_SCREEN_HEIGHT := 2772
TARGET_SCREEN_WIDTH := 1272
TARGET_SCREEN_DENSITY := 450
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := 450dpi
PRODUCT_AAPT_PREBUILT_DPI := xxxhdpi xxhdpi xhdpi hdpi
PRODUCT_CHARACTERISTICS := nosdcard
PRODUCT_SHIPPING_API_LEVEL := 36
PRODUCT_MAX_PAGE_SIZE_SUPPORTED := 4096
PRODUCT_EXTRA_VNDK_VERSIONS += 34

# The normal vendor fstab is owned by extract-utils; this is its early-boot copy.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/fstab.qcom:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.qcom \
    $(LOCAL_PATH)/recovery/root/init.recovery.qcom.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.qcom.rc

PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)

# Preserve the stock vendor SKU selector and nested ODM layout.
# These paths are extracted only: the build system owns VINTF installation.
MARVEL_PROPRIETARY := vendor/motorola/marvel/proprietary
DEVICE_MANIFEST_SKUS += volcano
DEVICE_MANIFEST_VOLCANO_FILES := $(MARVEL_PROPRIETARY)/vendor/etc/vintf/manifest_volcano.xml
ODM_MANIFEST_SKUS += bn bnes dn dnes
ODM_MANIFEST_BN_FILES := $(MARVEL_PROPRIETARY)/vendor/odm/etc/vintf/manifest_bn.xml
ODM_MANIFEST_BNES_FILES := $(MARVEL_PROPRIETARY)/vendor/odm/etc/vintf/manifest_bnes.xml
ODM_MANIFEST_DN_FILES := $(MARVEL_PROPRIETARY)/vendor/odm/etc/vintf/manifest_dn.xml
ODM_MANIFEST_DNES_FILES := $(MARVEL_PROPRIETARY)/vendor/odm/etc/vintf/manifest_dnes.xml
DEVICE_MATRIX_FILE := $(MARVEL_PROPRIETARY)/vendor/etc/vintf/compatibility_matrix.xml

$(call inherit-product, vendor/motorola/marvel/marvel-vendor.mk)
