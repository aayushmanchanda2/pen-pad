# 2. PenGPT runs as a Swift port

Date: 2026-11-30. Status: accepted.

PenGPT ships a numpy reference (`inference/pen.py`) and a browser version (JS and WASM). We ported the handwriting path of `pen.py` to Swift (`PenKit`), rather than running the web version in a hidden `WKWebView`.

- Proof: `swift test` runs six texts across three writers and matches pen.py's greedy tokens exactly and its points within 1e-6 (fixtures from `tools/make_fixtures.py`). It runs on Linux in the `swift:6.1-noble` container and on macOS in CI.
- Speed: "hello Aayush" takes 0.13 s on a 4-core cloud x86 VM (pen.py: 0.36 s). Matrix-vector products use plain `SIMD8` so every platform sums in the same order. Accelerate can come later if profiling on the iPad asks for it.
- The model is `hand.npz` repacked to `hand.pen` (a JSON header plus the same int8 weights and float32 row scales), so Swift needs no zip library.
- Not ported: the drawing model (`sketch.npz`, 54M parameters plus a text encoder), style vectors from a photo (`hand.py`), guidance and hints. They are later tickets.
