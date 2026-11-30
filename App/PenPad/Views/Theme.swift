import AVFoundation
import PenKit
import SwiftUI
import UIKit

/// One warm neutral palette. Terracotta belongs to Claude alone; everything else is ink on paper.
enum Theme {
    static let ink = Color(red: 0.11, green: 0.10, blue: 0.09)
    static let paper = Color(Ink.paper)
    /// Behind boards and settings: a shade darker than the paper.
    static let shelf = Color(red: 0.957, green: 0.945, blue: 0.925)
    static let claude = Color(Ink.claude)
    static let hairline = Color.black.opacity(0.08)
    static let spring = Animation.spring(response: 0.35, dampingFraction: 1)
}

extension View {
    /// Floating chrome over the paper: Liquid Glass when built with the iOS 26 SDK, a material otherwise.
    @ViewBuilder
    func floatingChrome<S: Shape>(_ shape: S) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.interactive(), in: shape)
        } else {
            materialChrome(shape)
        }
        #else
        materialChrome(shape)
        #endif
    }

    private func materialChrome<S: Shape>(_ shape: S) -> some View {
        self
            .background(.regularMaterial, in: shape)
            .overlay(shape.stroke(Theme.hairline, lineWidth: 0.5))
            .shadow(color: .black.opacity(0.08), radius: 14, y: 4)
    }
}

/// A 44 pt icon button for the floating bars.
struct BarIcon: View {
    let symbol: String
    var tint: Color = Theme.ink

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(tint)
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
    }
}

/// Short, quiet sounds made on the device: a two-note chime for a finished timer or a level gained.
@MainActor
enum Chime {
    private static var player: AVAudioPlayer?

    static func play(_ kind: Kind = .done) {
        guard UserDefaults.standard.bool(forKey: Prefs.soundsKey) else { return }
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        player = try? AVAudioPlayer(data: wav(kind.notes))
        player?.volume = 0.35
        player?.play()
    }

    enum Kind {
        case done, levelUp
        var notes: [Double] { self == .done ? [659.25, 987.77] : [783.99, 1046.5, 1318.5] }
    }

    /// Soft sine notes with a quick attack and a long fade, as 16-bit mono WAV data.
    private static func wav(_ notes: [Double]) -> Data {
        let rate = 44_100.0, noteLength = 0.16, tail = 0.9
        let total = Int(rate * (noteLength * Double(notes.count - 1) + tail))
        var samples = [Double](repeating: 0, count: total)
        for (n, f) in notes.enumerated() {
            let start = Int(rate * noteLength * Double(n))
            for i in 0..<(total - start) {
                let t = Double(i) / rate
                let env = min(1, t / 0.008) * exp(-t * 4.5)
                samples[start + i] += 0.3 * env * (sin(2 * .pi * f * t) + 0.15 * sin(4 * .pi * f * t))
            }
        }
        var data = Data()
        func put<T: FixedWidthInteger>(_ v: T) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        data.append(contentsOf: Array("RIFF".utf8)); put(UInt32(36 + total * 2))
        data.append(contentsOf: Array("WAVEfmt ".utf8)); put(UInt32(16)); put(UInt16(1)); put(UInt16(1))
        put(UInt32(rate)); put(UInt32(rate * 2)); put(UInt16(2)); put(UInt16(16))
        data.append(contentsOf: Array("data".utf8)); put(UInt32(total * 2))
        for s in samples { put(Int16(max(-1, min(1, s)) * 32_000)) }
        return data
    }
}

/// Text written by PenGPT, rendered as an image. Used for the hand preview in Settings and the empty board list.
struct HandwritingImage: View {
    let text: String
    var hand: String = Prefs.hand
    var lineHeight: CGFloat = 34
    var lineWidth: Double = 14
    var color: UIColor = Ink.claude
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image).transition(.opacity)
            } else {
                Color.clear.frame(height: lineHeight * 1.6)
            }
        }
        .animation(.easeOut(duration: 0.25), value: image)
        .task(id: "\(text)|\(hand)|\(lineHeight)|\(lineWidth)") {
            image = await Self.render(text, hand: hand, lineHeight: lineHeight, lineWidth: lineWidth, color: color)
        }
        .accessibilityLabel(text)
    }

    static func render(_ text: String, hand: String, lineHeight: CGFloat, lineWidth: Double, color: UIColor) async -> UIImage? {
        guard let pen = await PenEngine.shared.value else { return nil }
        let words = await Task.detached(priority: .userInitiated) {
            PenKit.layout(pen.write(text, writer: hand), lineWidth: lineWidth)
        }.value
        let all = words.flatMap { $0 }
        guard let minX = all.map(\.x).min(), let minY = all.map(\.y).min(),
              let maxX = all.map(\.x).max(), let maxY = all.map(\.y).max() else { return nil }
        let unit = lineHeight / 0.55
        let pad = lineHeight * 0.2
        let size = CGSize(width: (maxX - minX) * unit + pad * 2, height: (maxY - minY) * unit + pad * 2)
        let width = max(1.2, lineHeight * 0.075)
        return UIGraphicsImageRenderer(size: size).image { _ in
            color.setStroke()
            for word in words {
                for r in strokeRanges(word) {
                    let pts = word[r].map { CGPoint(x: pad + ($0.x - minX) * unit, y: pad + ($0.y - minY) * unit) }
                    guard let first = pts.first else { continue }
                    let path = UIBezierPath()
                    path.move(to: first)
                    for p in pts.dropFirst() { path.addLine(to: p) }
                    if pts.count == 1 { path.addLine(to: CGPoint(x: first.x + 0.5, y: first.y)) }
                    path.lineWidth = width
                    path.lineCapStyle = .round
                    path.lineJoinStyle = .round
                    path.stroke()
                }
            }
        }
    }
}
