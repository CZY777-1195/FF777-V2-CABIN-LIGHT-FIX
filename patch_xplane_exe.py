#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Patch the Steam X-Plane 12.4.5 X-Plane.exe with two fixes.

Only the exact original 12.4.5 binary is accepted and every byte edit is checked
against the expected original bytes, so a different version fails safely instead
of being corrupted.

Fixes
-----
1. camera/minimum_agl default changed from 1.7 to -15000
   - 0x5A02D8: RIP-relative displacement of `movss xmm3,[rip+disp]`
               retargeted from the 1.7 constant to our cave at 0x5A310
   - 0x5A310 : float32(-15000.0) written into unused 0xCC padding

2. Flight instructor station ILS/VOR crash fix
   - 0x14615C0: `mov [rsp+0x10], rbx` replaced with `jmp 0x5A8D8`
   - 0x5A8D8  : trampoline: if [rcx+0x38]==0 return, else do the original
                store and jump back to 0x14615C5

Known hashes (Steam X-Plane 12.4.5):
  original sha256 0751e1f24bbe8846c42a91b9be190525de67b13c5d046df1b8d117a3a6d89d19
  patched  sha256 78e5aeb0a3e9f8945aa0cd9211c1a0bc43985dcb98d3dbb3e331a4a048bfc5a0

No X-Plane executable is shipped with this project; pass your own copy.
"""
from __future__ import annotations

import argparse
import hashlib
import pathlib
import struct
import sys

ORIGINAL_SHA256 = "0751e1f24bbe8846c42a91b9be190525de67b13c5d046df1b8d117a3a6d89d19"
PATCHED_SHA256 = "78e5aeb0a3e9f8945aa0cd9211c1a0bc43985dcb98d3dbb3e331a4a048bfc5a0"

_CAVE_MIN_AGL = struct.pack("<f", -15000.0)  # 00 60 6a c6
assert _CAVE_MIN_AGL == bytes.fromhex("00606ac6")

PATCHES = [
    # (file offset, expected original bytes, replacement bytes)
    (0x5A02D8, bytes.fromhex("94782102"), bytes.fromhex("34a0abff")),
    (0x5A310, bytes.fromhex("cccccccc"), _CAVE_MIN_AGL),
    (0x5A8D8, b"\xcc" * 18, bytes.fromhex("4883793800740a48895c2410e9dc6c4001c3")),
    (0x14615C0, bytes.fromhex("48895c2410"), bytes.fromhex("e91393bffe")),
]


def patch_bytes(raw: bytes) -> bytes:
    """Return patched exe bytes. Already patched input is returned unchanged (same object)."""
    digest = hashlib.sha256(raw).hexdigest()
    if digest == PATCHED_SHA256:
        return raw
    if digest != ORIGINAL_SHA256:
        raise ValueError(
            "unsupported X-Plane.exe: need original Steam X-Plane 12.4.5 "
            f"(sha256 {ORIGINAL_SHA256[:16]}...), got sha256 {digest[:16]}..."
        )
    buf = bytearray(raw)
    for offset, old, new in PATCHES:
        current = bytes(buf[offset:offset + len(old)])
        if current != old:
            raise ValueError(
                f"unexpected bytes at file offset 0x{offset:X}: {current.hex()} "
                f"(expected {old.hex()}); refusing to patch"
            )
        buf[offset:offset + len(new)] = new
    out = bytes(buf)
    if hashlib.sha256(out).hexdigest() != PATCHED_SHA256:
        raise ValueError("internal error: patched result hash does not match the known good hash")
    return out


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description="Patch Steam X-Plane 12.4.5 X-Plane.exe (needs your own original file).")
    ap.add_argument("input", help="path to your original X-Plane.exe")
    ap.add_argument("output", help="where to write the patched X-Plane.exe")
    a = ap.parse_args(argv)
    src = pathlib.Path(a.input)
    dst = pathlib.Path(a.output)
    raw = src.read_bytes()
    try:
        out = patch_bytes(raw)
    except ValueError as e:
        print(f"[error] {e}", file=sys.stderr)
        return 1
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_bytes(out)
    state = "already patched" if out is raw else "patched"
    print(f"[{state}] {dst}  sha256={hashlib.sha256(out).hexdigest()[:16]}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
