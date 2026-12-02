"""Write golden outputs from PenGPT's reference pen.py, for PenKit's Swift tests.

Usage: python3 tools/make_fixtures.py path/to/pengpt/inference path/to/hand.npz PenKit/Tests/PenKitTests/Fixtures/golden.json
"""
import json
import sys

import numpy as np

sys.path.insert(0, sys.argv[1])
import pen as P  # noqa: E402

CASES = [
    ("hello", "sam"),
    ("hello Aayush", "sam"),
    ("The quick brown fox jumps over the lazy dog", "sam"),
    ("x = 2y + 3", "sam"),
    ("binary search halves the range", ""),
    ("café 42?", None),  # None: the writer at index 5
]


def main(src, model, out):
    pen = P.Pen(model)
    cases = []
    raw, done = pen.raw("hello", "sam")
    for text, writer in CASES:
        writer = pen.writers[5] if writer is None else writer
        seen = []
        orig = pen.decode
        pen.decode = lambda t: (seen.append([int(x) for x in t]), orig(t))[1]
        words = pen.write(text, writer)
        pen.decode = orig
        placed = P.layout(words)
        cases.append({
            "text": text,
            "writer": writer,
            "tokens": seen,
            "points": [np.round(w, 9).tolist() for w in words],
            "layout": [np.round(w, 9).tolist() for w in placed],
        })
    json.dump({"raw": {"text": "hello", "writer": "sam", "tokens": raw.tolist(), "done": bool(done)},
               "cases": cases}, open(out, "w"))
    print(out, sum(len(c["tokens"]) for c in cases), "words")


if __name__ == "__main__":
    main(*sys.argv[1:4])
