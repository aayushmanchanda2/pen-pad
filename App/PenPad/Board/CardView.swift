import AVFoundation
import SwiftUI
import UIKit

/// One card on the board. Drag with a finger to move, drag the corner to resize, long-press for a menu.
final class CardView: UIView, UITextViewDelegate, UIContextMenuInteractionDelegate {
    private(set) var card: Card
    private let assetURL: (String) -> URL
    let pan = UIPanGestureRecognizer()
    private let resize = UIPanGestureRecognizer()
    private var textView: UITextView?
    private var player: AVPlayer?
    private var audio: AVAudioPlayer?
    private var playButton: UIButton?
    private let raised: Set<String>
    private var grip: UIImageView?
    private let restShadow: (opacity: Float, radius: CGFloat, y: CGFloat)

    var onChange: ((Card) -> Void)?
    var onDelete: ((UUID) -> Void)?
    var onFront: ((UUID) -> Void)?
    var onOpen: ((Card) -> Void)?
    var onEditingEnded: (() -> Void)?

    static let stickyYellow = UIColor(red: 1, green: 0.92, blue: 0.6, alpha: 1)

    init(card: Card, assetURL: @escaping (String) -> URL, raised: Set<String> = []) {
        self.card = card
        self.assetURL = assetURL
        self.raised = raised
        restShadow = card.kind == .sticky ? (opacity: 0.16, radius: 5, y: 3) : (opacity: 0.1, radius: 3, y: 1)
        super.init(frame: card.frame)
        accessibilityIdentifier = "card-\(card.kind.rawValue)"
        build()
        pan.addTarget(self, action: #selector(dragged(_:)))
        pan.allowedTouchTypes = [NSNumber(value: UITouch.TouchType.direct.rawValue)]
        addGestureRecognizer(pan)
        addInteraction(UIContextMenuInteraction(delegate: self))
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    // MARK: Building

    private func build() {
        layer.cornerRadius = 12
        layer.cornerCurve = .continuous
        layer.borderWidth = 0.5
        layer.borderColor = UIColor.black.withAlphaComponent(0.08).cgColor
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = restShadow.opacity
        layer.shadowRadius = restShadow.radius
        layer.shadowOffset = CGSize(width: 0, height: restShadow.y)
        backgroundColor = .white

        switch card.kind {
        case .sticky:
            backgroundColor = Self.stickyYellow
            layer.cornerRadius = 6
            layer.borderWidth = 0
            addTextView(font: UIFont(name: "Noteworthy-Bold", size: 22) ?? .systemFont(ofSize: 22), editable: true)
        case .text:
            if card.color == "clear" {
                backgroundColor = .clear
                layer.shadowOpacity = 0
                layer.borderWidth = 0
            }
            addTextView(font: .systemFont(ofSize: 20), editable: !card.byClaude)
            if card.byClaude { textView?.textColor = Ink.claude }
        case .image:
            let iv = UIImageView(image: card.asset.flatMap { UIImage(contentsOfFile: assetURL($0).path) })
            iv.contentMode = .scaleAspectFill
            iv.clipsToBounds = true
            iv.layer.cornerRadius = 12
            iv.layer.cornerCurve = .continuous
            fill(iv)
        case .video:
            backgroundColor = .black
            clipsToBounds = true
            if let name = card.asset {
                let p = AVPlayer(url: assetURL(name))
                let pl = AVPlayerLayer(player: p)
                pl.videoGravity = .resizeAspect
                layer.addSublayer(pl)
                player = p
            }
            addPlayButton(tint: .white)
        case .audio:
            addPlayButton(tint: Ink.claude)
            let label = UILabel()
            label.text = card.title ?? "Audio"
            label.font = .systemFont(ofSize: 17, weight: .medium)
            label.numberOfLines = 2
            label.translatesAutoresizingMaskIntoConstraints = false
            addSubview(label)
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 64),
                label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
                label.centerYAnchor.constraint(equalTo: centerYAnchor),
            ])
        case .file:
            let icon = UIImageView(image: UIImage(systemName: "doc.richtext"))
            icon.tintColor = Ink.claude
            icon.contentMode = .scaleAspectFit
            let label = UILabel()
            label.text = card.title ?? "File"
            label.font = .systemFont(ofSize: 16, weight: .medium)
            label.numberOfLines = 3
            label.textAlignment = .center
            let stack = UIStackView(arrangedSubviews: [icon, label])
            stack.axis = .vertical
            stack.spacing = 8
            fill(stack, inset: 14)
            addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(open)))
        case .skillMap:
            buildSkillMap()
        }
        if card.kind != .skillMap { addResizeHandle() }
    }

    private func fill(_ v: UIView, inset: CGFloat = 0) {
        v.translatesAutoresizingMaskIntoConstraints = false
        addSubview(v)
        NSLayoutConstraint.activate([
            v.topAnchor.constraint(equalTo: topAnchor, constant: inset),
            v.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -inset),
            v.leadingAnchor.constraint(equalTo: leadingAnchor, constant: inset),
            v.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -inset),
        ])
    }

    private func addTextView(font: UIFont, editable: Bool) {
        let tv = UITextView()
        tv.backgroundColor = .clear
        tv.font = font
        tv.text = card.text
        tv.isEditable = editable
        tv.isScrollEnabled = false
        tv.textContainerInset = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)
        tv.delegate = self
        fill(tv)
        textView = tv
    }

    private func addPlayButton(tint: UIColor) {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "play.circle.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 40)), for: .normal)
        b.tintColor = tint
        b.addTarget(self, action: #selector(togglePlay), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        b.accessibilityLabel = "Play"
        addSubview(b)
        let x = card.kind == .audio
            ? b.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10)
            : b.centerXAnchor.constraint(equalTo: centerXAnchor)
        NSLayoutConstraint.activate([x, b.centerYAnchor.constraint(equalTo: centerYAnchor)])
        playButton = b
    }

    private func buildSkillMap() {
        let host = UIHostingController(rootView: SkillMapView(title: card.title ?? "Skill map",
                                                              skills: SkillMapView.parse(card.text), raised: raised))
        host.view.backgroundColor = .clear
        fill(host.view)
    }

    private func addResizeHandle() {
        let h = UIView()
        h.backgroundColor = .clear
        let grip = UIImageView(image: UIImage(systemName: "arrow.down.right",
                                              withConfiguration: UIImage.SymbolConfiguration(pointSize: 10, weight: .semibold)))
        grip.tintColor = UIColor.black.withAlphaComponent(0.25)
        grip.contentMode = .center
        grip.frame = CGRect(x: 12, y: 12, width: 14, height: 14)
        grip.alpha = 0
        h.addSubview(grip)
        self.grip = grip
        h.translatesAutoresizingMaskIntoConstraints = false
        addSubview(h)
        NSLayoutConstraint.activate([
            h.widthAnchor.constraint(equalToConstant: 30), h.heightAnchor.constraint(equalToConstant: 30),
            h.trailingAnchor.constraint(equalTo: trailingAnchor), h.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
        resize.addTarget(self, action: #selector(resized(_:)))
        resize.allowedTouchTypes = [NSNumber(value: UITouch.TouchType.direct.rawValue)]
        h.addGestureRecognizer(resize)
        pan.require(toFail: resize)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.sublayers?.compactMap { $0 as? AVPlayerLayer }.forEach { $0.frame = bounds }
        layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: layer.cornerRadius).cgPath
    }

    // MARK: Interaction

    @objc private func dragged(_ g: UIPanGestureRecognizer) {
        guard let sv = superview else { return }
        if g.state == .began { lift(true) }
        let t = g.translation(in: sv)
        center = CGPoint(x: center.x + t.x, y: center.y + t.y)
        g.setTranslation(.zero, in: sv)
        if g.state == .ended || g.state == .cancelled {
            lift(false)
            commitFrame()
        }
    }

    /// Picked up: a little bigger, a deeper shadow, and the resize grip shows. Put down: back to rest.
    private func lift(_ up: Bool) {
        if up { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
        superview?.bringSubviewToFront(self)
        let shadow = CABasicAnimation(keyPath: "shadowRadius")
        shadow.fromValue = layer.shadowRadius
        layer.shadowRadius = up ? 14 : restShadow.radius
        layer.shadowOpacity = up ? 0.2 : restShadow.opacity
        layer.shadowOffset = CGSize(width: 0, height: up ? 8 : restShadow.y)
        shadow.duration = 0.25
        layer.add(shadow, forKey: "lift")
        UIViewPropertyAnimator(duration: 0.3, dampingRatio: up ? 0.8 : 0.9) {
            self.transform = up ? CGAffineTransform(scaleX: 1.03, y: 1.03) : .identity
            self.grip?.alpha = up ? 1 : 0
        }.startAnimation()
    }

    /// Arrive on the board: fade and grow in with a soft spring.
    func appear(delay: TimeInterval) {
        guard !UIAccessibility.isReduceMotionEnabled else {
            alpha = 0
            UIView.animate(withDuration: 0.2, delay: delay) { self.alpha = 1 }
            return
        }
        alpha = 0
        transform = CGAffineTransform(scaleX: 0.94, y: 0.94)
        UIView.animate(withDuration: 0.45, delay: delay, usingSpringWithDamping: 0.82, initialSpringVelocity: 0) {
            self.alpha = 1
            self.transform = .identity
        }
    }

    @objc private func resized(_ g: UIPanGestureRecognizer) {
        guard let sv = superview else { return }
        let t = g.translation(in: sv)
        if g.state == .began { UIView.animate(withDuration: 0.15) { self.grip?.alpha = 1 } }
        frame.size = CGSize(width: max(90, frame.width + t.x), height: max(60, frame.height + t.y))
        g.setTranslation(.zero, in: sv)
        if g.state == .ended || g.state == .cancelled {
            UIView.animate(withDuration: 0.3) { self.grip?.alpha = 0 }
            commitFrame()
        }
    }

    private func commitFrame() {
        // Use center and bounds, not frame, which includes the lift scale while the card settles.
        card.frame = CGRect(x: center.x - bounds.width / 2, y: center.y - bounds.height / 2,
                            width: bounds.width, height: bounds.height)
        onChange?(card)
    }

    @objc private func open() { onOpen?(card) }

    @objc private func togglePlay() {
        guard let name = card.asset else { return }
        let symbol: String
        if card.kind == .video, let p = player {
            if p.timeControlStatus == .playing { p.pause(); symbol = "play.circle.fill" } else {
                if let item = p.currentItem, item.currentTime() >= item.duration { p.seek(to: .zero) }
                p.play(); symbol = "pause.circle.fill"
            }
        } else {
            if audio == nil {
                try? AVAudioSession.sharedInstance().setCategory(.playback)
                audio = try? AVAudioPlayer(contentsOf: assetURL(name))
            }
            guard let a = audio else { return }
            if a.isPlaying { a.pause(); symbol = "play.circle.fill" } else { a.play(); symbol = "pause.circle.fill" }
        }
        playButton?.setImage(UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 40)), for: .normal)
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        card.text = textView.text
        onChange?(card)
        onEditingEnded?()
    }

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction,
                                configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] _ in
            guard let self else { return nil }
            var items: [UIMenuElement] = [
                UIAction(title: "Bring to Front", image: UIImage(systemName: "square.3.layers.3d.top.filled")) { _ in
                    self.onFront?(self.card.id)
                },
            ]
            if card.kind == .file || card.kind == .image || card.kind == .video {
                items.append(UIAction(title: "Open", image: UIImage(systemName: "eye")) { _ in self.onOpen?(self.card) })
            }
            items.append(UIAction(title: "Delete", image: UIImage(systemName: "trash"), attributes: .destructive) { _ in
                self.onDelete?(self.card.id)
            })
            return UIMenu(children: items)
        }
    }

    // MARK: Snapshot drawing

    /// Draw a simple picture of a card into the current context, for Claude's snapshot.
    static func drawForSnapshot(_ card: Card, in r: CGRect, scale k: CGFloat, assetURL: (String) -> URL) {
        let fill: UIColor
        switch card.kind {
        case .sticky: fill = stickyYellow
        case .text where card.color == "clear": fill = .clear
        case .video: fill = UIColor(white: 0.15, alpha: 1)
        default: fill = .white
        }
        fill.setFill()
        let box = UIBezierPath(roundedRect: r, cornerRadius: 6 * k)
        box.fill()
        UIColor(white: 0.7, alpha: 1).setStroke()
        if card.kind != .sticky && fill != .clear { box.stroke() }
        if card.kind == .image, let name = card.asset, let img = UIImage(contentsOfFile: assetURL(name).path) {
            img.draw(in: r)
            return
        }
        let text: String
        switch card.kind {
        case .sticky, .text: text = card.text
        case .skillMap: text = (card.title ?? "Skill map") + "\n" + card.text.replacingOccurrences(of: "|", with: " ")
        case .audio: text = "Audio: " + (card.title ?? "") + (card.text.isEmpty ? "" : "\n" + card.text)
        case .video: text = "Video: " + (card.title ?? "")
        case .file: text = "File: " + (card.title ?? "")
        case .image: text = "Image"
        }
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: max(9, 18 * k)),
            .foregroundColor: card.kind == .video ? UIColor.white : (card.byClaude ? Ink.claude : UIColor.black),
        ]
        NSString(string: text).draw(in: r.insetBy(dx: 8 * k, dy: 8 * k), withAttributes: attrs)
    }
}
