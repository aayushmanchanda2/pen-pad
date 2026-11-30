import PhotosUI
import QuickLook
import SwiftUI
import UniformTypeIdentifiers

/// Hosts the UIKit board in SwiftUI.
struct CanvasHost: UIViewRepresentable {
    let canvas: BoardCanvasView
    func makeUIView(context: Context) -> BoardCanvasView { canvas }
    func updateUIView(_ uiView: BoardCanvasView, context: Context) {}
}

struct BoardScreen: View {
    @StateObject private var session: BoardSession
    @StateObject private var speech = SpeechInput()
    @StateObject private var timer = FocusTimer()
    @State private var showSettings = false
    @State private var showPhotos = false
    @State private var showImporter = false
    @State private var showRecorder = false
    @State private var showTimer = false
    @State private var renaming = false
    @State private var newName = ""
    @State private var photoItem: PhotosPickerItem?
    @AppStorage(Prefs.fingerDrawsKey) private var fingerDraws = false
    @AppStorage(Prefs.autoSendKey) private var autoSend = true
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dismiss) private var dismiss

    init(board: BoardFile, store: BoardStore) {
        _session = StateObject(wrappedValue: BoardSession(board: board, store: store))
    }

    /// True while something covers the board, so the tool picker steps aside.
    private var covered: Bool { showSettings || showRecorder || showTimer || showPhotos || showImporter || renaming }

    var body: some View {
        ZStack {
            CanvasHost(canvas: session.canvas).ignoresSafeArea()
            VStack(spacing: 10) {
                HStack(alignment: .top, spacing: 12) {
                    leadingBar
                    Spacer(minLength: 12)
                    trailingBar
                }
                status
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    micButton
                }
            }
            .padding(.trailing, 24)
            .padding(.bottom, 28)
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(isPresented: $showRecorder) {
            RecorderSheet { url, seconds in
                guard let name = try? session.store.importAsset(from: url, board: session.board.id) else { return }
                session.addCard(.audio, asset: name, title: String(format: "Voice note %d:%02d", seconds / 60, seconds % 60))
            }
        }
        .photosPicker(isPresented: $showPhotos, selection: $photoItem, matching: .images)
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let img = UIImage(data: data),
                   let jpg = img.jpegData(compressionQuality: 0.85),
                   let name = try? session.store.writeAsset(jpg, ext: "jpg", board: session.board.id) {
                    session.addCard(.image, asset: name, aspect: img.size.width / max(1, img.size.height))
                }
                photoItem = nil
            }
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.item]) { result in
            guard case .success(let url) = result,
                  let name = try? session.store.importAsset(from: url, board: session.board.id) else { return }
            let type = UTType(filenameExtension: url.pathExtension) ?? .data
            let title = url.lastPathComponent
            if type.conforms(to: .image), let img = UIImage(contentsOfFile: session.store.assetURL(session.board.id, name).path) {
                session.addCard(.image, asset: name, title: title, aspect: img.size.width / max(1, img.size.height))
            } else if type.conforms(to: .movie) || type.conforms(to: .video) {
                session.addCard(.video, asset: name, title: title)
            } else if type.conforms(to: .audio) {
                session.addCard(.audio, asset: name, title: title)
            } else {
                session.addCard(.file, asset: name, title: title)
            }
        }
        .quickLookPreview($session.openURL)
        .alert("Rename board", isPresented: $renaming) {
            TextField("Name", text: $newName)
            Button("Rename") {
                session.board.name = newName.isEmpty ? "Untitled board" : newName
                session.save()
            }
            Button("Cancel", role: .cancel) {}
        }
        .onChange(of: covered) { _, isCovered in session.canvas.setToolPickerVisible(!isCovered) }
        .onChange(of: fingerDraws) { _, on in session.canvas.setFingerDraws(on) }
        .onChange(of: scenePhase) { _, phase in if phase != .active { session.save() } }
        .onDisappear {
            timer.stop()
            session.save()
        }
        .onAppear {
            timer.onFinish = { minutes in
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                Chime.play(.done)
                Task { await session.writeLocally("\(minutes) minutes done. Keep going, or take a break?") }
            }
        }
        .task {
            if Prefs.isUITest {
                try? await Task.sleep(nanoseconds: 300_000_000)
                await session.showStarterIfEmpty()
                guard session.canvas.strokeCount == 0 else { return }
                try? await Task.sleep(nanoseconds: 3_500_000_000)
                let args = ProcessInfo.processInfo.arguments
                await session.seedDemo(args.contains("ttt") ? "ttt" : "lesson")
            } else {
                try? await Task.sleep(nanoseconds: 400_000_000)
                await session.showStarterIfEmpty()
            }
        }
    }

    // MARK: Bars

    private var leadingBar: some View {
        HStack(spacing: 2) {
            Button { session.save(); dismiss() } label: { BarIcon(symbol: "chevron.left") }
                .accessibilityLabel("Boards")
                .accessibilityIdentifier("backButton")
            Button { newName = session.board.name; renaming = true } label: {
                Text(session.board.name.count > 28 ? String(session.board.name.prefix(27)) + "…" : session.board.name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.trailing, 10)
            }
            .accessibilityHint("Rename the board")
            modeMenu
        }
        .padding(.leading, 2)
        .padding(.trailing, 6)
        .frame(height: 52)
        .floatingChrome(Capsule())
    }

    private var trailingBar: some View {
        HStack(spacing: 2) {
            Button { showTimer = true } label: { BarIcon(symbol: timer.end == nil ? "timer" : "timer.circle.fill") }
                .accessibilityIdentifier("timerButton")
                .accessibilityLabel("Focus timer")
                .popover(isPresented: $showTimer, arrowEdge: .top) { TimerPicker(timer: timer) { showTimer = false } }
            addMenu
            Button { showSettings = true } label: { BarIcon(symbol: "gearshape") }
                .accessibilityIdentifier("settingsButton")
                .accessibilityLabel("Settings")
            if !autoSend {
                Button { session.send() } label: {
                    ZStack {
                        if session.thinking {
                            ProgressView().tint(Theme.claude)
                        } else {
                            BarIcon(symbol: "paperplane.fill", tint: Theme.claude)
                        }
                    }
                    .frame(width: 44, height: 44)
                }
                .accessibilityIdentifier("sendButton")
                .accessibilityLabel("Send to Claude")
            }
        }
        .padding(.horizontal, 6)
        .frame(height: 52)
        .floatingChrome(Capsule())
    }

    /// Messages, the live transcript and the running timer, in one place at the top.
    @ViewBuilder private var status: some View {
        VStack(spacing: 8) {
            if let m = session.message {
                Banner(text: m) { session.message = nil }
            }
            if let e = speech.error {
                Banner(text: e) { speech.error = nil }
            }
            if speech.isRecording {
                HStack(spacing: 10) {
                    Image(systemName: "waveform")
                        .symbolEffect(.variableColor.iterative, options: .repeating)
                        .foregroundStyle(Theme.claude)
                    Text(speech.text.isEmpty ? "Listening…" : speech.text)
                        .font(.system(size: 17))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .frame(maxWidth: 620)
                .floatingChrome(Capsule())
                .accessibilityIdentifier("transcript")
                .transition(.move(edge: .top).combined(with: .opacity))
            }
            if let end = timer.end {
                TimerPill(end: end, minutes: timer.minutes) { showTimer = true }
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(Theme.spring, value: speech.isRecording)
        .animation(Theme.spring, value: timer.end)
        .animation(Theme.spring, value: session.message)
    }

    private var modeMenu: some View {
        Menu {
            Picker("Mode", selection: Binding(get: { session.board.mode }, set: { session.setMode($0) })) {
                ForEach(Mode.allCases) { m in Label(m.label, systemImage: m.symbol).tag(m) }
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: session.board.mode.symbol)
                    .contentTransition(.symbolEffect(.replace))
                Text(session.board.mode.label)
                    .contentTransition(.interpolate)
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 12)
            .frame(height: 34)
            .background(Theme.ink.opacity(0.06), in: Capsule())
        }
        .accessibilityIdentifier("modeMenu")
        .accessibilityLabel("Mode: \(session.board.mode.label)")
    }

    private var addMenu: some View {
        Menu {
            Button { session.addCard(.sticky) } label: { Label("Sticky note", systemImage: "note.text") }
            Button { session.addCard(.text) } label: { Label("Text", systemImage: "textformat") }
            Button { showPhotos = true } label: { Label("Photo", systemImage: "photo") }
            Button { showRecorder = true } label: { Label("Voice note", systemImage: "mic") }
            Button { showImporter = true } label: { Label("File, video or audio", systemImage: "doc") }
        } label: {
            BarIcon(symbol: "plus")
        }
        .accessibilityIdentifier("addMenu")
        .accessibilityLabel("Add")
    }

    /// Tap to talk, tap again to send what you said.
    private var micButton: some View {
        Button {
            if speech.isRecording {
                Task {
                    let heard = await speech.stop()
                    if !heard.isEmpty { session.send(spoken: heard) }
                }
            } else {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                Task { await speech.start() }
            }
        } label: {
            ZStack {
                Circle().fill(speech.isRecording ? Theme.ink : Theme.claude)
                Image(systemName: speech.isRecording ? "arrow.up" : "mic.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
                    .contentTransition(.symbolEffect(.replace))
            }
            .frame(width: 60, height: 60)
            .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
        }
        .buttonStyle(PressScale())
        .animation(Theme.spring, value: speech.isRecording)
        .accessibilityIdentifier("micButton")
        .accessibilityLabel(speech.isRecording ? "Send what you said" : "Talk to Claude")
    }
}

/// Buttons sink a little under the finger, on touch down.
struct PressScale: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.spring(response: 0.2, dampingFraction: 0.9), value: configuration.isPressed)
    }
}

