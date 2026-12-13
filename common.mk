#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Enable project quotas and casefolding for emulated storage without sdcardfs
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# Enforce generic ramdisk allow list
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)

# Stock vendor owns the RFS links; keep only the Qualcomm linker fragment.
PRODUCT_VENDOR_LINKER_CONFIG_FRAGMENTS += $(LOCAL_PATH)/configs/linker.config.json

# A/B
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=erofs \
    POSTINSTALL_OPTIONAL_system=true

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_vendor=true \
    POSTINSTALL_PATH_vendor=bin/checkpoint_gc \
    FILESYSTEM_TYPE_vendor=erofs \
    POSTINSTALL_OPTIONAL_vendor=true

PRODUCT_PACKAGES += \
    otapreopt_script

# One ROM BootControl provider in each boot mode with the same RETEU V1 contract.
PRODUCT_PACKAGES += \
    android.hardware.boot-service.qti \
    android.hardware.boot-service.qti.recovery

# ClearKey is the complete, non-APEX ROM provider (AIDL V2). Widevine and
# WFD HDCP remain separate RETEU providers.
$(call inherit-product, frameworks/av/drm/mediadrm/plugins/clearkey/service.mk)

# The standard recovery init imports this controller-only device hook.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/recovery/root/init.recovery.qcom.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.qcom.rc

# Keep the remaining RETEU normal-mode HALs with their stock configurations.
# Recovery providers are selected separately.
WITH_LINEAGE_CHARGER := false

# fastbootd
PRODUCT_PACKAGES += \
    fastbootd

# Health
PRODUCT_PACKAGES += \
    android.hardware.health-service.qti_recovery

# Init
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/fstab.qcom:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.qcom

# Kernel
PRODUCT_ENABLE_UFFD_GC := true

# MotoActions
PRODUCT_PACKAGES += \
    MotoActions \
    MotoCommonOverlay

# Mountpoints
PRODUCT_PACKAGES += \
    vendor_bt_firmware_mountpoint \
    vendor_dsp_mountpoint \
    vendor_firmware_mnt_mountpoint \
    vendor_fsg_mountpoint \
    vendor_super_fsg_mountpoint \
    vendor_super_modem_mountpoint

# Overlays
PRODUCT_PACKAGES += \
    NcmTetheringOverlay

# Partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Permissions
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.camera.external.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.external.xml \
    frameworks/native/data/etc/android.hardware.telephony.euicc.mep.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/android.hardware.telephony.euicc.mep.xml \
    frameworks/native/data/etc/android.hardware.telephony.euicc.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/android.hardware.telephony.euicc.xml \
    frameworks/native/data/etc/android.software.ipsec_tunnel_migration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.ipsec_tunnel_migration.xml \
    frameworks/native/data/etc/com.android.nfc_extras.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/com.android.nfc_extras.xml

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH) \
    hardware/motorola

# Telephony
PRODUCT_PACKAGES += \
    extphonelib \
    extphonelib-product \
    extphonelib.xml \
    extphonelib_product.xml \
    MotoEuicc \
    ims-ext-common \
    ims_ext_common.xml \
    qti-telephony-hidl-wrapper \
    qti-telephony-hidl-wrapper-prd \
    qti_telephony_hidl_wrapper.xml \
    qti_telephony_hidl_wrapper_prd.xml \
    qti-telephony-utils \
    qti-telephony-utils-prd \
    qti_telephony_utils.xml \
    qti_telephony_utils_prd.xml

# Touch
PRODUCT_PACKAGES += \
    vendor.lineage.touch-service.motorola

$(call soong_config_set, MOTOROLA_TOUCH, HIGH_TOUCH_POLLING_PATH, /sys/class/touchscreen/primary/interpolation)

# Update engine
PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier

PRODUCT_PACKAGES_DEBUG += \
    update_engine_client

# HIDL service managers
PRODUCT_HIDL_ENABLED := true

PRODUCT_PACKAGES += \
    hwservicemanager \
    android.hidl.allocator@1.0-service \
    android.hidl.memory@1.0-impl.vendor

# VINTF
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE := \
    $(LOCAL_PATH)/vintf/vintf/vendor_framework_compatibility_matrix.xml \
    hardware/motorola/vintf/device_framework_matrix.xml \
    hardware/qcom-caf/common/vendor_framework_compatibility_matrix.xml
# Assemble the stock contract both with and without a populated boot SKU.
MARVEL_VENDOR_PROPRIETARY := vendor/motorola/marvel/proprietary
# Preserve the stock service declarations without emitting a second install
# rule for a source fragment with the same filename.
MARVEL_RETEU_FRAGMENT_DIR := $(MARVEL_VENDOR_PROPRIETARY)/vendor/etc/vintf/manifest
DEVICE_MANIFEST_FILE := $(LOCAL_PATH)/vintf/manifest_reteu.xml \
    $(MARVEL_RETEU_FRAGMENT_DIR)/android.hardware.sensors-multihal.xml \
    $(MARVEL_RETEU_FRAGMENT_DIR)/android.hardware.wifi-service.xml \
    $(MARVEL_RETEU_FRAGMENT_DIR)/android.hardware.wifi.hostapd.xml \
    $(MARVEL_RETEU_FRAGMENT_DIR)/android.hardware.wifi.supplicant.xml \
    $(MARVEL_RETEU_FRAGMENT_DIR)/bluetooth_audio.xml \
    $(MARVEL_RETEU_FRAGMENT_DIR)/android.hardware.health-service.qti.xml \
    $(MARVEL_RETEU_FRAGMENT_DIR)/android.hardware.usb-service.qti.xml \
    $(MARVEL_RETEU_FRAGMENT_DIR)/nfc-service-nxp.xml \
    $(MARVEL_RETEU_FRAGMENT_DIR)/power.xml \
    $(MARVEL_RETEU_FRAGMENT_DIR)/vendor.qti.hardware.vibrator.service.xml
DEVICE_MANIFEST_SKUS := volcano
DEVICE_MANIFEST_VOLCANO_FILES := $(DEVICE_MANIFEST_FILE)
DEVICE_MATRIX_FILE := $(MARVEL_VENDOR_PROPRIETARY)/vendor/etc/vintf/compatibility_matrix.xml
ODM_MANIFEST_SKUS := bn bnes dn dnes
ODM_MANIFEST_BN_FILES := $(MARVEL_VENDOR_PROPRIETARY)/odm/etc/vintf/manifest_bn.xml
ODM_MANIFEST_BNES_FILES := $(MARVEL_VENDOR_PROPRIETARY)/odm/etc/vintf/manifest_bnes.xml
ODM_MANIFEST_DN_FILES := $(MARVEL_VENDOR_PROPRIETARY)/odm/etc/vintf/manifest_dn.xml
ODM_MANIFEST_DNES_FILES := $(MARVEL_VENDOR_PROPRIETARY)/odm/etc/vintf/manifest_dnes.xml


# The six ART heap values match RETEU A171WEH.36-31 vendor/build.prop.
PRODUCT_VENDOR_PROPERTIES += \
    media.c2.hal.selection=aidl \
    dalvik.vm.heapstartsize=16m \
    dalvik.vm.heapgrowthlimit=256m \
    dalvik.vm.heapsize=512m \
    dalvik.vm.heaptargetutilization=0.5 \
    dalvik.vm.heapminfree=8m \
    dalvik.vm.heapmaxfree=32m

# Note: vendor blobs are inherited via device.mk → vendor/motorola/marvel/marvel-vendor.mk
