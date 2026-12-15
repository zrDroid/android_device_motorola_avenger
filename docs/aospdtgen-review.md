# AOSPDTGen baseline review — XT2605-2 RETEU

Input: operator-generated marvel-generated.tar.gz from Dumpyara and AOSPDTGen, A171WEH.36-31. The generation completed successfully. Neither the generated device tree nor a ROM has been built or booted. The archive is evidence, not an accepted device tree.

## Findings

| Item | Generated | Evidence / decision |
| --- | --- | --- |
| Product | msi | Use marvel for device/vendor paths; generated bootloader name and canonical product property already say marvel. Do not invent a stock fingerprint. |
| Platform | volcano | Keep. |
| Density | 450 | Keep. |
| Physical super size | 9126805504 (hardcoded TODO) | Previous audited RETEU geometry is 23622320128; use measured layout, not generator guess. |
| A/B | empty partition list | Use actual ROM-owned partition list; separate recovery and both DLKMs. |
| Recovery | recovery-as-boot | Actual dedicated A/B recovery; Motorola LineageOS reference excludes kernel from recovery. |
| Fstab | fstab.qcom.zram | Contains only a swap entry. Need real stock first-stage fstab. |
| VINTF | empty manifest | Use actual stock manifests and SKU-specific selection, not an empty replacement. |
| Boot | prebuilt kernel, DTB, DTBO; no module integration | Preserve matching stock kernel/module cohort; generated DTBO SHA256 matches the existing lock. |
| Product properties | raw stock system/vendor/product props | Do not blindly override ROM identity or copy the complete property sets. |
| Blob list | 2619 noncomment entries, no exact duplicate lines | Raw list is a reference. Five logical odm paths duplicate vendor/odm paths; 23 entries omit a partition prefix. Review actual ownership before extraction. |
| Init | generated stock script packages | Do not copy all scripts or duplicate vendor init ownership. |

Raw proprietary-files.txt SHA-256:
`bfb7c17a28844ff37df46eee8a1172caf41caad0e7c6836ba4d3268ec9305d3a`.

Raw entries by prefix: vendor 2362, system_ext 227, lib64 20, etc 3, odm 5, product 2. In particular, do not treat all platform-side libraries as proprietary; use the current ROM's source implementations where available.

## References

- [Original Marvel Android-16 tree](https://github.com/shripad-jyothinath/android_device_motorola_avenger/tree/android-16): platform and product reference; its blob list explicitly comes from roadstr, so not the stock donor.
- [Official LineageOS roadstr extraction script](https://github.com/LineageOS/android_device_motorola_roadstr/blob/lineage-24.0/extract-files.py): current Python extract-utils structure and explicit fixups.
- [Official Motorola sm8750-common board config](https://github.com/LineageOS/android_device_motorola_sm8750-common/blob/lineage-24.0/BoardConfigCommon.mk): contemporary Motorola recovery, A/B and boot-module patterns, not Marvel-specific values.
- [Previous RETEU evidence](https://github.com/zrDroid/android_device_motorola_avenger/blob/27b3594909ad3738b8fcc452581480448cc9e972/docs/phase-3a-reteu.md): measured hardware facts, not an obligation to retain all previous implementation choices.
- [LineageOS extract-utils](https://github.com/LineageOS/android_tools_extract-utils/tree/lineage-24.0).

The extraction scripts in this branch are the generator's standard Python skeleton with the corrected device name. They intentionally do not declare speculative fixups or platform dependencies. A curated proprietary-files.txt, actual board/product configuration and vendor generation are still outstanding. Do not build or flash from this scaffold.

## Stock configuration follow-up

Operator archive `marvel-stock-configs.tar.gz` SHA-256 `2fc7d24ebd13c067138b7ea8368ac85acde0fb774760ee0da3a7063b3e28927a`. It includes 12,907 distinct stock paths and 104 XML files; all 104 parse as XML (not a VINTF compatibility test).

The stock `vendor/etc/fstab.qcom` exactly matches the old audited RETEU file (Git blob `98b102f75596470f7489cebfe655477117772db8`, SHA-256 `f0d400cffd42d66dd06a26a117709a03fde8f737c3d4fd10c20d4dae63006cfd`). Reuse it at `rootdir/etc/fstab.qcom` with its original license. The separate recovery, F2FS metadata/data, wrapped keys, firmware mounts, and six logical partitions are stock facts; no new filesystem policy is introduced.

Stock VINTF:
- `vendor/etc/vintf/manifest_volcano.xml` declares target level 8.
- Four ODM manifests live under `vendor/odm/etc/vintf`: bn, bnes, dn, dnes. These encode SIM/radio and secure-element/StrongBox differences, so preserve SKU selection rather than combining all instances. Official roadstr uses ODM_MANIFEST_SKUS with per-SKU ODM_MANIFEST_*_FILES; use this as an integration reference.
- The generator selected the manifest fragments and manifest_volcano but omitted the compatibility matrix. Keep the matrix as a reference until its build ownership is settled; do not install duplicate manifests blindly.

Initial extraction staging: of 2,619 generator entries, 2,591 match exact paths in all_files.txt; 28 do not (five duplicate logical ODM paths; 23 unqualified system-side entries). Nine of the latter also have an already-listed vendor counterpart. Keep only the 2,591 exact entries for a first candidate extraction, not a finished production list. No automatic remapping of system libraries, no disabling ELF checks, and no speculative fixups. Explicitly review source-built interfaces, APK/APEX signing, RC/VINTF ownership, and omitted dependencies before integrating generated output. The first generation belongs in a separate staging checkout using matching extract-utils and its normal Android host prebuilts.

This remains a non-buildable scaffold; no vendor generation or hardware validation has yet been performed.