// MARK: Focus timer

@MainActor
final class FocusTimer: ObservableObject {
    @Published private(set) var end: Date?
    @Published private(set) var minutes = 25
    var onFinish: (@MainActor (Int) -> Void)?
    private var task: Task<Void, Never>?

    func start(_ m: Int) {
        task?.cancel()
        minutes = m
        end = Date().addingTimeInterval(Double(m * 60))
        task = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(m) * 60 * 1_000_000_000)
            guard !Task.isCancelled, let self else { return }
            self.end = nil
            self.onFinish?(m)
        }
    }

    /// Stopping early is fine. There is no "failed" state.
    func stop() {
        task?.cancel()
        end = nil
    }
}

private struct TimerPicker: View {
    @ObservedObject var timer: FocusTimer
    let close: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Focus for")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                ForEach([15, 25, 45], id: \.self) { m in
                    Button {
                        timer.start(m)
                        close()
                    } label: {
                        VStack(spacing: 2) {
                            Text("\(m)")
                                .font(.system(size: 30, weight: .semibold, design: .rounded).monospacedDigit())
                            Text("min").font(.system(size: 13, weight: .medium))
                        }
                        .foregroundStyle(Theme.ink)
                        .frame(width: 84, height: 84)
                        .background(Theme.ink.opacity(0.05), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    .buttonStyle(PressScale())
                    .accessibilityLabel("\(m) minutes")
                }
            }
            if timer.end != nil {
                Button(role: .destructive) {
                    timer.stop()
                    close()
                } label: {
                    Text("Stop timer").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(20)
        .presentationCompactAdaptation(.popover)
    }
}

/// The running timer: a quiet ring and minutes left. Tap it to change or stop.
private struct TimerPill: View {
    let end: Date
    let minutes: Int
    let tap: () -> Void

