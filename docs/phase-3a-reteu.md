# Phase 3A: RETEU boot foundation for crDroid 17.0

This development branch starts at the audited device commit
[ae2627c](https://github.com/zrDroid/android_device_motorola_avenger/commit/ae2627c136ee4ac1a5f85e00756b98d6cb00a199).
It is not a ROM release, a flashing guide, or a claim that the complete product
builds. It targets the **XT2605-2 / marvel / RETEU A171WEH.36-31** evidence set.
No source kernel, HAL substitution, API-level change, new BUILD_BROKEN setting,
or changes to common ROM sources are part of 3A.

## Use the synced RETEU boot set

The Marvel manifest selects one audited prebuilt commit at
`kernel/motorola/marvel-prebuilt`. The inputs used by BoardConfig are under
its `reteu-a171weh.36-31/` directory. Normal builds require neither
Motorola's CFC ZIP nor a Python firmware-preparation step. If inputs are
missing, check the manifest and sync that project before `breakfast`.
The repository is private: grant the builder account read access and use its
normal Git credentials outside the manifest.

The input/output pins and original source locator are unchanged in the
[lock file](../tools/reteu-a171weh.36-31.json). For an independent check:
from the prebuilt repo root compare `sha256sum SHA256SUMS` to
`output_manifest_sha256` in the device lock, then run
`( cd reteu-a171weh.36-31 && sha256sum --strict -c ../SHA256SUMS )`.
The Git pin selects the tested tree; the `.verified` file alone does not
prove the content. The separate device-side kernel header tarball is not
part of this change. Do not initialize the old Evolution project list or
add an SM7750 kernel source checkout.

## Preparing a future cohort (maintainers only)

From this device checkout, on a host with Python 3.11+, liblz4.so.1 and
erofs-utils (fsck.erofs with extract support):

    python3 tools/prepare-reteu.py /path/to/stock-CFC.zip --output /path/to/staging
    python3 tools/prepare-reteu.py --output /path/to/staging --verify

The current script accepts only the stock set in the current lock. For a
firmware update, separately verify the new SKU, inputs, signatures and
output hashes, and update the lock and the versioned directory as one
reviewed change. A directory with the five exact locked images can be
used in place of the CFC ZIP. Keep the validation tooling out of regular
build hooks. Do not publish a new payload until its redistribution and
corresponding-source obligations have been reviewed.

## Why these changes

- **GKI and DT:** the RETEU boot kernel is Google GKI 15601211
  (6.1.157-android14-11-ga8b0b542991e-ab15601211). The only DTB input is extracted
  from that same vendor_boot; the same donor supplies the DTBO. Keep crDroid's
  standard boot, init_boot and vendor_boot generation, not stock boot images
  with old vbmeta. Bootconfig keeps the RETEU setup including protected VM off,
  with no normal-boot early ADB or fatal-panic override.
- **Module ownership:** keep the 294 unchanged early modules, the ordered
  109-module stock normal load list, and the stock early blocklist. The
  dedicated A/B recovery excludes the kernel, as on RETEU and in
  [AOSP's generic boot configuration](https://source.android.com/docs/core/architecture/partitions/generic-boot#option-2).
  The device uses the GKI from boot and one early module tree from vendor_boot.
  The original draft placed module metadata in both ramdisks; vendor_boot is
  unpacked after recovery, so it could replace recovery's extended load list
  and dependency metadata. Instead vendor_boot carries all 303 early modules
  and one generated depmod closure. The nine touch/input modules are appended
  only to the 290-module stock recovery load list, not the normal list. crDroid
  uses its ordinary depmod rules with stripping disabled. Preserve the USB
  config, fastbootd and recovery touch fallback. The 292 vendor and 60 system
  DLKM module files and all their filesystem metadata, load lists, blocklists
  and footers stay intact by copying the full verified EROFS images. Do not mix
  with the old external module tree or flatten the versioned system_dlkm directory.
- **Fstab/storage:** use the measured RETEU first-stage fstab, also selected by
  recovery. ODM is inside vendor, not a logical partition. F2FS metadata and
  wrapped-key FBE/metadata-encryption, ext4 modem mount, firmware mounts,
  physical slot flags, and EROFS/ext4 alternatives are stock-derived. The
  separate installation of vendor/etc/fstab.qcom in the reviewed vendor fork
  is already byte-equivalent and is not modified here. TWRP metadata, modem and
  encryption fields are aligned; this does not prove TWRP decryption on device.
- **Geometry:** the GPT DTBO cap is 34,603,008 B; physical super is 23,622,320,128 B.
  Boot/vendor_boot remain 96 MiB each, init_boot 8 MiB and recovery 128 MiB.
  Keep the existing smaller virtual-A/B group budget (21,470,642,176 B), not a
  new allocation to the physical limit. The group contains product, system,
  system_ext, vendor and both DLKMs, not ODM. No GPT, pvmfw, modem or persistent
  firmware change is made. Actual target-files geometry and snapshot headroom
  are still acceptance gates.
- **AVB:** this is the existing Motorola-style **unlocked development**
  convention (test keys / flags 3), not release signing or a relock path.
  Keep the ROM-owned vbmeta_system child (location 2, system/system_ext/product).
  The parent rollback reference is RETEU index 9; verify effective device
  indices before a future install. Both raw DLKM footers contain unsigned
  hashtree descriptors; the new ROM parent includes them, not the stock parent
  signature. The vendor fork supplies a standalone vendor test key with no
  rollback index/location. For this device the key is cleared after the vendor
  BoardConfig include, leaving vendor's hashtree footer policy but including its
  descriptor in the parent instead of requesting an incomplete extra chain.
  See [Motorola/Kalama AVB convention](https://github.com/crdroidandroid/android_device_motorola_sm8550-common/blob/533344d6c1141ad0ba9d7c0ec0d28f9630156929/BoardConfigCommon.mk#L207-L225).

## What was checked without an Android build

- Reused the Phase 1/2 audited archive/member, AVB descriptor, GPT, LP and module
  evidence. Materialized from the five exact donor inputs; all input/output
  pins verified. A same-size altered DTBO was rejected, with no output tree.
  The sparse-member reader's RAW/FILL and in-extent DONT_CARE rejection were
  exercised separately on a ZIP fixture. No complete 10.43 GB archive was
  reassembled or downloaded to repeat the offline evidence.
- A GNU Make harness parsed the active BoardConfig and verified the expected
  module counts, layout, DLKM hooks and key ownership (including the vendor
  BoardConfig values). The missing-preparation guard failed closed.
- Host depmod on the extracted unstripped early modules reproduced the normalized
  dependency list/order for all 294 files and the same 976 aliases and 15 softdep
  records. The touch module dependencies resolve within the 303-file early
  set. The follow-up verified the Make settings against a 294+9-module fixture
  and checked Android 17 init's mode-specific list selection, without building
  or unpacking generated images.
- Both DLKM hashtrees verified offline. A local AVB metadata-only fixture imported
  both descriptors. Refooting only a temporary DTBO copy kept its 598,151-byte
  active container byte-identical and fit the measured 33 MiB partition.
- Fstab equals the verified RETEU first-stage file; syntax/diff hygiene and the
  A/B partition list were checked without assembling a ROM.

## Prerequisites and follow-up gates

1. Confirm actual stock model/channel, fingerprints, OTA/slot state and storage
   layout on the handset. The source layout is not authorization to flash or to
   reuse stock encrypted data with a custom ROM.
2. Before a separately authorized build, finish the later vendor/product work.
   The current conventional vendor fork (b3195cf) logically owns an explicit
   /vendor/lib/modules symlink via marvel_vendor_symlink_06. crDroid Make also
   emits the same link when a vendor DLKM image is present. Retain one generator
   (prefer Make's) when reconciling that vendor tree; do not remove the required
   link or use BUILD_BROKEN to hide ownership. Verify installed /system/lib/modules,
   /vendor/lib/modules and the first-/second-stage fstab owners. Existing
   HAL/API/policy differences are not fixed here.
3. Verify eventual target-files: physical sizes, LP extents/snapshot budget,
   sole DTB, both prebuilt DLKM hashes in IMAGES/, new AVB parent/child descriptors,
   and unpacked recovery/vendor_boot composition: kernel-less recovery,
   one early module tree in vendor_boot, 109 normal and 299 recovery entries,
   unchanged blocklist and complete depmod closure. Check recovery touch, USB
   and fastbootd. Still no claim of runtime boot, FBE, OTA or hardware tests.
4. Production signing is a separate blocker: the pinned
   [sign_target_files_apks](https://github.com/crdroidandroid/android_build/blob/7e64a10addedeafe99bb2d7563fdcd042c485243/tools/releasetools/sign_target_files_apks.py#L740-L746)
   discards IMAGES/ before regenerating it, while the
   [DLKM Make hooks](https://github.com/crdroidandroid/android_build/blob/7e64a10addedeafe99bb2d7563fdcd042c485243/core/Makefile#L7074-L7093)
   put these prebuilts there. Verify explicit preservation or reproducible
   reconstruction before producing a signed release. No recipe here disables
   or replaces release checks.
