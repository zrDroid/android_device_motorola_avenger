#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0

from pathlib import Path
import runpy
import sys

if __name__ == '__main__':
    sys.argv.insert(1, '--regenerate_makefiles')
    runpy.run_path(
        str(Path(__file__).with_name('extract-files.py')),
        run_name='__main__',
    )
