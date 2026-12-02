import Foundation

let epsilon = Float.ulpOfOne  // numpy's float32 eps, as in pen.py

/// y = W x for a row-major W. Plain SIMD so every platform sums in the same order.
@inline(__always)
func matvec(_ w: UnsafePointer<Float>, rows: Int, cols: Int, _ x: UnsafePointer<Float>, _ y: UnsafeMutablePointer<Float>) {
    let wide = cols & ~7
    for r in 0..<rows {
        let row = w + r * cols
        var acc = SIMD8<Float>.zero
        var c = 0
        while c < wide {
            let a = UnsafeRawPointer(row + c).loadUnaligned(as: SIMD8<Float>.self)
            let b = UnsafeRawPointer(x + c).loadUnaligned(as: SIMD8<Float>.self)
            acc += a * b
            c += 8
        }
        var sum = acc.sum()
        while c < cols {
            sum += row[c] * x[c]
            c += 1
        }
        y[r] = sum
    }
}

@inline(__always)
func dot(_ a: UnsafePointer<Float>, _ b: UnsafePointer<Float>, _ n: Int) -> Float {
    var s: Float = 0
    for i in 0..<n { s += a[i] * b[i] }
    return s
}

/// x / sqrt(mean(x^2) + eps), written to `out` (which may be `x`).
@inline(__always)
func rms(_ x: UnsafePointer<Float>, _ n: Int, _ out: UnsafeMutablePointer<Float>) {
    let d = (dot(x, x, n) / Float(n) + epsilon).squareRoot()
    for i in 0..<n { out[i] = x[i] / d }
}

extension Matrix {
    @inline(__always)
    func apply(_ x: UnsafePointer<Float>, _ y: UnsafeMutablePointer<Float>) {
        data.withUnsafeBufferPointer { matvec($0.baseAddress!, rows: rows, cols: cols, x, y) }
    }
}

/// A small seeded generator (SplitMix64), for sampling with a temperature.
public struct SeededRNG: RandomNumberGenerator, Sendable {
    var state: UInt64
    public init(seed: UInt64) { state = seed &+ 0x9E37_79B9_7F4A_7C15 }
    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
