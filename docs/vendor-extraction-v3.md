# Staging extraction v3

The exact v2 proprietary list and extraction script were reconstructed from the uploaded candidate list and verified byte-for-byte against the operator v2 archive by Git blob IDs (list 6c7bfb7a814c86be367eaf4e63a33e2457eff84b; script 13d12701558b24a4b1d0b6d86a5c303efcd6c0d6). The generated header misidentified the stock donor; this has been replaced with the verified XT2605-2 RETEU A171WEH.36-31 provenance.

Changes from v2:
- Preserve the 119 vendor suffixes, three Adreno suffixes and four ODM EXTRACT_ONLY flags. No new binary fixups.
- Mark manifest_volcano.xml EXTRACT_ONLY, add compatibility_matrix.xml EXTRACT_ONLY. Both are now owned by standard product VINTF rules in device.mk.
- Add the 15 stock vendor/etc/init/hw files missing from the AOSPDTGen list, including init.qcom.rc, init.target.rc and the Motorola init chain. The stock file inventory contains all 15. Do not copy the recovery init script here; recovery has its own existing controller-only hook.
- 2,607 unique extraction source paths. New input files require a regular extraction run from the existing normalized dump, not just makefile regeneration.

This is a candidate for the next staging extraction. It has not yet been executed against the remote operator's dump. It does not resolve source-built HAL ownership, external library providers, symlinks, signing, SELinux or the full product configuration. No ROM build, flash or merge.
