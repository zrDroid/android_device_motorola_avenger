#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

from extract_utils.fixups_lib import lib_fixups, lib_fixups_user_type
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)

namespace_imports = [
    'device/motorola/marvel',
    'hardware/motorola',
    'hardware/qcom-caf/sm8650',
    'hardware/qcom-caf/wlan/qcwcn',
    'hardware/qcom-caf/wlan',
    'vendor/qcom/opensource/commonsys/display',
    'vendor/qcom/opensource/commonsys-intf/display',
    'vendor/qcom/opensource/dataservices',
]

# The stock vendor and framework-side partitions contain separate instances
# of these libraries. Keep the original file names and use unique Soong
# names, following the Motorola LineageOS vendor-suffix convention.
libs_add_vendor_suffix = (
    'com.qualcomm.qti.dpm.api@1.0',
    'com.qualcomm.qti.imscmservice@2.0',
    'com.qualcomm.qti.imscmservice@2.1',
    'com.qualcomm.qti.imscmservice@2.2',
    'com.qualcomm.qti.uceservice@2.0',
    'com.qualcomm.qti.uceservice@2.1',
    'com.qualcomm.qti.uceservice@2.2',
    'com.qualcomm.qti.uceservice@2.3',
    'vendor.display.color@1.0',
    'vendor.display.color@1.1',
    'vendor.display.color@1.2',
    'vendor.display.color@1.3',
    'vendor.display.config@1.0',
    'vendor.display.config@1.1',
    'vendor.display.config@1.2',
    'vendor.display.config@1.3',
    'vendor.display.config@1.4',
    'vendor.display.config@1.5',
    'vendor.display.config@2.0',
    'vendor.display.postproc@1.0',
    'vendor.qti.data.mwqem@1.0',
    'vendor.qti.data.slm@1.0',
    'vendor.qti.diaghal@1.0',
    'vendor.qti.hardware.capabilityconfigstore@1.0',
    'vendor.qti.hardware.data.connection@1.0',
    'vendor.qti.hardware.data.connection@1.1',
    'vendor.qti.hardware.data.connectionfactory-V1-ndk',
    'vendor.qti.hardware.data.dataactivity-V1-ndk',
    'vendor.qti.hardware.data.dynamicdds@1.0',
    'vendor.qti.hardware.data.dynamicdds@1.1',
    'vendor.qti.hardware.data.flow@1.0',
    'vendor.qti.hardware.data.flow@1.1',
    'vendor.qti.hardware.data.iwlandata-V1-ndk',
    'vendor.qti.hardware.data.ka-V1-ndk',
    'vendor.qti.hardware.data.latency@1.0',
    'vendor.qti.hardware.data.lce@1.0',
    'vendor.qti.hardware.display.config-V1-ndk',
    'vendor.qti.hardware.display.config-V10-ndk',
    'vendor.qti.hardware.display.config-V11-ndk',
    'vendor.qti.hardware.display.config-V2-ndk',
    'vendor.qti.hardware.display.config-V3-ndk',
    'vendor.qti.hardware.display.config-V4-ndk',
    'vendor.qti.hardware.display.config-V5-ndk',
    'vendor.qti.hardware.display.config-V6-ndk',
    'vendor.qti.hardware.display.config-V7-ndk',
    'vendor.qti.hardware.display.config-V8-ndk',
    'vendor.qti.hardware.display.config-V9-ndk',
    'vendor.qti.hardware.dpmaidlservice-V1-ndk',
    'vendor.qti.hardware.dpmservice@1.0',
    'vendor.qti.hardware.dpmservice@1.1',
    'vendor.qti.hardware.embmssl@1.0',
    'vendor.qti.hardware.embmssl@1.1',
    'vendor.qti.hardware.fm@1.0',
    'vendor.qti.hardware.iop@2.0',
    'vendor.qti.hardware.limits@1.0',
    'vendor.qti.hardware.limits@1.1',
    'vendor.qti.hardware.mwqemadapter@1.0',
    'vendor.qti.hardware.perf@2.0',
    'vendor.qti.hardware.perf@2.1',
    'vendor.qti.hardware.perf@2.2',
    'vendor.qti.hardware.perf@2.3',
    'vendor.qti.hardware.qccsyshal@1.0',
    'vendor.qti.hardware.qccsyshal@1.1',
    'vendor.qti.hardware.qccsyshal@1.2',
    'vendor.qti.hardware.qseecom-V1-ndk',
    'vendor.qti.hardware.qseecom@1.0',
    'vendor.qti.hardware.qteeconnector@1.0',
    'vendor.qti.hardware.radio.am@1.0',
    'vendor.qti.hardware.radio.ims@1.0',
    'vendor.qti.hardware.radio.ims@1.1',
    'vendor.qti.hardware.radio.ims@1.2',
    'vendor.qti.hardware.radio.ims@1.3',
    'vendor.qti.hardware.radio.ims@1.4',
    'vendor.qti.hardware.radio.ims@1.5',
    'vendor.qti.hardware.radio.ims@1.6',
    'vendor.qti.hardware.radio.ims@1.7',
    'vendor.qti.hardware.radio.ims@1.8',
    'vendor.qti.hardware.radio.lpa@1.0',
    'vendor.qti.hardware.radio.lpa@1.1',
    'vendor.qti.hardware.radio.lpa@1.2',
    'vendor.qti.hardware.radio.qcrilhook@1.0',
    'vendor.qti.hardware.radio.qtiradio@1.0',
    'vendor.qti.hardware.radio.qtiradio@2.0',
    'vendor.qti.hardware.radio.qtiradio@2.1',
    'vendor.qti.hardware.radio.qtiradio@2.2',
    'vendor.qti.hardware.radio.qtiradio@2.3',
    'vendor.qti.hardware.radio.qtiradio@2.4',
    'vendor.qti.hardware.radio.qtiradio@2.5',
    'vendor.qti.hardware.radio.qtiradio@2.6',
    'vendor.qti.hardware.radio.uim@1.0',
    'vendor.qti.hardware.radio.uim@1.1',
    'vendor.qti.hardware.radio.uim@1.2',
    'vendor.qti.hardware.radio.uim_remote_client@1.0',
    'vendor.qti.hardware.radio.uim_remote_client@1.1',
    'vendor.qti.hardware.radio.uim_remote_client@1.2',
    'vendor.qti.hardware.radio.uim_remote_server@1.0',
    'vendor.qti.hardware.sigma_miracast@1.0',
    'vendor.qti.hardware.slmadapter@1.0',
    'vendor.qti.hardware.vpp@1.1',
    'vendor.qti.hardware.wifidisplaysession@1.0',
    'vendor.qti.ims.callcapability@1.0',
    'vendor.qti.ims.callinfo@1.0',
    'vendor.qti.ims.factory@1.0',
    'vendor.qti.ims.factory@1.1',
    'vendor.qti.ims.rcsconfig@1.0',
    'vendor.qti.ims.rcsconfig@1.1',
    'vendor.qti.ims.rcsconfig@2.0',
    'vendor.qti.ims.rcsconfig@2.1',
    'vendor.qti.imsrtpservice@3.0',
    'vendor.qti.imsrtpservice@3.1',
    'vendor.qti.latency@2.0',
    'vendor.qti.latency@2.1',
    'vendor.qti.latency@2.2',
    'vendor.qti.qccvndhal_aidl-V1-ndk',
    'vendor.qti.qesdhal@1.0',
    'vendor.qti.qesdhal@1.1',
    'vendor.qti.qesdhal@1.2',
    'vendor.qti.qspmhal-V1-ndk',
    'vendor.qti.qspmhal@1.0',
)

def lib_fixup_vendor_suffix(lib: str, partition: str, *args, **kwargs):
    if partition != 'vendor':
        return None

    return f'{lib}_vendor'


lib_fixups: lib_fixups_user_type = {
    **lib_fixups,
    libs_add_vendor_suffix: lib_fixup_vendor_suffix,
}

module = ExtractUtilsModule(
    'marvel',
    'motorola',
    lib_fixups=lib_fixups,
    namespace_imports=namespace_imports,
)

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
