#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Build patched FlightFactor 777 v2 cabin-light OBJ files from your own originals.

The patch wraps every light of a cabin-light object in ONE outer conditional group:

    ANIM_begin
    ANIM_hide 0.5 10 1-sim/ckpt/bLamps/cabinPassButton
    ... original content unchanged ...
    ANIM_end

so the FlyWithLua script (ff777_cabinlight_zone.lua) can hide all cabin point
lights at once when the camera is inside the cockpit with the door closed.
1-sim/ckpt/bLamps/cabinPassButton is an always-present FF777 dataref (unused by
any FF777 OBJ), so the ANIM_hide binding works on the very first aircraft load.

No original FlightFactor file is shipped with this project; point --xplane to your
own installation.
"""
from __future__ import annotations

import argparse
import hashlib
import pathlib
import sys

MARK = b"1-sim/ckpt/bLamps/cabinPassButton"
OLD_MARK = b"FlyWithLua/ff777_cabinlight_hide"

# (path relative to the X-Plane 12 root, output file name, aircraft)
TARGETS = [
    ("Aircraft/FlightFactor777_200ER/objects/777/cbn/773_Cabin_Lights.obj", "773_Cabin_Lights.obj", "777-300ER"),
    ("Aircraft/FlightFactor777_200ER/objects/777/cbn/777_Cabin_Lights.obj", "777_Cabin_Lights.obj", "777-200ER / 777-200LR"),
    ("Aircraft/FlightFactor777_200ER/objects/777/cbn_cargo/f_cabin_lights.obj", "f_cabin_lights.obj", "777F cabin lights"),
    ("Aircraft/FlightFactor777_200ER/objects/777/cbn_cargo/f_crew_lamps.obj", "f_crew_lamps.obj", "777F crew rest lamps"),
]


def _strip_old_wrapper(lines):
    """Remove the wrapper inserted by older versions (blank + ANIM_begin + ANIM_hide old mark)."""
    hide_idx = None
    for i, ln in enumerate(lines):
        if ln.strip().startswith(b"ANIM_hide") and OLD_MARK in ln:
            hide_idx = i
            break
    if hide_idx is None:
        raise ValueError("old patch marker found but its ANIM_hide line is missing")
    start = hide_idx
    while start > 0 and lines[start - 1].strip() == b"ANIM_begin":
        start -= 1
        break
    if start > 0 and lines[start - 1].strip() == b"":
        start -= 1  # the blank line inserted by the old wrapper
    del lines[start:hide_idx + 1]
    for i in range(len(lines) - 1, -1, -1):
        if lines[i].strip() == b"ANIM_end":
            del lines[i]
            break
    return lines


def patch_bytes(raw: bytes) -> bytes:
    """Return the patched OBJ content. Idempotent: already patched input is returned as-is."""
    if MARK in raw:
        return raw
    nl = b"\r\n" if b"\r\n" in raw else b"\n"
    lines = raw.split(nl)
    if OLD_MARK in raw:
        # older patch (FlyWithLua/ff777_cabinlight_hide): strip its outer group and re-wrap below
        lines = _strip_old_wrapper(lines)

    open_idx = None
    for i, ln in enumerate(lines):
        if ln.strip().startswith(b"POINT_COUNTS"):
            open_idx = i
            break
    if open_idx is None:
        raise ValueError("POINT_COUNTS not found - not an FF777 cabin-light OBJ")

    last_light = None
    for i, ln in enumerate(lines):
        if ln.strip().startswith(b"LIGHT_PARAM"):
            last_light = i
    if last_light is None:
        raise ValueError("no LIGHT_PARAM found - not an FF777 cabin-light OBJ")

    # Insert from bottom to top so the first index stays valid.
    lines.insert(last_light + 1, b"\tANIM_end")
    lines[open_idx + 1:open_idx + 1] = [b"", b"\tANIM_begin", b"\tANIM_hide\t0.5\t10\t" + MARK]
    return nl.join(lines)


def patch_file(src: pathlib.Path, dst: pathlib.Path) -> bool:
    """Patch *src* into *dst*. Returns True if a change was made, False if already patched."""
    raw = src.read_bytes()
    out = patch_bytes(raw)
    dst.write_bytes(out)
    return out != raw


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description="Patch FF777 v2 cabin-light OBJ files (needs your own original files).")
    ap.add_argument("--xplane", required=True, help="X-Plane 12 installation directory")
    ap.add_argument("--out", default=".", help="output directory (default: current directory)")
    a = ap.parse_args(argv)
    xp = pathlib.Path(a.xplane)
    out = pathlib.Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    rc = 0
    for rel, name, acf in TARGETS:
        src = xp / rel
        if not src.is_file():
            print(f"[missing] {src}  ({acf})", file=sys.stderr)
            rc = 1
            continue
        changed = patch_file(src, out / name)
        digest = hashlib.sha256((out / name).read_bytes()).hexdigest()[:16]
        print(f"[{'patched' if changed else 'already patched'}] {name:24s} {acf:22s} sha256={digest}")
    return rc


if __name__ == "__main__":
    raise SystemExit(main())
