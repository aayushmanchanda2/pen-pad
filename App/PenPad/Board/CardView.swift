import AVFoundation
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

    var onChange: ((Card) -> Void)?
    var onDelete: ((UUID) -> Void)?
    var onFront: ((UUID) -> Void)?
    var onOpen: ((Card) -> Void)?
    var onEditingEnded: (() -> Void)?

    static let stickyYellow = UIColor(red: 1, green: 0.91, blue: 0.55, alpha: 1)

    init(card: Card, assetURL: @escaping (String) -> URL) {
        self.card = card
        self.assetURL = assetURL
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
        layer.cornerRadius = 10
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.12
        layer.shadowRadius = 6
        layer.shadowOffset = CGSize(width: 0, height: 2)
        backgroundColor = .white

        switch card.kind {
        case .sticky:
            backgroundColor = Self.stickyYellow
            layer.cornerRadius = 4
            addTextView(font: UIFont(name: "Noteworthy-Bold", size: 22) ?? .systemFont(ofSize: 22), editable: true)
        case .text:
            if card.color == "clear" {
                backgroundColor = .clear
                layer.shadowOpacity = 0
            } else {
                layer.borderWidth = 1
                layer.borderColor = UIColor(white: 0.85, alpha: 1).cgColor
            }
            addTextView(font: .systemFont(ofSize: 20), editable: !card.byClaude)
            if card.byClaude { textView?.textColor = Ink.claude }
        case .image:
            let iv = UIImageView(image: card.asset.flatMap { UIImage(contentsOfFile: assetURL($0).path) })
            iv.contentMode = .scaleAspectFill
            iv.clipsToBounds = true
            iv.layer.cornerRadius = 10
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
            layer.borderWidth = 1
            layer.borderColor = Ink.claude.withAlphaComponent(0.35).cgColor
            buildSkillMap()
        }
        addResizeHandle()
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
        let title = UILabel()
        title.text = card.title ?? "Skill map"
        title.font = .systemFont(ofSize: 18, weight: .semibold)
        var rows: [UIView] = [title]
        for line in card.text.split(separator: "\n") {
            // Each line is "name|level|focus".
            let parts = line.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard parts.count >= 2 else { continue }
            let level = max(0, min(5, Int(parts[1]) ?? 0))
            let focus = parts.count > 2 && parts[2] == "1"
            let name = UILabel()
            name.text = (focus ? "→ " : "") + parts[0]
            name.font = .systemFont(ofSize: 15, weight: focus ? .semibold : .regular)
            name.setContentHuggingPriority(.defaultLow, for: .horizontal)
            let bar = UIStackView()
            bar.spacing = 3
            for i in 0..<5 {
                let seg = UIView()
                seg.backgroundColor = i < level ? Ink.claude : UIColor(white: 0.88, alpha: 1)
                seg.layer.cornerRadius = 2
                seg.widthAnchor.constraint(equalToConstant: 16).isActive = true
                seg.heightAnchor.constraint(equalToConstant: 10).isActive = true
                bar.addArrangedSubview(seg)
            }
            let num = UILabel()
            num.text = "\(level)/5"
            num.font = .monospacedDigitSystemFont(ofSize: 13, weight: .regular)
            num.textColor = .secondaryLabel
            let row = UIStackView(arrangedSubviews: [name, bar, num])
            row.spacing = 10
            row.alignment = .center
            rows.append(row)
        }
        let stack = UIStackView(arrangedSubviews: rows)
        stack.axis = .vertical
        stack.spacing = 10
        stack.alignment = .fill
        let wrap = UIView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        wrap.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: wrap.topAnchor),
            stack.leadingAnchor.constraint(equalTo: wrap.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: wrap.trailingAnchor),
        ])
        fill(wrap, inset: 16)
    }

    private func addResizeHandle() {
        let h = UIView()
        h.backgroundColor = .clear
        let grip = UIImageView(image: UIImage(systemName: "arrow.down.right"))
        grip.tintColor = UIColor(white: 0.55, alpha: 0.8)
        grip.frame = CGRect(x: 10, y: 10, width: 14, height: 14)
        h.addSubview(grip)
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
        let t = g.translation(in: sv)
        center = CGPoint(x: center.x + t.x, y: center.y + t.y)
        g.setTranslation(.zero, in: sv)
        if g.state == .ended || g.state == .cancelled { commitFrame() }
    }

    @objc private func resized(_ g: UIPanGestureRecognizer) {
        guard let sv = superview else { return }
        let t = g.translation(in: sv)
        frame.size = CGSize(width: max(90, frame.width + t.x), height: max(60, frame.height + t.y))
        g.setTranslation(.zero, in: sv)
        if g.state == .ended || g.state == .cancelled { commitFrame() }
    }

    private func commitFrame() {
        card.frame = frame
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
