# Marvel — crDroid 17.0 clean start

Target: Motorola Edge 70 Fusion family (marvel), initial hardware validation on XT2605-2 RETEU (Power).

Follow [AGENTS.md](AGENTS.md). This branch starts with a clean LineageOS-style extraction scaffold. It is not yet a buildable product. The previous bring-up remains available on [crdroid-17.0-bringup](https://github.com/zrDroid/android_device_motorola_avenger/tree/crdroid-17.0-bringup).

## Bring-up checklist

- [x] Download and extract XT2605-2 RETEU A171WEH.36-31 using Dumpyara (operator report).
- [x] Generate an initial device scaffold using AOSPDTGen.
- [ ] Reconcile the generated scaffold against existing Marvel and official LineageOS Motorola trees; see [generator review](docs/aospdtgen-review.md).
- [x] Generate a staging vendor tree using the existing crDroid Python extract-utils; eliminate internal duplicate names (see [v2 review](docs/vendor-extraction-v2.md)).
- [x] Import the verified v2 extraction configuration and extend it for stock init and VINTF ownership; see [v3](docs/vendor-extraction-v3.md).
- [x] Execute and verify V3 staging generation (1,812 unique modules; all 15 init copy rules).
- [x] Execute V4 extraction and verify the imported companion vendor tree against all 2,655 candidate paths. See [vendor import](docs/vendor-import.md).
- [x] Implement the RETEU boot/partition and first-stage recovery configuration using the pinned boot cohort; add VINTF SKU ownership configuration (see [boot integration](docs/boot-integration.md)).
- [x] Select shared Motorola/Qualcomm boot, recovery health, ClearKey, OTA, mountpoints, telephony and base SELinux integration.
- [ ] Reconcile the remaining HAL, init, device-specific SELinux, VINTF fragment and recovery service providers; verify the generated vendor configuration against the new ownership rules.
- [x] Add minimal crDroid product registration, staging manifest, RETEU display overlays and selected stock properties/features.
- [x] Pin imported V4 vendor and Motorola hardware revisions in the local manifest.
- [x] Restore the known missing RETEU protobuf runtime, upstream extract-utils library fixups, existing-file filesystem config and stock SKU property policy (see [first build baseline](docs/first-build.md)).
- [x] Select standard WLAN/OTA providers and isolate retained RETEU providers through normal Qualcomm namespace selection (see [provider selection](docs/provider-selection.md)).
- [x] Isolate Marvel device and vendor Blueprint scanning from other crDroid products through the vendor `exclude-bp.mk` hook; Make condition tested for Marvel, Mi8937_4_19, sweet and roadstr (not a full Soong build).
- [ ] Run the first actual crDroid build after operator approval. Resolve concrete remaining dependency, signing and policy errors from the build.

## Existing evidence

- [Previous stock firmware lock](https://github.com/zrDroid/android_device_motorola_avenger/blob/27b3594909ad3738b8fcc452581480448cc9e972/tools/reteu-a171weh.36-31.json) (A171WEH.36-31; source URL and selected input hashes).
- [Verified boot inputs](https://github.com/zrDroid/android_kernel_motorola_marvel-prebuilt/tree/reteu-a171weh.36-31) (not a complete firmware dump).
- [LineageOS extract-utils](https://github.com/LineageOS/android_tools_extract-utils).
- [Companion vendor branch](https://github.com/zrDroid/android_vendor_motorola_avenger/tree/seventeen).

No buildable product is claimed yet.
