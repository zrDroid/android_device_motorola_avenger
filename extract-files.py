#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0

from pathlib import Path

from extract_utils.fixups_blob import blob_fixup
from extract_utils.fixups_lib import lib_fixups
from extract_utils.main import ExtractUtils, ExtractUtilsModule

module = ExtractUtilsModule(
    'marvel',
    'motorola',
    lib_fixups=lib_fixups,
    blob_fixups={
        'vendor/lib64/android.hardware.biometrics.common.oem3.so': blob_fixup().binary_regex_replace(
            rb'android\.hardware\.biometrics\.common\.util\.so\x00',
            b'android.hardware.biometrics.common.oem3.so\x00',
        ),
        (
            'vendor/bin/hw/android.hardware.biometrics.face@1.0-service.face',
            'vendor/bin/hw/android.hardware.biometrics.fingerprint@2.1-goodixservice',
        ): blob_fixup().replace_needed(
            'android.hardware.biometrics.common.util.so', 'android.hardware.biometrics.common.oem3.so',
        ),
    },
    namespace_imports=[
        'device/motorola/marvel',
        'hardware/motorola',
        'hardware/qcom-caf/wlan',
        'hardware/qcom-caf/wlan/qcwcn',
        'vendor/qcom/opensource/commonsys-intf/display',
        'vendor/qcom/opensource/commonsys/display',
        'vendor/qcom/opensource/dataservices',
    ],
)

if __name__ == '__main__':
    # The current review tree contains manually reconciled ownership and
    # product-gated prebuilts. Generate the replacement in a staging checkout,
    # not over the active vendor repository.
    if (Path(module.vendor_path) / 'AUDIT.json').is_file():
        raise SystemExit(
            'Use a separate staging checkout with the A171WEH.36-31 dump; '
            'do not overwrite the audited RETEU vendor packaging.'
        )
    ExtractUtils.device(module).run()
