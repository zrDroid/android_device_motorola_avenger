#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Materialize the pinned RETEU boot assets, without building or flashing a ROM."""

import argparse
import ctypes
import hashlib
import json
from pathlib import Path
import re
import shutil
import stat
import struct
import subprocess
import tempfile
import zipfile

HERE = Path(__file__).resolve().parent
LOCK = json.loads((HERE / "reteu-a171weh.36-31.json").read_text())
OUTPUT = HERE.parent / "prebuilt" / "reteu-a171weh.36-31"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def verify(path, spec):
    require(path.is_file() and path.stat().st_size == spec["bytes"], f"{path.name}: wrong size or missing file")
    require(digest(path) == spec["sha256"], f"{path.name}: wrong SHA-256")


def align(n, block=4096):
    return (n + block - 1) // block * block


def get_exact(stream, n):
    b = stream.read(n)
    require(len(b) == n, "truncated archive member")
    return b


def sparse_extent(zip_file, member, spec, output):
    """Read only one logical extent from a pinned sparse chunk; discard other data."""
    lower = spec["offset"]
    upper = lower + spec["bytes"]
    next_byte = lower
    with zip_file.open(member) as src, output.open("wb") as out:
        magic, major, minor, fh, ch, block, blocks, count, _ = struct.unpack("<IHHHHIIII", get_exact(src, 28))
        require((magic, major, minor, fh, ch, block) == (0xED26FF3A, 1, 0, 28, 12, 4096), "unsupported sparse header")
        pos = 0
        for _ in range(count):
            kind, _, nblocks, size = struct.unpack("<HHII", get_exact(src, 12))
            length = nblocks * block
            end = pos + length
            a, b = max(pos, lower), min(end, upper)
            if kind == 0xCAC1 and size == 12 + length:
                # Read sequentially, including nonselected data, so ZIP validates member CRC.
                for start in range(pos, end, 1 << 20):
                    data = get_exact(src, min(end - start, 1 << 20))
                    lo, hi = max(start, a), min(start + len(data), b)
                    if hi > lo:
                        require(lo == next_byte, "hole in selected RAW extent")
                        out.write(data[lo-start:hi-start])
                        next_byte = hi
            elif kind in (0xCAC2, 0xCAC3) and size == (16 if kind == 0xCAC2 else 12):
                fill = get_exact(src, 4) if kind == 0xCAC2 else None
                if b > a:
                    require(fill is not None and a == next_byte, "unwritten DONT_CARE block in selected extent")
                    out.write(fill * ((b-a)//4))
                    next_byte = b
            elif kind == 0xCAC4 and size == 16 and nblocks == 0:
                get_exact(src, 4)
            else:
                raise ValueError(f"{member}: unsupported sparse record {kind:#x}")
            pos = end
        require(not src.read(1) and pos == blocks * block and next_byte == upper, "incomplete sparse member or selected extent")
    verify(output, spec)


def import_inputs(source, tmp):
    if source.is_dir():
        result = {name: source / name for name in LOCK["inputs"]}
        for name, path in result.items():
            verify(path, LOCK["inputs"][name])
        return result

    require(source.stat().st_size == LOCK["archive"]["bytes"], "CFC archive size differs from pinned RETEU")
    result = {}
    with zipfile.ZipFile(source) as archive:
        for name, spec in LOCK["inputs"].items():
            dest = tmp / name
            if "member" in spec:
                member = spec["member"]
                info = archive.getinfo(member)
                require(f"{info.CRC:08x}" == spec["crc32"], f"{member}: wrong CRC in directory")
                sparse_extent(archive, member, spec, dest)
            else:
                require(archive.getinfo(name).file_size == spec["bytes"], f"{name}: wrong declared size")
                with archive.open(name) as src, dest.open("wb") as out:
                    shutil.copyfileobj(src, out)
                verify(dest, spec)
            result[name] = dest
    return result


def uncompress_legacy_lz4(data):
    require(data[:4] == b"\x02\x21\x4c\x18", "unexpected vendor ramdisk compression")
    decompress = ctypes.CDLL("liblz4.so.1").LZ4_decompress_safe
    decompress.argtypes = [ctypes.c_char_p, ctypes.c_void_p, ctypes.c_int, ctypes.c_int]
    decompress.restype = ctypes.c_int
    scratch = ctypes.create_string_buffer(8 << 20)
    cursor = 4
    result = bytearray()
    while cursor < len(data):
        require(cursor + 4 <= len(data), "truncated LZ4 block header")
        size = struct.unpack_from("<I", data, cursor)[0]
        cursor += 4
        require(0 < size <= len(data)-cursor, "invalid LZ4 block")
        count = decompress(data[cursor:cursor + size], scratch, size, len(scratch))
        require(count > 0, "cannot decompress stock vendor ramdisk")
        result.extend(scratch.raw[:count])
        cursor += size
    return bytes(result)


def newc_regular_files(buf):
    pos = 0
    names = set()
    while pos + 110 <= len(buf):
        require(buf[pos:pos + 6] in (b"070701", b"070702"), "invalid cpio header")
        fields = [int(buf[pos+6+i*8:pos+14+i*8], 16) for i in range(13)]
        size, name_size = fields[6], fields[11]
        offset = pos + 110 + name_size
        require(name_size > 0 and offset <= len(buf) and buf[offset-1] == 0, "invalid cpio name")
        name = buf[pos+110:offset-1].decode("ascii").removeprefix("./")
        if name == "TRAILER!!!":
            return
        start = align(offset, 4)
        require(name not in names and start+size <= len(buf), "duplicate or truncated cpio member")
        names.add(name)
        if stat.S_ISREG(fields[1]):
            yield name, buf[start:start + size]
        pos = align(start + size, 4)
    raise ValueError("stock vendor ramdisk: missing cpio trailer")


def extract_boot(inputs, out):
    with inputs["boot.img"].open("rb") as f:
        hdr = get_exact(f, 4096)
        ksize, ramdisk = struct.unpack_from("<2I", hdr, 8)
        require(hdr[:8] == b"ANDROID!" and struct.unpack_from("<I", hdr, 40)[0] == 4 and not ramdisk, "unexpected GKI boot header")
        (out / "kernel").write_bytes(get_exact(f, ksize))
    with inputs["vendor_boot.img"].open("rb") as f:
        hdr = get_exact(f, 4096)
        version, page = struct.unpack_from("<2I", hdr, 8)
        ramdisk = struct.unpack_from("<I", hdr, 24)[0]
        header, dtb = struct.unpack_from("<2I", hdr, 2096)
        tablesize, count, entrysize = struct.unpack_from("<3I", hdr, 2112)
        require(hdr[:8] == b"VNDRBOOT" and (version, page, header, tablesize, count, entrysize) == (4, 4096, 2128, 108, 1, 108), "unexpected vendor boot header")
        table = align(header) + align(ramdisk) + align(dtb)
        f.seek(table)
        require(struct.unpack("<3I", get_exact(f, 12)) == (ramdisk, 0, 1), "unexpected stock vendor ramdisk fragment")
        f.seek(align(header) + align(ramdisk))
        (out / "dtb").mkdir()
        (out / "dtb" / "marvel.dtb").write_bytes(get_exact(f, dtb))
        f.seek(align(header))
        early = out / "vendor_boot"
        early.mkdir()
        for name, data in newc_regular_files(uncompress_legacy_lz4(get_exact(f, ramdisk))):
            match = re.fullmatch(r"lib/modules/([A-Za-z0-9_.-]+)", name)
            if match:
                (early / match[1]).write_bytes(data)
        require(len(list(early.glob("*.ko"))) == 294, "incomplete first-stage module set")
    # Keep the CFC DTBO container/footer as input; Android adds the ROM footer later.
    shutil.copyfile(inputs["dtbo.img"], out / "dtbo.img")


def item_manifest(out):
    files = sorted(p for p in out.rglob("*") if p.is_file() and p.name != ".verified")
    return "".join(f"{digest(p)}  {p.relative_to(out).as_posix()}\n" for p in files)


def check_output(out):
    require(out.is_dir(), f"missing {out}; run preparation first")
    require(not any(p.is_symlink() for p in out.rglob("*")), "unexpected symlink in generated assets")
    require(hashlib.sha256(item_manifest(out).encode("ascii")).hexdigest() == LOCK["output_manifest_sha256"],
            "output contains missing, extra or changed files; reprepare from the pinned input")
    print(f"Verified A171WEH.36-31 inputs for BoardConfig: {out}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", nargs="?", type=Path, help="pinned CFC ZIP, or directory of exact verified inputs")
    parser.add_argument("--verify", action="store_true", help="check prepared files without re-extracting")
    parser.add_argument("--output", type=Path, default=OUTPUT)
    args = parser.parse_args()
    require(args.verify != bool(args.source), "supply either a source or --verify")
    out = args.output.resolve()
    if args.verify:
        stamp = out / ".verified"
        require(stamp.is_file() and stamp.read_text(encoding="ascii").strip() == LOCK["output_manifest_sha256"], "missing or wrong preparation stamp")
        check_output(out)
        return
    require(not out.exists(), f"{out} already exists; use --verify or choose a fresh --output")
    out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix=".prepare-reteu-", dir=out.parent) as temp:
        tmp = Path(temp)
        inputs = import_inputs(args.source.resolve(), tmp)
        stage = tmp / "ready"
        stage.mkdir()
        extract_boot(inputs, stage)
        for part in ("vendor_dlkm", "system_dlkm"):
            shutil.copyfile(inputs[part + "_a.img"], stage / (part + ".img"))
        # Existing recovery-only input modules, not pulled into the normal boot ramdisk.
        vendor = tmp / "vendor_dlkm"
        subprocess.run(["fsck.erofs", f"--extract={vendor}", str(stage / "vendor_dlkm.img")], check=True)
        recovery = stage / "recovery"
        recovery.mkdir()
        for name in LOCK["recovery_modules"]:
            shutil.copyfile(vendor / "lib" / "modules" / name, recovery / name)
        check_output(stage)
        (stage / ".verified").write_text(LOCK["output_manifest_sha256"] + "\n", encoding="ascii")
        stage.rename(out)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, RuntimeError, subprocess.CalledProcessError, zipfile.BadZipFile) as e:
        raise SystemExit(f"prepare-reteu: {e}") from e
