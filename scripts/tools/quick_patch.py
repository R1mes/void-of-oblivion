#!/usr/bin/env python3
"""
scripts/tools/quick_patch.py
Быстрый и надежный инструмент точечной замены/вставки кода в больших файлах (10k+ строк).
Предотвращает циклы ошибок 'edit_file' и гарантирует точную подстановку.
"""

import sys
import argparse
from pathlib import Path

def patch_file(file_path: str, target: str, replacement: str, count: int = 1) -> bool:
    path = Path(file_path)
    if not path.exists():
        print(f"[ERROR] File not found: {file_path}", file=sys.stderr)
        return False

    content = path.read_text(encoding="utf-8")
    occurrences = content.count(target)

    if occurrences == 0:
        print(f"[ERROR] Target string not found in {file_path}", file=sys.stderr)
        return False

    if count > 0 and occurrences > count:
        print(f"[WARNING] Target occurs {occurrences} times. Replacing first {count} occurrence(s).")
        new_content = content.replace(target, replacement, count)
    else:
        new_content = content.replace(target, replacement)

    path.write_text(new_content, encoding="utf-8")
    print(f"[SUCCESS] Successfully patched {file_path} ({occurrences} occurrence(s) matched).")
    return True

def append_to_file(file_path: str, code: str) -> bool:
    path = Path(file_path)
    if not path.exists():
        print(f"[ERROR] File not found: {file_path}", file=sys.stderr)
        return False

    content = path.read_text(encoding="utf-8")
    if not content.endswith("\n"):
        content += "\n"
    content += code + "\n"
    path.write_text(content, encoding="utf-8")
    print(f"[SUCCESS] Successfully appended code to {file_path}.")
    return True

def main():
    parser = argparse.ArgumentParser(description="Quick Patch tool for large files")
    parser.add_argument("file", help="Path to target file")
    parser.add_argument("--target", help="Target string to replace")
    parser.add_argument("--replacement", help="Replacement string")
    parser.add_argument("--target-file", help="File containing target string")
    parser.add_argument("--replacement-file", help="File containing replacement string")
    parser.add_argument("--append", help="Code string to append to file")
    parser.add_argument("--append-file", help="File containing code to append")
    parser.add_argument("--count", type=int, default=1, help="Max occurrences to replace (default 1, 0 for all)")

    args = parser.parse_args()

    if args.append or args.append_file:
        code = args.append if args.append else Path(args.append_file).read_text(encoding="utf-8")
        success = append_to_file(args.file, code)
        sys.exit(0 if success else 1)

    target = args.target
    if args.target_file:
        target = Path(args.target_file).read_text(encoding="utf-8")

    replacement = args.replacement
    if args.replacement_file:
        replacement = Path(args.replacement_file).read_text(encoding="utf-8")

    if target is None or replacement is None:
        print("[ERROR] Both target and replacement must be specified.", file=sys.stderr)
        sys.exit(1)

    success = patch_file(args.file, target, replacement, args.count)
    sys.exit(0 if success else 1)

if __name__ == "__main__":
    main()
