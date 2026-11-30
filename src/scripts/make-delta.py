#!/usr/bin/env python3
"""Makes the update patch from an old release APK to a new one.

Whole files of the APK that did not change (the 99 MB engine, ONNX Runtime) are not searched for
differences: they are copied from the old APK as they are, and bsdiff only works on what is left.
That makes a patch in seconds where bsdiff over the whole APK takes more than a minute.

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
import zipfile
import zlib

import bsdiff4.core as bsdiff

# An unchanged file of the APK is copied as it is when it is at least this big.
BIG = 256 * 1024


def sha256(data: bytes) -> bytes:
    return hashlib.sha256(data).digest()


def offin(b: bytes, at: int) -> int:
    """bsdiff's 8-byte integer: little endian, the top bit of the last byte is the sign."""
    y = b[at + 7] & 0x7F
    for i in range(6, -1, -1):
        y = y * 256 + b[at + i]
    return -y if b[at + 7] & 0x80 else y


def offout(x: int) -> bytes:
    y = -x if x < 0 else x
    out = bytearray(y.to_bytes(8, "little"))
    if x < 0:
        out[7] |= 0x80
    return bytes(out)


def data_span(zf: zipfile.ZipFile, raw: bytes, info: zipfile.ZipInfo) -> tuple[int, int]:
    """Where an entry's stored bytes are in the file: after its local header."""
    at = info.header_offset
    if raw[at : at + 4] != b"PK\x03\x04":
        raise ValueError("not a local header")
    name_len, extra_len = struct.unpack("<HH", raw[at + 26 : at + 30])
    start = at + 30 + name_len + extra_len
    return start, start + info.compress_size


def unchanged(old: bytes, new: bytes, old_path: str, new_path: str) -> list[tuple[int, int, int]]:
    """(old start, new start, length) of the big entries stored the same in both APKs, in order."""
    found = []
    with zipfile.ZipFile(old_path) as zo, zipfile.ZipFile(new_path) as zn:
        olds = {i.filename: i for i in zo.infolist()}
        for info in zn.infolist():
            before = olds.get(info.filename)
            if before is None or info.compress_size < BIG:
                continue
            if (before.CRC, before.file_size, before.compress_size, before.compress_type) != (
                info.CRC, info.file_size, info.compress_size, info.compress_type,
            ):
                continue
            o0, o1 = data_span(zo, old, before)
            n0, n1 = data_span(zn, new, info)
            if old[o0:o1] == new[n0:n1]:
                found.append((o0, n0, n1 - n0))
    found.sort(key=lambda r: r[1])
    # in the same order in both files, and not overlapping
    kept, last_old, last_new = [], 0, 0
    for o0, n0, length in found:
        if o0 >= last_old and n0 >= last_new:
            kept.append((o0, n0, length))
            last_old, last_new = o0 + length, n0 + length
    return kept


