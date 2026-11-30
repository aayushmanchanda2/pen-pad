import PencilKit
import UIKit

enum Ink {
    static let claude = UIColor(red: 0.71, green: 0.33, blue: 0.16, alpha: 1)
    static let paper = UIColor(red: 0.988, green: 0.98, blue: 0.965, alpha: 1)

    static func color(_ name: String) -> UIColor {
        switch name {
        case "red": return UIColor(red: 0.85, green: 0.18, blue: 0.15, alpha: 1)
        case "green": return UIColor(red: 0.13, green: 0.58, blue: 0.3, alpha: 1)
        case "blue": return UIColor(red: 0.12, green: 0.4, blue: 0.85, alpha: 1)
        case "black": return .black
        default: return claude
        }
    }
}

/// A picture of the visible board, and how its pixels map to board points.
struct BoardSnapshot {
    var png: Data
    var size: CGSize
    /// The board point at pixel (0, 0).
    var origin: CGPoint
    /// Pixels per board point.
    var scale: CGFloat

    func toBoard(_ x: Double, _ y: Double) -> CGPoint {
        CGPoint(x: origin.x + CGFloat(x) / scale, y: origin.y + CGFloat(y) / scale)
    }

    func toPixels(_ r: CGRect) -> CGRect {
        CGRect(x: (r.minX - origin.x) * scale, y: (r.minY - origin.y) * scale, width: r.width * scale, height: r.height * scale)
    }
}

/// A view that lets touches through wherever it has no subview.
final class PassthroughView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === self ? nil : hit
    }
}

/// The board: PencilKit ink, with cards and Claude's ink-in-progress on layers that scroll and zoom with it.
/// Card frames and stroke points share one coordinate space, board points.
final class BoardCanvasView: UIView, PKCanvasViewDelegate, UIPencilInteractionDelegate {
    static let boardSize = CGSize(width: 12000, height: 12000)

    let canvas = PKCanvasView()
    private let cardsLayer = PassthroughView()
    private let overlay = UIView()
    private let toolPicker = PKToolPicker()
    private var cardViews: [UUID: CardView] = [:]
    private var didSetViewport = false
    private var thinkingView: ThinkingDots?

    var initialViewport: Viewport?
    var assetURL: (String) -> URL = { URL(fileURLWithPath: $0) }
    var onUserBeganInk: (() -> Void)?
    var onUserEndedInk: (() -> Void)?
    var onDrawingChanged: (() -> Void)?
    var onCardsChanged: (() -> Void)?
    var onPencilDoubleTap: (() -> Void)?
    var onOpenCard: ((Card) -> Void)?
    private(set) var cards: [Card] = []

