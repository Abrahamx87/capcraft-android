#!/usr/bin/env python3
"""Makes the update patch from an old release APK to a new one.

    make-delta.py OLD.apk NEW.apk OUT.delta

The app downloads this (a few hundred KB) instead of the whole APK, rebuilds the new APK from the
one it has installed, and checks it against the hashes in the header. The format, read by
app/src/main/java/.../update/DeltaPatch.java:

    "CCDELTA1"  | sha256 of OLD (32) | sha256 of NEW (32) | length of NEW (8, big endian)
    then three blocks (control, diff, extra), each: raw length (8) | compressed length (8) | zlib data

The three blocks are bsdiff's (https://www.daemonology.net/bsdiff/): the control block is triples
of 8-byte sign-magnitude little-endian integers, "add x bytes of old+diff, copy y bytes of extra,
move z in old".
"""
import hashlib
import struct
import sys
import zlib

import bsdiff4.core as bsdiff


def sha256(data: bytes) -> bytes:
    return hashlib.sha256(data).digest()


def main(old_path: str, new_path: str, out_path: str) -> None:
    old = open(old_path, "rb").read()
    new = open(new_path, "rb").read()
    control, diff, extra = bsdiff.diff(old, new)
    with open(out_path, "wb") as out:
        out.write(b"CCDELTA1")
        out.write(sha256(old))
        out.write(sha256(new))
        out.write(struct.pack(">Q", len(new)))
        for block in (control, diff, extra):
            packed = zlib.compress(block, 9)
            out.write(struct.pack(">QQ", len(block), len(packed)))
            out.write(packed)
    print(f"{out_path}: {len(open(out_path, 'rb').read()) / 1e6:.2f} MB (new APK {len(new) / 1e6:.1f} MB)")


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    main(*sys.argv[1:])
