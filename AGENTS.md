# Marvel bring-up instructions

Scope: Motorola Edge 70 Fusion family (marvel / avenger), crDroid 17.0 device and associated vendor/boot integration. The current hardware validation target is XT2605-2 RETEU (Power). Do not assume other variants are validated.

## Priorities

Stability → Correctness → Performance → Features. KISS. Fix root causes with evidence. Keep investigation and verification proportionate; avoid redundant preflight checks.

## Reuse → Adapt → Implement

- This is a port to an already supported device family, not a greenfield hardware bring-up.
- Prefer existing, working device, vendor, kernel and hardware sources. Prefer compatible LineageOS/crDroid implementations, including unofficial sources when credible; other ROM sources (including Evolution X) are valid references, not mandatory bases. Choose by demonstrated compatibility, maturity, and minimal adaptation, not ROM name alone.
- Before writing new hardware integration, inspect comparable working Motorola/Qualcomm device trees (especially the same platform, Android generation and HAL versions) and existing upstream hardware implementations. Reuse or minimally adapt proven solutions for HALs, VINTF, SELinux, build integration, fingerprint/display, and recovery.
- Treat marvel as a shared device family where evidence permits. Prefer a common tree and vendor baseline with SKU-specific settings only for demonstrated differences. Do not equate the shared codename with proven binary or flash compatibility.
- Retain the verified matching XT2605-2 stock boot/kernel/DTB/DTBO/module cohort and partition constraints unless evidence supports a change. Do not cross-flash regional firmware merely to test an assumption.
- Review existing local deviations against working references when relevant. Retain justified fixes, remove unnecessary workarounds, and avoid wholesale rewrites or reverting tested behavior without evidence.
- Implement new components only when no suitable existing solution is available and a concrete blocker requires it. No speculative reverse engineering, new diagnostic infrastructure, or broad disassembly when a targeted comparison or existing implementation suffices.
- Pin relevant source revisions, record the reason for material deviations, and run only necessary checks. Distinguish build success from on-device validation.

## Change control

Keep changes small and reviewable. Follow any applicable instructions in other repositories. No ROM build, flash, or merge without explicit user approval.