    init(drawing: PKDrawing, cards: [Card]) {
        super.init(frame: .zero)
        overrideUserInterfaceStyle = .light
        backgroundColor = Ink.paper
        canvas.drawing = drawing
        canvas.backgroundColor = Ink.paper
        canvas.isOpaque = true
        canvas.delegate = self
        canvas.minimumZoomScale = 0.25
        canvas.maximumZoomScale = 4
        canvas.contentInsetAdjustmentBehavior = .never
        canvas.showsVerticalScrollIndicator = false
        canvas.showsHorizontalScrollIndicator = false
        canvas.drawingPolicy = Prefs.fingerDraws ? .anyInput : .pencilOnly
        canvas.tool = PKInkingTool(.pen, color: .black, width: 3)
        canvas.accessibilityIdentifier = "board"
        addSubview(canvas)
        for v in [cardsLayer, overlay] {
            v.backgroundColor = .clear
            v.layer.anchorPoint = .zero
            v.bounds = CGRect(origin: .zero, size: Self.boardSize)
            v.layer.position = .zero
            canvas.addSubview(v)
        }
        overlay.isUserInteractionEnabled = false
        let pencil = UIPencilInteraction()
        pencil.delegate = self
        addInteraction(pencil)
        toolPicker.addObserver(canvas)
        setCards(cards)
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    // MARK: Layout and viewport

    override func layoutSubviews() {
        super.layoutSubviews()
        canvas.frame = bounds
        if !didSetViewport, bounds.width > 0 {
            didSetViewport = true
            let z = CGFloat(initialViewport?.zoom ?? 1)
            canvas.zoomScale = z
            updateContentSize()
            let c = initialViewport.map { CGPoint(x: $0.x, y: $0.y) }
                ?? CGPoint(x: Self.boardSize.width / 2, y: Self.boardSize.height / 2)
            canvas.contentOffset = CGPoint(x: c.x * z - bounds.width / 2, y: c.y * z - bounds.height / 2)
        }
        syncLayers()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil else { return }
        toolPicker.setVisible(true, forFirstResponder: canvas)
        canvas.becomeFirstResponder()
    }

    func focusCanvas() { canvas.becomeFirstResponder() }

    private func updateContentSize() {
        let z = canvas.zoomScale
        canvas.contentSize = CGSize(width: Self.boardSize.width * z, height: Self.boardSize.height * z)
    }

    private func syncLayers() {
        let z = canvas.zoomScale
        for v in [cardsLayer, overlay] {
            v.transform = CGAffineTransform(scaleX: z, y: z)
            v.layer.position = .zero
        }
        canvas.bringSubviewToFront(cardsLayer)
        canvas.bringSubviewToFront(overlay)
    }

    var zoom: CGFloat { canvas.zoomScale }

    /// The part of the board on screen, in board points.
    var visibleRect: CGRect {
        let z = canvas.zoomScale
        return CGRect(x: canvas.contentOffset.x / z, y: canvas.contentOffset.y / z,
                      width: canvas.bounds.width / z, height: canvas.bounds.height / z)
    }

    var viewport: Viewport {
        let r = visibleRect
        return Viewport(x: Double(r.midX), y: Double(r.midY), zoom: Double(canvas.zoomScale))
    }

    func reveal(_ rect: CGRect) {
        let z = canvas.zoomScale
        let r = CGRect(x: rect.minX * z, y: rect.minY * z, width: rect.width * z, height: rect.height * z).insetBy(dx: -40, dy: -40)
        canvas.scrollRectToVisible(r, animated: true)
    }

    // MARK: PencilKit

    func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) { onDrawingChanged?() }
    func canvasViewDidBeginUsingTool(_ canvasView: PKCanvasView) { onUserBeganInk?() }
    func canvasViewDidEndUsingTool(_ canvasView: PKCanvasView) { onUserEndedInk?() }

    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        updateContentSize()
        syncLayers()
    }

    func pencilInteractionDidTap(_ interaction: UIPencilInteraction) { onPencilDoubleTap?() }

    func setFingerDraws(_ on: Bool) { canvas.drawingPolicy = on ? .anyInput : .pencilOnly }

    var strokeCount: Int { canvas.drawing.strokes.count }

    /// The bounds of strokes added after the first `count`, if any.
    func inkBounds(after count: Int) -> CGRect? {
        let strokes = canvas.drawing.strokes
        guard strokes.count > count else { return nil }
        return strokes[count...].map(\.renderBounds).reduce(CGRect.null) { $0.union($1) }
    }

    /// Bounds of everything already on the board near `rect`, to keep new writing off it.
    func obstacles(near rect: CGRect) -> [CGRect] {
        let area = rect.insetBy(dx: -400, dy: -400)
        return canvas.drawing.strokes.map(\.renderBounds).filter { $0.intersects(area) }
            + cards.map(\.frame).filter { $0.intersects(area) }
    }

    // MARK: Claude's ink

    /// Draw strokes as if written, at `speed` board points per second, then keep them as PencilKit ink.
    func animate(_ strokes: [PKStroke], speed: CGFloat) async {
        await withCheckedContinuation { (done: CheckedContinuation<Void, Never>) in
            animate(strokes, speed: speed) { done.resume() }
        }
    }

    private func animate(_ strokes: [PKStroke], speed: CGFloat, completion: @escaping () -> Void) {
        guard !strokes.isEmpty else { completion(); return }
        let now = overlay.layer.convertTime(CACurrentMediaTime(), from: nil)
        var t: CFTimeInterval = 0
        var layers: [CAShapeLayer] = []
        for s in strokes {
            let pts = s.path.map(\.location)
            guard let first = pts.first else { continue }
            let path = UIBezierPath()
            path.move(to: first)
            for p in pts.dropFirst() { path.addLine(to: p) }
            if pts.count == 1 { path.addLine(to: CGPoint(x: first.x + 0.5, y: first.y)) }
            var length: CGFloat = 0
            for (a, b) in zip(pts, pts.dropFirst()) { length += hypot(b.x - a.x, b.y - a.y) }
            let duration = max(0.03, Double(length / speed))
            let l = CAShapeLayer()
            l.path = path.cgPath
            l.strokeColor = s.ink.color.cgColor
            l.fillColor = nil
            l.lineWidth = s.path.first?.size.width ?? 3
            l.lineCap = .round
            l.lineJoin = .round
            let a = CABasicAnimation(keyPath: "strokeEnd")
            a.fromValue = 0
            a.toValue = 1
            a.beginTime = now + t
            a.duration = duration
            a.fillMode = .backwards
            l.add(a, forKey: "write")
            overlay.layer.addSublayer(l)
            layers.append(l)
            t += duration + 0.025
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + t + 0.05) { [weak self] in
            if let self {
                var d = self.canvas.drawing
                d.strokes.append(contentsOf: strokes)
                self.canvas.drawing = d
            }
            layers.forEach { $0.removeFromSuperlayer() }
            completion()
        }
    }

    func showThinking(near rect: CGRect?) {
        hideThinking()
        let z = canvas.zoomScale
        let v = ThinkingDots()
        let size = CGSize(width: 64 / z, height: 28 / z)
        let anchor = rect.map { CGPoint(x: $0.maxX + 16 / z, y: $0.midY - size.height / 2) }
            ?? CGPoint(x: visibleRect.midX - size.width / 2, y: visibleRect.midY)
        v.frame = CGRect(origin: anchor, size: size)
        overlay.addSubview(v)
        thinkingView = v
    }

    func hideThinking() {
        thinkingView?.removeFromSuperview()
        thinkingView = nil
    }

    // MARK: Cards

    func setCards(_ new: [Card]) {
        cardViews.values.forEach { $0.removeFromSuperview() }
        cardViews = [:]
        cards = new
        for c in new.sorted(by: { $0.z < $1.z }) { addView(for: c) }
    }

    func addCard(_ card: Card) {
        var c = card
        c.z = (cards.map(\.z).max() ?? 0) + 1
        cards.append(c)
        addView(for: c)
        onCardsChanged?()
    }

    func updateCard(_ card: Card) {
        guard let i = cards.firstIndex(where: { $0.id == card.id }) else { return addCard(card) }
        cards[i] = card
        cardViews[card.id]?.removeFromSuperview()
        addView(for: card)
        onCardsChanged?()
    }

    private func addView(for card: Card) {
        let v = CardView(card: card, assetURL: assetURL)
        v.onChange = { [weak self] c in
            guard let self, let i = self.cards.firstIndex(where: { $0.id == c.id }) else { return }
            self.cards[i] = c
            self.onCardsChanged?()
        }
        v.onDelete = { [weak self] id in
            guard let self else { return }
            self.cards.removeAll { $0.id == id }
            self.cardViews[id]?.removeFromSuperview()
            self.cardViews[id] = nil
            self.onCardsChanged?()
        }
        v.onFront = { [weak self] id in
            guard let self, let i = self.cards.firstIndex(where: { $0.id == id }) else { return }
            self.cards[i].z = (self.cards.map(\.z).max() ?? 0) + 1
            if let cv = self.cardViews[id] { self.cardsLayer.bringSubviewToFront(cv) }
            self.onCardsChanged?()
        }
        v.onOpen = { [weak self] c in self?.onOpenCard?(c) }
        v.onEditingEnded = { [weak self] in self?.focusCanvas() }
        cardsLayer.addSubview(v)
        cardViews[card.id] = v
        canvas.panGestureRecognizer.require(toFail: v.pan)
    }

    // MARK: Snapshot

    /// Render the visible board for Claude, with a labelled pixel grid every 100 pixels.
    func snapshot(maxSide: CGFloat = 1280) -> BoardSnapshot {
        let rect = visibleRect
        let k = min(2, maxSide / max(rect.width, rect.height))
        let size = CGSize(width: (rect.width * k).rounded(), height: (rect.height * k).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        var ink = UIImage()
        UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
            ink = canvas.drawing.image(from: rect, scale: k)
        }
        let image = UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            Ink.paper.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            for card in cards.sorted(by: { $0.z < $1.z }) where card.frame.intersects(rect) {
                let r = CGRect(x: (card.x - rect.minX) * k, y: (card.y - rect.minY) * k, width: card.width * k, height: card.height * k)
                CardView.drawForSnapshot(card, in: r, scale: k, assetURL: assetURL)
            }
            ink.draw(in: CGRect(origin: .zero, size: size))
            let grid = UIColor(red: 0.3, green: 0.5, blue: 0.95, alpha: 0.22)
            let label: [NSAttributedString.Key: Any] = [
                .font: UIFont.monospacedDigitSystemFont(ofSize: 11, weight: .regular),
                .foregroundColor: UIColor(red: 0.3, green: 0.45, blue: 0.85, alpha: 0.75),
            ]
            grid.setStroke()
            let path = UIBezierPath()
            path.lineWidth = 1
            var x: CGFloat = 100
            while x < size.width {
                path.move(to: CGPoint(x: x, y: 0)); path.addLine(to: CGPoint(x: x, y: size.height))
                NSString(string: "\(Int(x))").draw(at: CGPoint(x: x + 2, y: 2), withAttributes: label)
                x += 100
            }
            var y: CGFloat = 100
            while y < size.height {
                path.move(to: CGPoint(x: 0, y: y)); path.addLine(to: CGPoint(x: size.width, y: y))
                NSString(string: "\(Int(y))").draw(at: CGPoint(x: 2, y: y + 2), withAttributes: label)
                y += 100
            }
            path.stroke()
        }
        return BoardSnapshot(png: image.pngData() ?? Data(), size: size, origin: rect.origin, scale: k)
    }
}

/// Three pulsing dots where Claude is about to write.
final class ThinkingDots: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        accessibilityIdentifier = "thinking"
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        let d = bounds.height * 0.32
        for i in 0..<3 {
            let dot = CALayer()
            dot.backgroundColor = Ink.claude.cgColor
            dot.cornerRadius = d / 2
            dot.frame = CGRect(x: bounds.width * (0.2 + 0.3 * CGFloat(i)) - d / 2, y: bounds.midY - d / 2, width: d, height: d)
            let a = CABasicAnimation(keyPath: "opacity")
            a.fromValue = 0.2
            a.toValue = 1
            a.duration = 0.5
            a.autoreverses = true
            a.repeatCount = .infinity
            a.beginTime = CACurrentMediaTime() + 0.15 * Double(i)
            dot.add(a, forKey: "pulse")
            layer.addSublayer(dot)
        }
    }
}
