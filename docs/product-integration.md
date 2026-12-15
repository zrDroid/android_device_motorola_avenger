# Product integration (staging)

Product name lineage_marvel follows the existing crDroid build naming. Product registration and the local manifest reuse the previous device entry without its product-wide source exclusion rules. The manifest points to the companion seventeen branch until the generated vendor is imported and pinned; it is not ready for repo sync/build on the production checkout yet.

The two RETEU RROs are reused from the previous bring-up with the obsolete marvel/use_reteu_prebuilts gate removed. Their product-only installation limits their scope; geometry is for XT2605-2, not verified on other SKUs.

The selected properties are present in the AOSPDTGen-generated stock property files. Keep identity, OEM app defaults and broad performance overrides out of this initial product. The standard feature XMLs correspond to paths in the stock inventory, using source implementations as in official Motorola sm8750-common. The ten sensor declarations retain the volcano SKU directory. Source file availability in the actual crDroid checkout remains untested.

The extraction list remains V4 (2,655 candidate paths). The actual generated proprietary tree is on the operator's server and cannot be committed by this connector from the uploaded configuration archives alone. Import it before considering build readiness.

Open: filesystem AIDs/capabilities and device-specific SELinux rules, source-vs-prebuilt module ownership and external ELF providers, APK/APEX signing, symlinks, and complete stock runtime properties. No ROM build or flash, no merge. No claim of buildability or hardware validation.
