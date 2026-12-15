# RETEU vendor extraction — staging result v2

Target: XT2605-2 A171WEH.36-31. Operator ran the checkout's standard Python extract-utils; no ROM build or hardware validation has occurred.

The uploaded v2 archive was inspected programmatically:
- 2,591 extraction entries, four SKU manifests marked EXTRACT_ONLY.
- 1,813 generated named Soong modules and 1,813 PRODUCT_PACKAGES entries.
- 122 duplicate names in v1, zero in v2. Vendor suffixes and partition-sensitive library fixups preserve file names; three Adreno root-path entries use MODULE_SUFFIX=_root pending symlink verification.
- 258 distinct external shared-library dependency names. These are not established missing build modules. Compare against source implementations and stock before choosing providers.
- In particular, stock has vendor/lib64/libgui_vendor.so, vendor/lib64/libprotobuf-cpp-{full,lite}-21.7.so and system/system/lib64/vendor.qti.diaghal-V1-ndk.so. Their ownership/provider remains to be resolved, not automatically copied. The official Motorola sm8750-common extraction list and fixups are useful references.
- All eight generated APK imports use platform certificates. Review intended signing and required JNI links against actual stock and working references; Widevine APEX is a separate generated prebuilt.
- Six generated check_elf_files:false entries are DSP libraries; the naming fix itself did not add DISABLE_CHECKELF.
- No binary modifications claimed or tested here. Do not equate name uniqueness with build success.

## Reproducibility

SHA-256 of uploaded marvel-vendor-configs-v2.tar.gz:
`4b2e08d62a698d5654974678416b237cb061f573c3f0e526e7931422f24bd630`.

| Path relative to staging | SHA-256 |
| --- | --- |
| device/motorola/marvel/extract-files.py | e8dff81f40efebc3bc1f72a3e4a693a7f4f645951f9df3f1675f6362dc225972 |
| device/motorola/marvel/proprietary-files.txt | c6ad9f7776766b5ce2d92521ef350ef1b722a8e4482d989d84e9075215cc7bf5 |
| vendor/motorola/marvel/Android.bp | 867704a31b918e97937ad8c73454112ffcff825cf6493ce61dec173da2cedc21 |
| vendor/motorola/marvel/Android.mk | 7a5e9b2a048ce3b454ca66d2be7775eaf808c0dac69b680a5deeb072ca08eb0 |
| vendor/motorola/marvel/BoardConfigVendor.mk | 31932b8ede523a06046fb6287bdaf6495bf50508dd849cb619aec7ea7d61bdec |
| vendor/motorola/marvel/marvel-vendor.mk | a40548adddd84e03f8e13542b452785454062bf43e2486ce59fec469e4070da2 |

The actual extraction files and vendor output remain in the operator staging checkout. This report is not a production vendor import. Keep the staging output intact while resolving hardware integration, source-built interfaces, signing, symlinks, and boot assets.
