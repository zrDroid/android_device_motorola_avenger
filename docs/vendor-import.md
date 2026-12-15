# V4 vendor import

Operator import: zrDroid/android_vendor_motorola_avenger at 13c0b8fa290952d764462ad375e15cc9a8c8add1.
Git tree: 0269028b1e9e33bfe7795fef357b1ca3eb1ea01e.
The recursive Git tree was complete (not truncated). The 2,655 expected extraction destinations exactly match the 2,655 proprietary files; zero absent and zero extra. This is path coverage, not an independent binary hash comparison to the stock dump.

Generated Android.bp (blob fe92145f1ad3af1b76cc5085301ed2bd8c0f04c2): 53,986 lines, 1,862 named modules, zero duplicate names in this file. Generated marvel-vendor.mk has no exact duplicate of the device's 34 source feature XML destinations. Stock BootControl and ClearKey files removed as intended. No build was performed and cross-project module collisions remain untested.

Stock vendor manifest target-level 8 and sepolicy version 34.0; device compatibility matrix vendor NDK/system SDK 34. The selected boot input remains unchanged. The manifest now pins the vendor commit and the current LineageOS Motorola hardware commit 4fcb1704f4c7fbec704a16386c6f4dfc7c1583fa.

Concrete remaining ELF providers include libgui_vendor, libprotobuf-cpp-full-21.7, libprotobuf-cpp-lite-21.7, and vendor.qti.diaghal-V1-ndk. The first three files exist in the old RETEU vendor branch, but their transfer/ownership is not yet resolved. External dependencies also include normal Android interfaces and standard libraries; they are not all missing. The current generator lacks the standard upstream library fixups, which should be considered against the actual crDroid source version. All eight APK imports use platform certificates. Device-specific SELinux and filesystem configuration, the remaining APK dependencies, runtime properties, and source module availability are open.

No further vendor extraction was requested for this commit. No ROM build, flash, or merge.