    var body: some View {
        Button(action: tap) {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let left = max(0, end.timeIntervalSince(context.date))
                HStack(spacing: 8) {
                    ZStack {
                        Circle().stroke(Theme.ink.opacity(0.12), lineWidth: 2.5)
                        Circle()
                            .trim(from: 0, to: left / Double(minutes * 60))
                            .stroke(Theme.claude, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                    }
                    .frame(width: 16, height: 16)
                    Text(String(format: "%d:%02d", Int(left) / 60, Int(left) % 60))
                        .font(.system(size: 15, weight: .semibold, design: .rounded).monospacedDigit())
                        .foregroundStyle(Theme.ink)
                }
                .padding(.horizontal, 14)
                .frame(height: 36)
            }
        }
        .buttonStyle(PressScale())
        .floatingChrome(Capsule())
        .accessibilityLabel("Focus timer running")
    }
}

private struct Banner: View {
    let text: String
    let dismiss: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.circle.fill").foregroundStyle(.orange)
            Text(text).font(.callout)
            Button(action: dismiss) { Image(systemName: "xmark") }.buttonStyle(.plain).foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16).padding(.vertical, 10)
        .floatingChrome(Capsule())
        .accessibilityIdentifier("banner")
    }
}

private struct RecorderSheet: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var recorder = AudioNoteRecorder()
    let done: (URL, Int) -> Void

    var body: some View {
        VStack(spacing: 24) {
            Text("Voice Note").font(.title2.weight(.semibold))
            Text(String(format: "%d:%02d", recorder.seconds / 60, recorder.seconds % 60))
                .font(.system(size: 48, weight: .light, design: .rounded).monospacedDigit())
            Button {
                if recorder.isRecording {
                    let secs = recorder.seconds
                    if let url = recorder.stop() { done(url, secs) }
                    dismiss()
                } else {
                    Task { _ = await recorder.start() }
                }
            } label: {
                Image(systemName: recorder.isRecording ? "stop.circle.fill" : "record.circle")
                    .font(.system(size: 72))
                    .foregroundStyle(.red)
            }
            Button("Cancel", role: .cancel) {
                _ = recorder.stop()
                dismiss()
            }
        }
        .padding(40)
        .presentationDetents([.medium])
    }
}
