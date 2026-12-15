# Marvel — crDroid 17.0 clean start

Target: Motorola Edge 70 Fusion family (marvel), initial hardware validation on XT2605-2 RETEU (Power).

Follow [AGENTS.md](AGENTS.md). This branch deliberately starts with documentation only. The previous bring-up remains available on [crdroid-17.0-bringup](https://github.com/zrDroid/android_device_motorola_avenger/tree/crdroid-17.0-bringup).

## Bring-up checklist

- [ ] Select and obtain the exact stock firmware; reuse available verified inputs where they match.
- [ ] Generate a device scaffold using standard tools; compare against existing Marvel and official LineageOS Motorola trees.
- [ ] Generate the vendor tree using the matching LineageOS Python extract-utils; use the companion seventeen branch.
- [ ] Reuse existing HAL, VINTF, SELinux, recovery and SKU integration; use a matching stock boot cohort.
- [ ] Make minimal crDroid product/manifest adaptations, then obtain approval for the first build and hardware test.

## Existing evidence

- [Previous stock firmware lock](https://github.com/zrDroid/android_device_motorola_avenger/blob/27b3594909ad3738b8fcc452581480448cc9e972/tools/reteu-a171weh.36-31.json) (A171WEH.36-31; source URL and selected input hashes).
- [Verified boot inputs](https://github.com/zrDroid/android_kernel_motorola_marvel-prebuilt/tree/reteu-a171weh.36-31) (not a complete firmware dump).
- [LineageOS extract-utils](https://github.com/LineageOS/android_tools_extract-utils).
- [Companion vendor branch](https://github.com/zrDroid/android_vendor_motorola_avenger/tree/seventeen).

No buildable product is claimed yet.
