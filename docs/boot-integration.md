# RETEU boot and SKU integration

Scope: XT2605-2 A171WEH.36-31 only. No product registration or build authorization in this change.

The AOSPDTGen kernel, DTB and DTBO hashes match all three corresponding entries in the separately verified kernel cohort at e801fd6ef91e47fb3984f8ffc750e3b59933b0ff:
- kernel: ca8f54a3c8f3570fd02549281060e12d436f131ce08dc2825978f154fcf70ee0
- DTB: da70456edd4a83ebeb5a22bd70acf991d1f5fd74b1276e5831bcd5e6a7700112
- DTBO: 17e45e5f4088270496e5babb7b717bf19bcda6cabb7a4e10812026c0688bc8f5

Reuse the previously audited A/B partition layout, boot header v4, separate recovery, stock GKI and both DLKM images, vendor boot load order and additional recovery modules. Do not retain the old raw-ELF copy exception, board API test override, global namespace workarounds, or unrelated hardware flags. Existing unlocked-development AVB configuration is retained from the previous bring-up and is not a production security policy. No changes to the verified prebuilt repository. The controller-only recovery hook is reused from the prior branch, not the complete OEM configfs implementation.

The fresh stock dump has only vendor/etc/vintf/manifest_volcano.xml as the vendor root manifest, four SKU manifests under vendor/odm/etc/vintf, and vendor/etc/vintf/compatibility_matrix.xml (vendor NDK and system SDK 34). Stock init.mmi.chipset.rc refers to ro.boot.product.vendor.sku=volcano. The device product therefore uses standard DEVICE_MANIFEST_SKUS and ODM_MANIFEST_SKUS rather than flattening the manifests. The physical nested ODM location is preserved. The vendor root manifest must be switched to EXTRACT_ONLY and the stock compatibility matrix added with EXTRACT_ONLY before generation of the production vendor tree; all four ODM manifests already have that flag. Keep the existing vendor and system_ext manifest fragments in staging until each provider has been resolved.

Pending: transfer the staged extraction config and blobs into the new branches, regenerate after ownership changes, import reviewed stock init files (AOSPDTGen did not include vendor/etc/init/hw scripts in its blob list), source-built interface selection, signing, SELinux, recovery services, product registration, and paired manifest pin. No ROM build or on-device validation was performed. No permissive policy or ELF check bypass added. This is a staged implementation, not a build-ready tree.
