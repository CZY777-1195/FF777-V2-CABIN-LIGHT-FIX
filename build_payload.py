#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Assemble the local `payload/` folder from your own licensed game files.

This repository stores no Laminar Research or FlightFactor files. Run this script
on your machine: it reads your original X-Plane 12.4.5 executable and your original
FlightFactor 777 v2 OBJ files, generates the patched versions into one flat folder,
and copies the FlyWithLua script, installer and restore BAT next to them.

    python tools/build_payload.py --xplane "C:\\Program Files (x86)\\Steam\\steamapps\\common\\X-Plane 12"
    payload\\Install_FF777_V2_CABIN_LIGHT_FIX.bat   (right-click -> Run as administrator)

Use --out to choose another output folder.
"""
from __future__ import annotations

import argparse
import hashlib
import pathlib
import shutil
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import patch_cabin_lights as pcl  # noqa: E402
import patch_xplane_exe as pxe    # noqa: E402

REPO = pathlib.Path(__file__).resolve().parent
DEFAULT_XP = r"C:\Program Files (x86)\Steam\steamapps\common\X-Plane 12"


def _sha16(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()[:16]


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description="Build the install payload from your own original game files.")
    ap.add_argument("--xplane", default=DEFAULT_XP, help="X-Plane 12 root folder (default: Steam library path)")
    ap.add_argument("--out", default=str(REPO / "payload"), help="output payload folder (default: ./payload)")
    a = ap.parse_args(argv)
    xp = pathlib.Path(a.xplane)
    out = pathlib.Path(a.out)

    if not (xp / "X-Plane.exe").is_file():
        print(f"[error] X-Plane.exe not found under: {xp}\n        pass --xplane <your X-Plane 12 folder>", file=sys.stderr)
        return 1
    out.mkdir(parents=True, exist_ok=True)

    # 1) X-Plane.exe
    raw = (xp / "X-Plane.exe").read_bytes()
    try:
        patched = pxe.patch_bytes(raw)
    except ValueError as e:
        print(f"[error] {e}", file=sys.stderr)
        return 1
    (out / "X-Plane.exe").write_bytes(patched)
    print(f"[{'already patched' if patched is raw else 'patched'}] X-Plane.exe            sha256={_sha16(out / 'X-Plane.exe')}")

    # 2) cabin light OBJs
    missing = False
    for rel, name, acf in pcl.TARGETS:
        src = xp / rel
        if not src.is_file():
            print(f"[missing] {src}  ({acf})", file=sys.stderr)
            missing = True
            continue
        changed = pcl.patch_file(src, out / name)
        print(f"[{'patched' if changed else 'already patched'}] {name:24s} {acf:22s} sha256={_sha16(out / name)}")

    # 3) Lua script + installer + restore + readme (all flat in payload/)
    shutil.copy(REPO / "ff777_cabinlight_zone.lua", out / "ff777_cabinlight_zone.lua")
    shutil.copy(REPO / "Install_FF777_V2_CABIN_LIGHT_FIX.bat", out / "Install_FF777_V2_CABIN_LIGHT_FIX.bat")
    shutil.copy(REPO / "Restore_FF777_V2_CABIN_LIGHT_FIX.bat", out / "Restore_FF777_V2_CABIN_LIGHT_FIX.bat")
    shutil.copy(REPO / "README_INSTALL.txt", out / "README_INSTALL.txt")

    if missing:
        print("\n[incomplete] some FF777 files were not found - is FlightFactor 777 v2 installed in that X-Plane folder?", file=sys.stderr)
        return 2
    print(f"\nPayload ready: {out}")
    print(f"Next: close X-Plane, then right-click and Run as administrator:\n      {out / 'Install_FF777_V2_CABIN_LIGHT_FIX.bat'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
