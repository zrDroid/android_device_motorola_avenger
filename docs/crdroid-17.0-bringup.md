# First crDroid 17.0 build: marvel RETEU

This review profile targets **XT2605-2 / MARVEL_RETEU, stock A171WEH.36-31**.
It does not cover other XT2605 variants. It is an unlocked development build
profile, not an update, release-signing or installation guide.

## Review stack

1. [Device #1](https://github.com/zrDroid/android_device_motorola_avenger/pull/1):
   pinned 6.1 GKI, paired DTB and DTBO, first-stage fstab, physical partition
   boundaries and both stock DLKM images. Final review keeps one early module
   tree in vendor_boot for normal boot and the dedicated kernel-less recovery.
2. [Vendor #1](https://github.com/zrDroid/android_vendor_motorola_avenger/pull/1):
   package the previously compared RETEU binary cohort through current
   Android 17 build rules. No stock archive or blob updates are part of either PR.
3. This Device integration PR stacks on #1. The local manifest selects both
   review changes. None of these draft changes needs to be merged to build the review stack. The
   downloadable review manifest may pin the device head; the repo template
   names its draft branch to avoid a self-referential commit hash.

## Builder inputs

Use [local_manifests/marvel.xml](../local_manifests/marvel.xml) by itself in
the marvel local manifest directory. The Android base manifest reviewed was
`crdroidandroid/android@260320e7853137808b41580593b20e2f7ca14e07`.
The overlay manifest adds the two marvel trees and Motorola hardware, and pins
the reviewed build and policy projects **without replacing their linkfiles or
groups**. Qualcomm's upstream picker supplies the SM8650 subtree for Volcano;
that mapping does not change `TARGET_BOARD_PLATFORM=volcano`. No source kernel
checkout, Evolution X patches, or common-source workarounds are needed for this
profile. The legacy extraction scripts in this tree are historical, not how
this pre-audited vendor tree is materialized. Do not regenerate the vendor tree
from those scripts; they still have donor paths and are not an equivalent export.

Use a separate builder source/local-manifest directory or otherwise isolate
this run from land and its source-modifying userscripts. The image copies all XML
files from its configured `LMANIFEST_DIR`; do not put land roomservice files
in this directory. This profile starts vanilla (no GApps) and userdebug.
The first development build is deliberately not release-signed.

```yaml
environment:
  BRANCH_NAME: "17.0"
  DEVICE_LIST: "marvel"
  BUILD_TYPE: "userdebug"
  WITH_GMS: "false"
  SIGN_BUILDS: "false"
  SRC_DIR: "/srv/src-marvel"
  LMANIFEST_DIR: "/srv/local_manifests-marvel"
```

With a builder checkout prepared manually, set `CALL_REPO_INIT=false` and
`CALL_REPO_SYNC=false` for the first run if you want to keep those exact
revisions. As the builder's ubuntu user, in that source root (e.g.
`/srv/src-marvel/17_0`), initialize/sync without starting a build:

```sh
mkdir -p .repo/local_manifests
cp /srv/local_manifests-marvel/marvel.xml .repo/local_manifests/
repo init -u https://github.com/crdroidandroid/android.git \
  -b 260320e7853137808b41580593b20e2f7ca14e07 -g default,-darwin --git-lfs
repo sync --current-branch --fail-fast
repo manifest -r -o /srv/marvel-first-build-revisions.xml
```

Then, in that same root, supply either a directory with the five named/verified
boot inputs or the original RETEU CFC ZIP (see [Phase 3A](phase-3a-reteu.md)).
When using a boot-input bundle, **extract it first**; it is not the OEM CFC ZIP.

```sh
python3 device/motorola/marvel/tools/prepare-reteu.py /srv/firmware/marvel-reteu-inputs
python3 device/motorola/marvel/tools/prepare-reteu.py --verify
```

This step writes only the ignored `prebuilt/reteu-a171weh.36-31/` directory and
fails closed on any mismatch. An existing builder `before.sh` can run these
commands if preparation is automated, but it must run before breakfast;
`pre-build.sh` is too late. Do not replace existing land hooks. The audited
builder image has Python and erofs-utils; its hook copy is refreshed at startup.

## What this profile selects

- `lineage_marvel` inherits the ARM64-only product and crDroid from
  `vendor/lineage`. Product launch 36
  (not 34), frozen Board First API 34, FCM 8, VNDK 34 and 4 KiB executable
  alignment are separate contracts. For the explicitly non-release userdebug
  build, use AOSP's test property override to expose the **measured** current
  Board API 34; do not lower product API or use this as a release waiver. The
  real stock `ro.vndk.version=34` selects `com.android.vndk.v34`.
- Stock is the normal provider for audio, graphics, Power, health, boot control,
  sensor, Wi-Fi, USB, vibrator, radio and associated configuration. Do not add a
  duplicate CAF replacement to fix one missing component. Allow the ROM CAS
  APEX to own the generic CAS service. Build separate recovery variants of the
  boot-control and health services. Keep standard HIDL service manager and
  allocator/memory compatibility packages that API-36 defaults no longer select.
- Normal and `volcano` VINTF build inputs express the same FCM-8 contract; the
  fallback does not bring back the borrowed Sun/RoadSTR definitions. Keep all
  four ODM SKUs (`bn`, `bnes`, `dn`, `dnes`) as distinct inputs, including
  stock overrides and StrongBox/Weaver conditions. Assemble the manifest with
  the generated sepolicy version, not the version from the OEM compiled policy.
- Policy generated from crDroid, QSSI, the Qualcomm Volcano paths, Motorola and
  the narrow device rules is the sole owner. No stock compiled CIL/context copies,
  permissive mode, generic property waivers, or unrelated allow additions.
  The OEM StrongBox selector has one exact boolean property label and its verified
  writer; this does not force the feature on any SKU. Stock FOD selection remains.
  The private EvoX HBM bridge and its interface/SystemUI patches are removed; optical HBM/enrollment still require verification.
- Both DLKM images are mounted first stage. Android init imports
  `init.qcom.rc -> init.target.rc -> init.qti.kernel.rc`; the retained OEM
  shell path loads system then vendor DLKM and has an actual
  `vendor.all.modules.ready` producer. No synthetic readiness or boot wait
  removal. Early/recovery module ordering and stock blocklists are retained.
  In recovery the 299-line request list contains one existing duplicate and
  three touch/FOD names remain blocked for automatic probing; do not treat the
  list as proof of touch on real hardware.
- No new global bypasses. The existing raw ELF CopyFiles allowance is still
  necessary for the unpacked OEM vendor payload. The bring-up does not globally
  waive duplicate rules, missing modules, ELF dependency checks or SELinux checks.

## Recovery USB

Use the standard crDroid recovery, not TWRP or OrangeFox. The only device init
hook selects configfs, exports the UDC named by the bootconfig, switches DWC3
to peripheral mode and waits briefly for the UDC before the generic `fs`
trigger. The controller actions match the `init.recovery.qcom.rc` unpacked
from RETEU A171WEH.36-31 `recovery.img` (SHA-256
`448034f54ba617dc735c91baf36c1277c30f81fe8b4cd259a3c1bc53d4b92319`) and the
[recovery reference controller hook](https://github.com/shripad-jyothinath/device_motorola_marvel-recovery/blob/e03a10c8ac7bb1ac04bb11696587d78b8f5ab06d/recovery/root/init.recovery.usb.rc#L46-L50).
The [standard crDroid recovery init](https://github.com/crdroidandroid/android_bootable_recovery/blob/497e86a601bd78409a6ab6bc7cea1b17d5bfde4a/etc/init.rc)
owns gadget configuration, IDs, ADB/sideload and fastbootd. No gadget override,
MTP, forced ADB mode or recovery touch shell fallback is installed. Phase 3A's
kernel, module lists, blocklists and recovery layout are unchanged. USB and
touch are not verified until tested on the handset.

## Verification and release gates

Verified off-device: the five pinned RETEU images and prepared asset hashes,
303-file early dependency closure including recovery, unchanged 109-line normal
load order, exact fstab and fixed partition values; GNU Make and Android 17
ckati evaluation of the scoped device/vendor Make fixture (2,543 unique direct
paths and the pinned crDroid CopyFiles guard); Android 17 Blueprint syntax; local XML manifest
expansion with repo including the upstream linkfiles; parsed APK/APEX/VINTF and
filesystem metadata inputs. All 88 Android-platform library basenames outside
the OEM vendor tree have a matching ARM64 VNDK34 core/SP/LLNDK entry; the other
four names are from DSP objects. That is a static basename check, not a loaded
linker namespace or symbol-version proof. See Vendor #1 for exact installed
path ownership and the scoped raw-library limitations.

The first source checkout should pass `breakfast marvel userdebug` and
`m nothing` before the full build. If either fails, fix the actual missing node
or duplicate rather than enabling a global workaround. No full Soong/Make graph
evaluation, ROM build or device test is claimed from the static checks here.
Check the assembled `selinux_policy` and `check-vintf-all` targets and inspect
the target-files ZIP before any device operation: per-SKU VINTF, actual APEX
and linker config, ELF dependency visibility, boot/init_boot/vendor_boot and
dedicated recovery composition, DTB/DTBO, AVB locations and indices, LP/slot
geometry, both DLKM hashes and load metadata.

Before device testing, confirm the handset's actual model, software channel,
build/kernel, boot slots and SKU properties against A171WEH.36-31. Run in
enforcing mode. First test boot completion, readiness properties, encryption
after reboot, display and USB/recovery/fastbootd; then Wi-Fi, calls/data, audio,
camera, charging, suspend, fingerprint and SKU-dependent KeyMint/StrongBox/eSE.
Some stock auxiliary Moto and Face ISV daemons lack equivalent source-policy
exec mappings; this is a bounded test risk, not a reason to grant wider access.
OTA and release signing remain separate acceptance gates. In particular,
the stock DLKM images in `IMAGES/` must not be lost during release signing.