def main(old_path: str, new_path: str, out_path: str) -> None:
    old = open(old_path, "rb").read()
    new = open(new_path, "rb").read()
    same = unchanged(old, new, old_path, new_path)

    # the parts around the unchanged files, old and new, each in one piece
    old_gaps, new_gaps, o_at, n_at = [], [], 0, 0
    for o0, n0, length in same:
        old_gaps.append((o_at, o0))
        new_gaps.append((n_at, n0))
        o_at, n_at = o0 + length, n0 + length
    old_gaps.append((o_at, len(old)))
    new_gaps.append((n_at, len(new)))
    rest_old = b"".join(old[a:b] for a, b in old_gaps)
    rest_new = b"".join(new[a:b] for a, b in new_gaps)
    control, diff, extra = bsdiff.diff(rest_old, rest_new)

    # where each stretch of the old rest lies in the old APK
    old_map, rest_at = [], 0
    for a, b in old_gaps:
        old_map.append((rest_at, rest_at + (b - a), a))
        rest_at += b - a

    def old_pieces(start: int, length: int):
        """The old APK's ranges (start, length) that old-rest [start, start+length) is made of."""
        end = start + length
        for lo, hi, base in old_map:
            a, b = max(start, lo), min(end, hi)
            if a < b:
                yield base + (a - lo), b - a

    # the new APK in order, as three kinds of stretch: old plus a difference, new bytes, and old as it is
    events = []  # ("add", old start, diff bytes) | ("extra", bytes) | ("same", old start, length)
    triples = [(offin(control, i), offin(control, i + 8), offin(control, i + 16)) for i in range(0, len(control), 24)]
    # where, in the new rest, each unchanged file belongs
    marks, at = [], 0
    for (a, b), (o0, _n0, length) in zip(new_gaps[:-1], same):
        at += b - a
        marks.append((at, o0, length))
    mark = 0
    produced = rest_old_at = diff_at = extra_at = 0

    def flush_same():
        nonlocal mark
        while mark < len(marks) and marks[mark][0] == produced:
            events.append(("same", marks[mark][1], marks[mark][2]))
            mark += 1

    def room(n: int) -> int:
        return min(n, marks[mark][0] - produced) if mark < len(marks) else n

    for x, y, z in triples:
        left = x
        while left > 0:
            flush_same()
            take = room(left)
            for o_start, o_len in old_pieces(rest_old_at, take):
                events.append(("add", o_start, diff[diff_at : diff_at + o_len]))
                diff_at += o_len
            rest_old_at += take
            produced += take
            left -= take
        left = y
        while left > 0:
            flush_same()
            take = room(left)
            events.append(("extra", extra[extra_at : extra_at + take]))
            extra_at += take
            produced += take
            left -= take
        rest_old_at += z
    flush_same()
    assert mark == len(marks), "an unchanged file was left out"

    # group into bsdiff's triples (add x, copy y, then move z in the old file)
    groups = []  # [old start or None, diff parts, extra parts, x, y]
    for event in events:
        if event[0] == "extra":
            if not groups:
                groups.append([None, [], [], 0, 0])
            groups[-1][2].append(event[1])
            groups[-1][4] += len(event[1])
            continue
        start = event[1]
        length = len(event[2]) if event[0] == "add" else event[2]
        part = event[2] if event[0] == "add" else bytes(length)
        last = groups[-1] if groups else None
        if last is not None and last[0] is not None and last[4] == 0 and last[0] + last[3] == start:
            last[1].append(part)  # old carries on from where the last stretch ended: one stretch
            last[3] += length
        else:
            groups.append([start, [part], [], length, 0])

    ctrl_parts, diff_parts, extra_parts = [], [], []
    pos = 0  # where the patcher stands in the old file
    if groups and groups[0][0] not in (None, 0):
        ctrl_parts.append(offout(0) + offout(0) + offout(groups[0][0]))
        pos = groups[0][0]
    for k, (start, dparts, eparts, x, y) in enumerate(groups):
        nxt = groups[k + 1][0] if k + 1 < len(groups) else None
        end = pos + x
        move = 0 if nxt is None else nxt - end
        ctrl_parts.append(offout(x) + offout(y) + offout(move))
        diff_parts.extend(dparts)
        extra_parts.extend(eparts)
        pos = end + move
    ctrl, diffs, extras = b"".join(ctrl_parts), b"".join(diff_parts), b"".join(extra_parts)

    with open(out_path, "wb") as out:
        out.write(b"CCDELTA1")
        out.write(sha256(old))
        out.write(sha256(new))
        out.write(struct.pack(">Q", len(new)))
        for block in (ctrl, diffs, extras):
            packed = zlib.compress(block, 9)
            out.write(struct.pack(">QQ", len(block), len(packed)))
            out.write(packed)
    print(f"{out_path}: {len(open(out_path, 'rb').read()) / 1e6:.2f} MB (new APK {len(new) / 1e6:.1f} MB)")


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    main(*sys.argv[1:])
