# HAL ownership and init integration

## V3 result (operator archive)

The uploaded V3 archive SHA-256 is `5a6bde0fe43f32e9e1f357975048c0b1210d1dba33649b780f8ed44f014d13ff`.
- Android.bp: 1,812 unique named modules (1,812 product packages), zero duplicate names; SHA-256 `87fb07a4ac817db15386dd0735a033b0e54f96dc22e9b2d81564802fa1f2f89a`.
- marvel-vendor.mk: all 15 hardware init copy rules, no duplicate copy destinations; SHA-256 `7353ad5e2f1a9def99285093d917d19f77486b0a3becdf46ebf43ea73b0edc5b`.
- The root vendor manifest, compatibility matrix and four ODM SKU manifests are not installed by the generated makefiles; device.mk owns their integration.
- Both generated Android.mk and BoardConfigVendor.mk are unchanged from v2.

## Next candidate (V4)

The generator archive includes 54 vendor/bin/*.sh files absent from V3; each path exists in the original stock inventory. A number are directly invoked by the restored RC chain, including init.qcom.early_boot.sh, init.oem.hw.sh, vendor_modprobe.sh and system_dlkm_modprobe.sh. The list preserves all 54 stock scripts without changing their contents or enabling additional services. Source shell/modprobe providers are left to the Android base. Some imported optional RCs are not present in the stock inventory and are not invented.

Select the existing source BootControl service for normal and recovery modes, recovery health, and ClearKey. Remove the two stock binaries and their corresponding RC and VINTF fragment (six paths) as a unit, so there is one normal-mode owner for each. The Qualcomm source BootControl declares AIDL V1, matching the stock service. Keep the normal stock health HAL, Qualcomm radio/IMS, display, audio, KeyMint, fingerprint and other device-specific HALs as a matched group for now. Widevine is separate. This follows the earlier Marvel configuration and the official Motorola sm8750-common source selection, rather than copying all sm8750 HALs across platforms.

Reuse the shared Qualcomm and Motorola SELinux makefiles and ordinary WLAN/RIL settings. No permissive policy, neverallow exception, or speculative device-specific allow rule. The device-specific policy and filesystem AIDs/capabilities are still to be reconciled with actual stock ownership. Add standard Motorola OTA/mountpoint and framework-side telephony packages (previous Marvel and official sm8750-common references); generated V3 contains none of those package names.

2,655 candidate extraction entries (2,607 + 54 - 6), unique paths. V4 still needs a regular extraction run to incorporate the shell files. Do not mix the V3 generated vendor with V4 device configuration.

## References

- [Official Motorola common product](https://github.com/LineageOS/android_device_motorola_sm8750-common/blob/lineage-24.0/common.mk)
- [Official Motorola board configuration](https://github.com/LineageOS/android_device_motorola_sm8750-common/blob/lineage-24.0/BoardConfigCommon.mk)
- [Qualcomm BootControl source modules](https://github.com/LineageOS/android_hardware_qcom_bootctrl/blob/25092672e644459db328b43fd1c7c57cbff65c91/aidl/Android.bp)
- [AOSP ClearKey product](https://github.com/LineageOS/android_frameworks_av/blob/lineage-24.0/drm/mediadrm/plugins/clearkey/service.mk)
- [Previous Marvel common product](https://github.com/zrDroid/android_device_motorola_avenger/blob/crdroid-17.0-bringup/common.mk)

Open: check source module availability in the actual crDroid checkout, remaining external ELF providers, APK signing/JNI, Adreno symlinks, device-specific enforcing policy, overlays and properties, product registration and paired vendor import. The normal HALs have not been tested; no claim of runtime or build success. No ROM build, flash, or merge.
