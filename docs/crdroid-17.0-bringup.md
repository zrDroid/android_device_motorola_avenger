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

Use [local_manifests/marvel.xml](../local_manifests/marvel.xml) with the
regular crDroid 17.0 manifest. It is additive to the regular land overlay
in a common checkout; replace older Marvel XMLs instead of loading both.
Do not restore the common Android source pins from the earlier review
snapshot. Qualcomm's upstream picker supplies the SM8650 subtree for
Volcano; no source kernel, Evolution X patches or global workaround is
required.

The paired RETEU kernel, DTB, DTBO, early modules and both complete DLKM
images arrive with the pinned prebuilt project under
`kernel/motorola/marvel-prebuilt/reteu-a171weh.36-31/`. Sync it before
`breakfast`; no firmware extraction or Python userscript is needed for the
build. See [the prebuilt verification and update steps](phase-3a-reteu.md#use-the-synced-reteu-boot-set).
The legacy extraction scripts are not how the reviewed Vendor Draft is
provided; do not regenerate that vendor tree from historical donor paths.

Use a separate, sequential builder invocation for `marvel` if its build
variant, GApps or hooks differ from land's. Keep the shared source and
manifest directories, but isolate device hooks and clean up their own
source edits before switching. The first RETEU review profile is vanilla
userdebug, with release signing off. Keep `CLEAN_AFTER_BUILD=false` for a
retained checkout. Record the actual revisions with
`repo manifest -r -o /srv/marvel-build-revisions.xml` after sync.

## Shared checkout: Marvel module isolation

The Marvel product alone sets `marvel.use_reteu_prebuilts` through its
inherited Vendor Makefile. All install-capable Marvel Vendor Blueprint modules
and the 11 Device GPS/overlay modules default to disabled when that
switch is unset or false. The preferred ELF replacements also retain
empty source lists in that case, so they cannot replace unselected-product
providers. The existing `TARGET_DEVICE` Make guards still own Make-side
registration. Manifest fragments (including nested QSPA), Widevine, link
targets and the enabled Marvel installation paths are unchanged.

If a land build reached installation with the earlier Vendor pin and the
output directory survived, sync both Marvel projects using the updated
manifest, then run `m installclean` once with the same land build product
(`Mi8937_4_19`), variant and `OUT_DIR` selected. Stop other builds first.
Use a separate command invocation. If the builder already deleted that
output directory, skip this step. This removes staging and packaged outputs,
not source or ccache. Do not repair the polluted output by editing the land
VINTF matrix or deleting a single fragment.

For verification, check `m nothing` separately in each product from the same
source checkout and inspect generated install rules by source path, not by
filename alone. For land, check that none of the relevant install edges
originates in the Marvel Device/Vendor directories and that its matching
source providers remain selected. For Marvel, check the 83 retained stock symlink paths (including shared owners), both
VINTF inputs, Widevine and the expected ELF provider replacements. Run
`m check-vintf-all` on clean land staging to exercise the failed check
directly. These full-tree checks are distinct from Blueprint property tests.

## What this profile selects

- `lineage_marvel` inherits the ARM64-only product and crDroid from
  `vendor/lineage`. Product launch 36
  (not 34), frozen Board First API 34, FCM 8, VNDK 34 and 4 KiB executable
  alignment are separate contracts. For the explicitly non-release userdebug
  build, use AOSP's test property override to expose the **measured** current
  Board API 34; do not lower product API or use this as a release waiver. The
  real stock `ro.vndk.version=34` selects `com.android.vndk.v34`.
- Stock is the normal provider for audio, graphics, Power, health,
  sensor, Wi-Fi, USB, vibrator, radio and associated configuration. BootControl
  uses the source Qualcomm normal and recovery variants: the RETEU V1 instance
  and normal RC are unchanged. Health remains RETEU in normal boot with a
  separate recovery variant. The ROM owns ClearKey and CAS, not RETEU Widevine. Keep standard HIDL service manager and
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

## Install graph and runtime checks after the Kati ownership fix

Use the paired Device and Vendor inputs, then run `m nothing` for Marvel to
regenerate both graphs without a ROM build. Run `m check-vintf-all` before
a flash decision. If older Marvel staging contains files from a previous
installation pass, run `m installclean` once for Marvel before inspecting
staging or target-files; a Kati-only failure does not install new artifacts.
Do not reset land or the common source checkout.

Expected packaging: one non-APEX ClearKey (AIDL V2), Widevine in the intact
RETEU APEX (AIDL V1), the separate RETEU WFD-HDCP instance, one normal and
one recovery BootControl in their respective images, and the stock normal
Health/WLAN/sensors/audio providers. Compare installed RC paths and HAL
instances in both vendor SKU profiles and check that ROM alternative RCs and
fragments for retained OEM providers are not packaged. Device acceptance:
check ClearKey playback, actual Widevine playback/security level, WFD where
available, Wi-Fi and hotspot operation, sensors, audio, charging, and
BootControl readback of current slot and successful state. Test an A/B
transition only in a separately authorized OTA run.

## Bluetooth Audio session libraries

The ROM retains the source variant graph (including system, host and the
source header exports); the two legacy RETEU session ELF libraries are
packaged separately in existing embedded ODM. Android's unmodified vendor
and SP-HAL linker namespaces look in `/odm/lib64` before `/vendor/lib64`.
The physical staged paths are `vendor/odm/lib64/libbluetooth_audio_session.so`
and `vendor/odm/lib64/libbluetooth_audio_session_aidl.so`. Stock Widevine and
Bluetooth HAL identities are unchanged. See the [paired Vendor notes](https://github.com/zrDroid/android_vendor_motorola_avenger/blob/d61a2d2925eec503a846856ba30f15593a13698c/README.md#bluetooth-audio-legacy-oem-private-abi)
for the ABI evidence and device tests. A Soong-only failure does not install
artifacts; `m nothing` is the next graph check, not an audio runtime test.

## Check both Kati install inputs

The Marvel BoardConfig opts out of exporting the unused CAF sm8650
display runtime to Make. It preserves the qualified Soong lookup and
all other Qualcomm exports. Stock display ownership, RFS link ownership
and the additional Make-copy overlaps are documented in the paired
Vendor Draft. The d61a2d2 report showed 75 duplicate direct Soong targets;
it did not compare the separate Make copy rules.

After `m nothing`, from the same Marvel lunch shell, compare the emitted
rules with effective Make copies without building an image:

```bash
product_out=$(get_build_var PRODUCT_OUT)
soong_out=$(get_build_var OUT_DIR)/soong
comm -12 \
  <(awk '/^[^#[:space:]$][^:]*:/ {p=$1; sub(/:$/, "", p); next}
          /^\t/ && p!="" {print p; p=""; next} {p=""}' \
          "$soong_out/installs-lineage_marvel.mk" | sort -u) \
  <(get_build_var PRODUCT_COPY_FILES | tr ' ' '\n' |
    awk -F: -v root="$product_out/" 'NF>=2 { print root $2 }' | sort -u)
```

Check the actual installed stock Composer, Allocator, Mapper, Gralloc,
Demura and init/manifest outputs; compare RFS/firmware and CneApp
`readlink` paths to RETEU, then test cold boot and display modes, GPU
rendering, camera preview, suspend/resume and the Bluetooth regression
checks on hardware. Successful Kati parsing is not a HAL runtime test.

## Secondary VINTF owners and full install graph

Preserve RETEU Thermal, USB port, NFC, Power, Tetheroffload and Vibrator;
use the equivalent source Memtrack and QSPA providers. See Vendor #1 for
the normal-mode ABI and init rationale. The only source subtree filter is
an exact Marvel thermal `Android.bp` exclusion; IPA uses the existing
Qualcomm device-specific opt-out. In particular, keep the same shared
tree, Recovery USB, ClearKey, Widevine, display and Bluetooth decisions.

On the `a6736a85` input, all 75 previously reported direct duplicates were
already gone. The additional eight repeats only appeared when VINTF macros
were expanded. A scoped ckati fixture reproduced the original errors,
including errors for duplicate rules not referenced by the default target;
the revised one-owner fixtures parse. The supplied Soong dump contains 173
VINTF macro calls and no ZIP-overlay install recipes. Make separately
expands effective copy rules, generated/assembled files and implicit image
outputs, which a Soong dump alone cannot establish.

The baseline intersection against the Vendor Make source is 316 concrete
paths; the static projection after these fixes leaves **275** (267 ELF
libraries, four executables and four other resources). They are not 275
confirmed double entries in a device image. Each surviving path still
conflicts at Kati if its copy is effective, even when the Soong module is
not selected. Raw-vs-raw duplicates are deduplicated by Kati; independent
header/host/system variants and same-path dependencies without a second
recipe are not install collisions. Exact SONAMEs alone are not ABI
evidence. The Face ISV camera NDK and Dolby/QTI Codec2 chains are examples
where a bulk switch would risk mixing private Android 14 and 17 interfaces.

### Evaluated Make copy list and residual conflicts

The supplied copy list matches the saved `ProductCopyFiles` in order.
Joining its 2,979 effective destinations with the matching
`a6736a85` install file confirms all 316 historic cross-graph overlaps.
The new vendor/device pair projects 41 repairs from the previous pass
and eight from this pass; 267 paths are still open (73 versioned AIDL
libraries, 135 HIDL interfaces/wrappers, 57 other native libraries, and
two executable/companion-library groups). This is a static projection,
not a successfully generated replacement graph.

A recipe emitted even for an unselected source module can still conflict
when Kati parses an unconditional CopyFiles recipe for the same path.
Conversely, an order-only dependency, a system/host variant at another
path, or a duplicate raw copy suppressed by Make is not another
installation recipe. Walking emitted dependencies from the recorded
requested packages corroborates ROM selection for the two newly
reconciled vendor libraries (binderdebug and libsparse); missing reach
from this partial graph does not prove a module is not installed.
The supplied install file had 173 checked VINTF install invocations
and no ZIP-overlay install recipes. The complete Make/Ninja graph was
not supplied.

Use the stock OTA script and Wi-Fi base config unchanged at their original
paths. Only the two device-specific alternate standalone Blueprint files
are excluded from the Marvel graph. No shared source files are modified.
The stock KeyMint feature version remains 300 (separate from StrongBox
SKU declarations). The ROM nonsecure KeyMint source recipe advertises
500 and must not be selected. See Vendor #1 for the other ownership
decisions.

#### Residual native follow-up

The next vendor revision scopes another twenty-one targets to one intended
owner: fourteen dynamically loaded RETEU HALs (including nine fallbacks), the stock AGM cplay pair, the
stock SG writer with the compiled-source SG library, and the compatible
source AIO, json-c and suspend vendor providers. The editable sources,
firmware pins and device-specific provider decisions are otherwise
unchanged. This leaves 246 of the original 267 open paths (73 versioned
AIDL, 124 HIDL/wrappers, 49 other native libraries). Both executable
paths are covered by the new provider declarations.

Use a fresh install graph and actual vendor-variant ELF metadata before
further substitutions. Of 73 AIDL paths, 36 compared frozen hashes
match; five of those still differ in declared AIDL dependencies, so a
matching top-level hash does not establish a safe native replacement.
The other 31 matching-hash paths are candidates for the next exact ABI
comparison, not an approved source-provider list. The legacy HIDL set
mixes generated Android and private QTI/ANT contracts with C++ wrappers,
utils and runtime-loaded implementations. Missing DT_NEEDED consumers
do not establish dead code (hals.conf, libhardware, HIDL passthrough,
APEX contents and dlopen still matter).

For review, retain the generated source/target provenance, product
roots, Kati output and existing ARM64 vendor symbol/version/NEEDED
data from the buildserver. The emitted Make recipes can conflict even
when neither module is selected for the final image. Verify land has no
Marvel install actions and the retained System and Host providers are
unchanged. This is a static proposal; no Kati/ROM/flash result is claimed.

Before a full build, regenerate both products' graphs on the paired
heads and compare evaluated copies, direct and generated recipes, and
their dependency closure. Remaining risks include the Face ISV camera
NDK, Dolby/QTI Codec2, the stock AGM cplay/tinycompress chain and
sg_write_buffer/libsgutils2 versus the emitted sg_read_buffer. An exact
AIDL hash is Binder protocol evidence, not proof of exported native
symbols or dependency ABI. Do not switch any of these in bulk, and
do not treat this draft as having passed `m nothing`.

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

## Selective RETEU extraction migration

The current packaging originated from a broad stock vendor-image import.
Do not continue adding generic Android ELF files to that copy list. The
first source-owned group comprises 107 public, versioned AIDL/HIDL
interfaces. The supplied December 14 graph contains an exact matching
Android vendor variant and a distinct system variant for every member;
the product now explicitly selects the vendor variant and drops its
raw copy. Hardware HALs and private Qualcomm/Motorola libraries are
unchanged. This projects 139 remaining intersections from the 246
observed in that graph, not a passed Kati run or a native ABI proof.

`proprietary-files.txt` now lists 2,521 selected A171WEH.36-31 input files,
including 191 custom-managed inputs. It is not the former roadstr list.
Ordinary native libraries are eligible for standard extract-utils package
generation; DSP copies retain their copy-only classification. The
custom-managed inputs use EXTRACT_ONLY because their reviewed
preferred-prebuilt, signing, RC/VINTF or remapped-destination rules are
still maintained separately. This list is a migration baseline, not a
claim that every retained file is indispensable.

The standalone `extract-files.py` no longer requires sm7750-common.
Generate the candidate vendor tree with the regular Android 17
extract-utils in a separate staging checkout and the normalized RETEU
dump (vendor/ and odm/ roots). Never regenerate directly over the
current audited vendor checkout: its reviewed package gates, custom
install paths, manifest assembly, symlinks, signing and board
configuration still need to be reconciled with the generated output.
The extractor deliberately refuses that overwrite while AUDIT.json is
present. Do not copy donor blobs or turn off ELF checks globally to
make the staged result build.

The selected source interfaces are the first actual migration step.
The generated replacement vendor tree and private-ABI dependency graph
have not been produced or validated here; the current local manifest
still pins the partially migrated, reviewed vendor tree. Preserve
Phase 3A, recovery, land isolation and stock hardware providers while
completing that transition. Do not launch a full ROM build on the
partially migrated graph just to rediscover the next known duplicate.

### Generate the actual native modules from the retained extraction

The next source-owned group contains 39 generated QTI display interfaces:
14 AIDL (config V1–V11, color, demura and postproc) and 25 HIDL
(display config, allocator, composer, mapper and mapperextensions).
Compared the retained ARM64 ELFs to the LineageOS sources selected by
the crDroid manifest: matching interface hashes and matching versioned
DT_NEEDED/imports. The supplied graph contains a vendor variant and
a separate system/system_ext variant for all 39. Keep the stock display
HALs and helpers. Composer3 V1 has a matching interface hash but
different imported Composer3 versions (stock V2, source V4); HIDL
composer 1.0 and mapper 2.0 lack matching interface-hash evidence.
Those three are not switched. This is still a static compatibility
check, not a compiled symbol or runtime test.

The selected inventory now has 2,482 entries and the active raw copy
list has 2,309 entries. The old 246-collision graph projects 100
unresolved paths after the two source-owned groups. Do not call this
a cleared install graph.

The retained repository already contains the original extraction.
From the Android checkout, with the updated device draft checked out,
run the existing standard setup entry point:

```bash
cd device/motorola/marvel
./setup-makefiles.py
```

This invokes the unmodified extract-utils makefile-only generator on
the selected list, with its normal library fixups and ELF dependency
generation enabled. It writes the candidate Android.bp, Android.mk,
marvel-vendor.mk and BoardConfigVendor.mk in a fresh temporary directory
printed at completion. The candidate uses canonical Marvel product
paths; the local proprietary symlink is just the read-only input for
generation. No full firmware dump, sync, ROM build or separate Android
checkout is required. The active vendor files are not regenerated in
place. The candidate files still need to be reconciled with the custom
providers, existing product isolation and preserved board configuration
before switching the active packaging.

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
