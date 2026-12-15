# Provider selection

Scope: XT2605-2 RETEU A171WEH.36-31, Android 17/crDroid. Use existing build mechanisms; no new HALs or broad source-scanning exclusions.

## Selected providers

- WLAN: use source android.hardware.wifi-service, hostapd, hostapd_cli, wpa_supplicant and Qualcomm qcwcn libraries and generated supplicant config. Follow the [original Marvel common product](https://github.com/shripad-jyothinath/android_device_motorola_avenger/blob/android-16/common.mk) and [official Motorola sm8750-common](https://github.com/LineageOS/android_device_motorola_sm8750-common/blob/lineage-24.0/common.mk). Source services own their init and VINTF declarations. Keep RETEU firmware, overlays, hardware configuration, other proprietary WLAN components and vendor interface libraries. Source Wi-Fi is not yet tested on RETEU; dependencies of proprietary cnss_diag, hal_proxy_daemon and sigma_dut on the qcwcn libraries still need build/runtime validation.
- Thermal: retain the stock AIDL V1 service, rc and fragment. The [current Qualcomm source](https://github.com/LineageOS/android_hardware_qcom_thermal/blob/lineage-24.0/Android.bp) implements V3 and has the same binary module name. Standard extract-utils MODULE_SUFFIX=_marvel disambiguates the stock module while keeping the original installed filename. Do not select the source thermal service.
- Display/audio: retain stock runtime. Qualcomm [BoardConfigQcom.mk](https://github.com/LineageOS/android_hardware_qcom-caf_common/blob/lineage-24.0/BoardConfigQcom.mk) explicitly supports opting out of platform-wide Make namespace export through QCOM_SOONG_NAMESPACE. Keep volcano's normal sm8650 family, the source namespace and qualified displayconfig lookup available to Soong; only the automatic Make export is suppressed. This uses the documented opt-out (also previously used in the old Marvel branch), not PRODUCT_SOURCE_ROOT_DIRS exclusion. The scoped displayconfig namespace assignment preserves the lookup otherwise cleared by that opt-out.
- IPACM: use the existing USE_DEVICE_SPECIFIC_DATA_IPA_CFG_MGR flag so the standard IPACM namespace is not additionally exported. Retain the matching stock binaries, dependencies and config.
- OTA checkpoint_gc: select the standard AOSP source script. It uses the same invocation, sysfs interface and output protocol as stock and adds no-progress/free-space early exit handling. Keep existing OTA path.
- BootControl/ClearKey and other existing provider decisions remain unchanged.

## Changes

Vendor 545a977f2b7f3bf51157b82da9f287c707296f20: 15 obsolete proprietary paths removed as a group; 11 named modules removed, 4 direct copy rules removed. 1,853 unique vendor Soong module names. Thermal module renamed with unchanged installed stem. Explicit namespace imports follow the official Motorola extract-utils pattern, with the correct sm8650 and qcwcn paths. Extraction list and script updated in parallel with the vendor metadata. Existing blobs unchanged. The generator was not rerun.

No ROM build, flash or merge performed. Remaining cross-project conflicts (including inherited AOSP packages), external ELF providers, SELinux, and runtime compatibility are not established by this static change. Do not add speculative flags or hide errors; use a real build to resolve any remaining concrete conflicts.
