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
    private var nib: NibView?
    private var hintLayers: [CAShapeLayer] = []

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

    /// Hide the tool picker while a sheet or popover covers the board.
    func setToolPickerVisible(_ visible: Bool) {
        toolPicker.setVisible(visible, forFirstResponder: canvas)
        if visible { canvas.becomeFirstResponder() }
    }

    /// Replace the ink so that Undo (in the tool picker, or three-finger swipe) brings the old ink back.
    func setDrawing(_ d: PKDrawing, actionName: String) {
        let old = canvas.drawing
        canvas.undoManager?.registerUndo(withTarget: self) { $0.setDrawing(old, actionName: actionName) }
        canvas.undoManager?.setActionName(actionName)
        canvas.drawing = d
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
        nib?.setZoom(canvas.zoomScale)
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
    func animate(_ strokes: [PKStroke], speed: CGFloat, withNib: Bool = true) async {
        await withCheckedContinuation { (done: CheckedContinuation<Void, Never>) in
            animate(strokes, speed: speed, withNib: withNib) { done.resume() }
        }
    }

    private func animate(_ strokes: [PKStroke], speed: CGFloat, withNib: Bool = true, completion: @escaping () -> Void) {
        guard !strokes.isEmpty else { completion(); return }
        hideHint()
        let now = overlay.layer.convertTime(CACurrentMediaTime(), from: nil)
        let reduceMotion = UIAccessibility.isReduceMotionEnabled
        var t: CFTimeInterval = 0
        var layers: [CAShapeLayer] = []
        var lastEnd: CGPoint?
        let pen = withNib ? (nib ?? NibView(zoom: canvas.zoomScale)) : NibView(zoom: canvas.zoomScale)
        if withNib {
            if nib == nil { overlay.addSubview(pen) }
            nib = pen
            pen.stopThinking()
        }
        let ease = CAMediaTimingFunction(name: .easeInEaseOut)
        for s in strokes {
            let pts = s.path.map(\.location)
            guard let first = pts.first else { continue }
            let path = UIBezierPath()
            path.move(to: first)
            for p in pts.dropFirst() { path.addLine(to: p) }
            if pts.count == 1 { path.addLine(to: CGPoint(x: first.x + 0.5, y: first.y)) }
            var length: CGFloat = 0
            for (a, b) in zip(pts, pts.dropFirst()) { length += hypot(b.x - a.x, b.y - a.y) }
            // A short lift between strokes, a longer one between words, like a hand moving on.
            if let e = lastEnd {
                t += hypot(first.x - e.x, first.y - e.y) > speed * 0.05 ? 0.11 : 0.03
            }
            lastEnd = pts.last
            let duration = max(0.04, Double(length / speed))
            let l = CAShapeLayer()
            l.path = path.cgPath
            l.strokeColor = s.ink.color.cgColor
            l.fillColor = nil
            l.lineWidth = s.path.first?.size.width ?? 3
            l.lineCap = .round
            l.lineJoin = .round
            let a = CABasicAnimation(keyPath: reduceMotion ? "opacity" : "strokeEnd")
            a.fromValue = 0
            a.toValue = 1
            a.beginTime = now + t
            a.duration = reduceMotion ? 0.2 : duration
            a.timingFunction = ease
            a.fillMode = .backwards
            l.add(a, forKey: "write")
            overlay.layer.addSublayer(l)
            layers.append(l)
            if !reduceMotion {
                let ride = CAKeyframeAnimation(keyPath: "position")
                ride.path = path.cgPath
                ride.calculationMode = .paced
                ride.beginTime = now + t
                ride.duration = duration
                ride.timingFunction = ease
                ride.fillMode = .forwards
                ride.isRemovedOnCompletion = false
                pen.layer.add(ride, forKey: "ride\(layers.count)")
            }
            t += reduceMotion ? 0.02 : duration
        }
        if withNib, let e = lastEnd { pen.center = e }
        DispatchQueue.main.asyncAfter(deadline: .now() + t + 0.05) { [weak self] in
            if let self {
                var d = self.canvas.drawing
                d.strokes.append(contentsOf: strokes)
                self.setDrawing(d, actionName: "Claude's Writing")
            }
            layers.forEach { $0.removeFromSuperlayer() }
            completion()
        }
    }

    /// Claude's pen nib: a terracotta dot that breathes while Claude thinks and rides the ink while Claude writes.
    func showThinking(near rect: CGRect?) {
        let z = canvas.zoomScale
        let anchor = rect.map { CGPoint(x: $0.maxX + 28 / z, y: $0.midY) }
            ?? CGPoint(x: visibleRect.midX, y: visibleRect.midY)
        let pen = nib ?? NibView(zoom: z)
        if nib == nil { overlay.addSubview(pen) }
        nib = pen
        pen.layer.removeAllAnimations()
        pen.center = anchor
        pen.startThinking()
    }

    /// Lift the nib away when Claude is done.
    func hideThinking() {
        guard let pen = nib else { return }
        nib = nil
        UIView.animate(withDuration: 0.2, delay: 0.05, options: [.beginFromCurrentState]) {
            pen.alpha = 0
            pen.transform = pen.transform.scaledBy(x: 0.5, y: 0.5)
        } completion: { _ in pen.removeFromSuperview() }
    }

    // MARK: Starter hint

    /// Faint handwriting on an empty board, gone as soon as they start.
    func showHint(_ strokes: [PKStroke]) {
        hideHint(animated: false)
        for s in strokes {
            let pts = s.path.map(\.location)
            guard let first = pts.first else { continue }
            let path = UIBezierPath()
            path.move(to: first)
            for p in pts.dropFirst() { path.addLine(to: p) }
            let l = CAShapeLayer()
            l.path = path.cgPath
            l.strokeColor = Ink.claude.withAlphaComponent(0.38).cgColor
            l.fillColor = nil
            l.lineWidth = s.path.first?.size.width ?? 3
            l.lineCap = .round
            l.lineJoin = .round
            overlay.layer.addSublayer(l)
            hintLayers.append(l)
        }
        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = 0
        fade.toValue = 1
        fade.duration = 0.6
        hintLayers.forEach { $0.add(fade, forKey: "in") }
    }

    func hideHint(animated: Bool = true) {
        let old = hintLayers
        hintLayers = []
        guard animated else { old.forEach { $0.removeFromSuperlayer() }; return }
        CATransaction.begin()
        CATransaction.setAnimationDuration(0.25)
        CATransaction.setCompletionBlock { old.forEach { $0.removeFromSuperlayer() } }
        old.forEach { $0.opacity = 0 }
        CATransaction.commit()
    }

    var hasHint: Bool { !hintLayers.isEmpty }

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
        addView(for: c).appear(delay: 0)
        hideHint()
        onCardsChanged?()
    }

    /// Replace a card in place. `raised` names skills whose level just went up, so the skill map can show it.
    func updateCard(_ card: Card, raised: Set<String> = []) {
        guard let i = cards.firstIndex(where: { $0.id == card.id }) else { return addCard(card) }
        cards[i] = card
        cardViews[card.id]?.removeFromSuperview()
        addView(for: card, raised: raised)
        onCardsChanged?()
    }

    func cardFrame(_ id: UUID) -> CGRect? { cards.first(where: { $0.id == id })?.frame }

    private func removeCard(_ id: UUID) {
        guard let card = cards.first(where: { $0.id == id }) else { return }
        cards.removeAll { $0.id == id }
        cardViews[id]?.removeFromSuperview()
        cardViews[id] = nil
        canvas.undoManager?.registerUndo(withTarget: self) { $0.addCard(card) }
        canvas.undoManager?.setActionName("Delete Card")
        onCardsChanged?()
    }

    @discardableResult
    private func addView(for card: Card, raised: Set<String> = []) -> CardView {
        let v = CardView(card: card, assetURL: assetURL, raised: raised)
        v.onChange = { [weak self] c in
            guard let self, let i = self.cards.firstIndex(where: { $0.id == c.id }) else { return }
            self.cards[i] = c
            self.onCardsChanged?()
        }
        v.onDelete = { [weak self] id in self?.removeCard(id) }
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
        return v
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

/// Claude's pen nib. Sized in screen points, so it keeps its size at any zoom.
final class NibView: UIView {
    private let dot = CALayer()
    private let halo = CALayer()

    init(zoom: CGFloat) {
        super.init(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
        isUserInteractionEnabled = false
        accessibilityIdentifier = "thinking"
        halo.backgroundColor = Ink.claude.withAlphaComponent(0.22).cgColor
        halo.frame = bounds
        halo.cornerRadius = 14
        dot.backgroundColor = Ink.claude.cgColor
        dot.frame = bounds.insetBy(dx: 10, dy: 10)
        dot.cornerRadius = 4
        dot.shadowColor = Ink.claude.cgColor
        dot.shadowOpacity = 0.5
        dot.shadowRadius = 3
        dot.shadowOffset = .zero
        layer.addSublayer(halo)
        layer.addSublayer(dot)
        setZoom(zoom)
        alpha = 0
        UIView.animate(withDuration: 0.2) { self.alpha = 1 }
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    func setZoom(_ z: CGFloat) {
        let k = 1 / max(z, 0.01)
        transform = CGAffineTransform(scaleX: k, y: k)
    }

    func startThinking() {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        let breathe = CABasicAnimation(keyPath: "transform.scale")
        breathe.fromValue = 0.7
        breathe.toValue = 1.15
        breathe.duration = 0.7
        breathe.autoreverses = true
        breathe.repeatCount = .infinity
        breathe.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        halo.add(breathe, forKey: "breathe")
        let glow = CABasicAnimation(keyPath: "opacity")
        glow.fromValue = 0.5
        glow.toValue = 1
        glow.duration = 0.7
        glow.autoreverses = true
        glow.repeatCount = .infinity
        halo.add(glow, forKey: "glow")
    }

    func stopThinking() {
        halo.removeAllAnimations()
        halo.opacity = 0.6
    }
}
