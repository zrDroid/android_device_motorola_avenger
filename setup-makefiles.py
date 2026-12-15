#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0

from pathlib import Path
import runpy
import sys
import tarfile
import tempfile

from extract_utils.main import ExtractUtils

if __name__ == '__main__':
    if len(sys.argv) != 1:
        raise SystemExit('Usage: ./setup-makefiles.py')
    module = runpy.run_path(
        str(Path(__file__).with_name('extract-files.py'))
    )['module']

    # Generate with the real retained RETEU input files, without rewriting
    # their existing reviewed Android.bp, Android.mk or vendor Makefiles.
    stock = (Path(module.vendor_path) / 'proprietary').resolve()
    if not stock.is_dir():
        raise SystemExit(f'Missing retained RETEU input directory: {stock}')

    stage = Path(tempfile.mkdtemp(prefix='marvel-generated-vendor-'))
    (stage / 'proprietary').symlink_to(stock, target_is_directory=True)
    module.vendor_path = str(stage)
    module.vendor_rro_path = str(stage / 'rro_overlays')

    # The standard makefile-only path parses the selected inventory and
    # ELF dependencies. It does not extract, patch or clean the stock files.
    # Keep module.vendor_rel_path so generated PRODUCT paths stay canonical.
    sys.argv[1:] = ['--regenerate_makefiles']
    ExtractUtils.device(module).run()
    # Send the generated build definitions for review, not the proprietary
    # symlink or the original 1.7 GB payload.
    archive = stage.with_suffix('.tar.gz')
    with tarfile.open(archive, 'w:gz') as tar:
        for name in ('Android.bp', 'Android.mk', 'marvel-vendor.mk',
                     'BoardConfigVendor.mk'):
            tar.add(stage / name, arcname=name)
    print(f'Generated candidate packaging: {archive}')
