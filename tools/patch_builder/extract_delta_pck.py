#!/usr/bin/env python3
"""
Создаёт компактный дельта-PCK (Godot 4.6 PCK v3) из двух полных экспортов:
base.pck (базовый билд игры, например patch_v1.8.0.pck) и new.pck (новый полный экспорт).
В выходной delta.pck попадают только добавленные или изменившиеся файлы
(со всеми оригинальными .gdc / .gd.remap / .scn / .tscn.remap).
"""
import hashlib
import os
import struct
import sys

PACK_REL_FILEBASE = 2


def read_pck_index(path: str):
    with open(path, "rb") as f:
        header_fixed = f.read(40)
        magic, pck_ver, maj, min_, patch, flags = struct.unpack("<4sIIIII", header_fixed[:24])
        if magic != b"GDPC":
            raise ValueError(f"{path}: invalid PCK magic {magic!r}")
        if pck_ver < 3:
            raise ValueError(f"{path}: unsupported PCK version {pck_ver} (expected >= 3)")
        file_base, dir_offset = struct.unpack("<QQ", header_fixed[24:40])
        f.seek(0)
        full_header = f.read(file_base)
        rel_base = file_base if (flags & PACK_REL_FILEBASE) else 0

        f.seek(dir_offset)
        (count,) = struct.unpack("<I", f.read(4))
        entries = {}
        for _ in range(count):
            (plen,) = struct.unpack("<I", f.read(4))
            epath = f.read(plen).rstrip(b"\x00").decode("utf-8")
            ofs, sz = struct.unpack("<QQ", f.read(16))
            md5 = f.read(16)
            (eflags,) = struct.unpack("<I", f.read(4))
            entries[epath] = (ofs + rel_base, sz, md5, eflags)
        return {
            "header": bytearray(full_header),
            "pck_ver": pck_ver,
            "flags": flags,
            "file_base": file_base,
            "entries": entries,
        }


def build_delta_pck(base_path: str, new_path: str, out_path: str) -> None:
    base = read_pck_index(base_path)
    new = read_pck_index(new_path)

    changed = []
    for epath, (ofs, sz, md5, eflags) in sorted(new["entries"].items()):
        b = base["entries"].get(epath)
        if b is None or b[1] != sz or b[2] != md5 or b[3] != eflags:
            changed.append((epath, ofs, sz, md5, eflags))

    if not changed:
        print("[DELTA] No changed files detected!")
        sys.exit(1)

    header = new["header"]
    file_base = new["file_base"]
    flags = new["flags"]
    rel_base = file_base if (flags & PACK_REL_FILEBASE) else 0

    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
    with open(new_path, "rb") as src, open(out_path, "wb") as dst:
        dst.write(header)
        dir_entries = []
        for epath, ofs, sz, md5, eflags in changed:
            # выравнивание каждого файла по 16 байт
            pos = dst.tell()
            pad = (16 - (pos % 16)) % 16
            if pad:
                dst.write(b"\x00" * pad)
            abs_out_ofs = dst.tell()
            src.seek(ofs)
            remaining = sz
            while remaining > 0:
                chunk = src.read(min(remaining, 1024 * 1024))
                if not chunk:
                    raise RuntimeError(f"Unexpected EOF reading {epath}")
                dst.write(chunk)
                remaining -= len(chunk)
            dir_entries.append((epath, abs_out_ofs - rel_base, sz, md5, eflags))

        # выравнивание таблицы файлов по 16 байт
        pos = dst.tell()
        pad = (16 - (pos % 16)) % 16
        if pad:
            dst.write(b"\x00" * pad)
        dir_offset = dst.tell()

        dst.write(struct.pack("<I", len(dir_entries)))
        for epath, out_ofs, sz, md5, eflags in dir_entries:
            raw_path = epath.encode("utf-8")
            plen = len(raw_path)
            if plen % 4 != 0:
                raw_path += b"\x00" * (4 - (plen % 4))
            dst.write(struct.pack("<I", len(raw_path)))
            dst.write(raw_path)
            dst.write(struct.pack("<QQ", out_ofs, sz))
            dst.write(md5)
            dst.write(struct.pack("<I", eflags))

        # записываем актуальный dir_offset в заголовок (offset 32)
        dst.seek(32)
        dst.write(struct.pack("<Q", dir_offset))

    base_size = os.path.getsize(base_path)
    new_size = os.path.getsize(new_path)
    out_size = os.path.getsize(out_path)
    print(f"[DELTA] Changed/added files: {len(changed)} / {len(new['entries'])}")
    print(f"[DELTA] Full PCK:  {new_size / (1024 * 1024):.2f} MB")
    print(f"[DELTA] Delta PCK: {out_size / (1024 * 1024):.2f} MB ({out_size / new_size * 100:.2f}% of full)")


if __name__ == "__main__":
    if len(sys.argv) < 4:
        print("Usage: python3 extract_delta_pck.py <base.pck> <new.pck> <out_delta.pck>")
        sys.exit(1)
    build_delta_pck(sys.argv[1], sys.argv[2], sys.argv[3])
