"""Pack PenGPT's hand.npz into hand.pen, a flat file Swift reads without a zip library.

Layout: b"PEN1", u32 little-endian header length, UTF-8 JSON header, zero padding to 16 bytes,
then each tensor's bytes at the offset the header gives (relative to the start of the data block).
Quantized tensors are int8 with one float32 scale per row, exactly as in the .npz.

Usage: python3 tools/pack_pen.py path/to/hand.npz PenKit/Sources/PenKit/Resources/hand.pen
"""
import json
import struct
import sys

import numpy as np


def main(src, out):
    z = np.load(src)
    meta = json.loads(str(z["meta"]))
    blobs, tensors, offset = [], [], 0

    def add(arr):
        nonlocal offset
        b = np.ascontiguousarray(arr).tobytes()
        at = offset
        blobs.append(b + b"\0" * (-len(b) % 16))
        offset += len(blobs[-1])
        return at

    for name in sorted(z.files):
        if name in ("meta", "merges", "writers") or name.endswith(".scale"):
            continue
        a = z[name]
        entry = {"name": name, "shape": list(a.shape)}
        if name + ".scale" in z.files:
            assert a.dtype == np.int8 and a.ndim == 2
            entry["dtype"] = "i8"
            entry["offset"] = add(a)
            s = z[name + ".scale"].astype("<f4").reshape(-1)
            assert s.shape[0] == a.shape[0]
            entry["scale_offset"] = add(s)
        else:
            entry["dtype"] = "f32"
            entry["offset"] = add(a.astype("<f4"))
        tensors.append(entry)

    header = {
        "meta": meta,
        "writers": [str(w) for w in z["writers"]],
        "merges": z["merges"].astype(int).reshape(-1).tolist(),
        "tensors": tensors,
    }
    h = json.dumps(header, separators=(",", ":")).encode()
    pre = b"PEN1" + struct.pack("<I", len(h)) + h
    pre += b"\0" * (-len(pre) % 16)
    with open(out, "wb") as f:
        f.write(pre)
        for b in blobs:
            f.write(b)
    print(f"{out}: {len(tensors)} tensors, {len(pre) + offset} bytes, data starts at {len(pre)}")


if __name__ == "__main__":
    main(*sys.argv[1:3])
