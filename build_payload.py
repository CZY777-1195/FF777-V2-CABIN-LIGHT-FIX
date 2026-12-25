#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Assemble the local `payload/` folder from your own licensed game files.

This repository stores no Laminar Research or FlightFactor files. Run this script
on your machine: it reads your original X-Plane 12.4.5 executable and your original
FlightFactor 777 v2 OBJ files, generates the patched versions into one flat folder,
and copies the FlyWithLua script, installer and restore BAT next to them.

    python build_payload.py            (auto-detects X-Plane 12; or pass --xplane "<folder>")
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
try:
    import patch_xplane_exe as pxe    # noqa: E402  (not shipped in this repository)
except ImportError:
    pxe = None

REPO = pathlib.Path(__file__).resolve().parent
def _auto_xplane():
    """Auto-detect an X-Plane 12 installation (no hardcoded install path)."""
    import glob, os, re, string
    cands = []
    if os.name == "nt":
        try:
            import winreg
        except ImportError:
            winreg = None
        if winreg:
            def _reg(hive, sub, name):
                try:
                    with winreg.OpenKey(hive, sub) as k:
                        return winreg.QueryValueEx(k, name)[0]
                except OSError:
                    return None
            for hive in (winreg.HKEY_CURRENT_USER, winreg.HKEY_LOCAL_MACHINE):
                for sub in (r"Software\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 2014780",
                            r"SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 2014780",
                            r"SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 2014780"):
                    v = _reg(hive, sub, "InstallLocation")
                    if v:
                        cands.append(v)
            sp = _reg(winreg.HKEY_CURRENT_USER, r"Software\Valve\Steam", "SteamPath")
            if sp:
                cands.append(os.path.join(sp, "steamapps", "common", "X-Plane 12"))
                try:
                    with open(os.path.join(sp, "steamapps", "libraryfolders.vdf"), encoding="utf-8", errors="ignore") as f:
                        for m in re.finditer(r'"path"\s+"([^"]+)"', f.read()):
                            cands.append(os.path.join(m.group(1).replace("\\\\", "\\"), "steamapps", "common", "X-Plane 12"))
                except OSError:
                    pass
        for d in string.ascii_uppercase:
            root = d + ":\\"
            if not os.path.isdir(root):
                continue
            cands.extend(p for p in glob.glob(os.path.join(root, "*X-Plane*")) if os.path.isdir(p))
            for sub in (r"Steam\steamapps\common\X-Plane 12",
                        r"Program Files (x86)\Steam\steamapps\common\X-Plane 12",
                        r"Program Files\Steam\steamapps\common\X-Plane 12",
                        r"SteamLibrary\steamapps\common\X-Plane 12"):
                cands.append(os.path.join(root, sub))
    for c in cands:
        if c and os.path.isfile(os.path.join(c, "X-Plane.exe")):
            return c
    return None




def _sha16(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()[:16]


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description="Build the install payload from your own original game files.")
    ap.add_argument("--xplane", default=None, help="X-Plane 12 root folder (default: auto-detect)")
    ap.add_argument("--out", default=str(REPO / "payload"), help="output payload folder (default: ./payload)")
    a = ap.parse_args(argv)
    xplane_dir = a.xplane or _auto_xplane()
    if not xplane_dir:
        print("[error] could not auto-detect X-Plane 12; pass --xplane <your X-Plane 12 folder>", file=sys.stderr)
        return 1
    xp = pathlib.Path(xplane_dir)
    out = pathlib.Path(a.out)
    print(f"[xplane] {xp}")

    if pxe is not None and not (xp / "X-Plane.exe").is_file():
        print(f"[error] X-Plane.exe not found under: {xp}\n        pass --xplane <your X-Plane 12 folder>", file=sys.stderr)
        return 1
    out.mkdir(parents=True, exist_ok=True)

    # 1) X-Plane.exe (optional; only when patch_xplane_exe.py is present locally)
    if pxe is None:
        print("[skip] X-Plane.exe patch skipped (patch_xplane_exe.py is not part of this repository)")
    else:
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
