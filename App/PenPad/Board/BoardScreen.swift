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
    @State private var showSettings = false
    @State private var showPhotos = false
    @State private var showImporter = false
    @State private var showRecorder = false
    @State private var renaming = false
    @State private var newName = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var pressing = false
    @AppStorage(Prefs.fingerDrawsKey) private var fingerDraws = false
    @Environment(\.scenePhase) private var scenePhase

    init(board: BoardFile, store: BoardStore) {
        _session = StateObject(wrappedValue: BoardSession(board: board, store: store))
    }

    var body: some View {
        ZStack {
            CanvasHost(canvas: session.canvas).ignoresSafeArea()
            VStack(spacing: 10) {
                if let m = session.message {
                    Banner(text: m) { session.message = nil }
                }
                if let e = speech.error {
                    Banner(text: e) { speech.error = nil }
                }
                if speech.isRecording {
                    Text(speech.text.isEmpty ? "Listening…" : speech.text)
                        .font(.title3)
                        .padding(.horizontal, 18).padding(.vertical, 10)
                        .background(.regularMaterial, in: Capsule())
                        .accessibilityIdentifier("transcript")
                }
                Spacer()
            }
            .padding(.top, 12)
            HStack {
                Spacer()
                micButton.padding(.trailing, 22)
            }
        }
        .navigationTitle(session.board.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarTitleMenu {
            Button { newName = session.board.name; renaming = true } label: { Label("Rename", systemImage: "pencil") }
        }
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                modeMenu
                addMenu
                Button { showSettings = true } label: { Image(systemName: "gearshape") }
                    .accessibilityIdentifier("settingsButton")
                    .accessibilityLabel("Settings")
                Button { session.send() } label: {
                    if session.thinking {
                        ProgressView()
                    } else {
                        Label("Send", systemImage: "paperplane.fill").labelStyle(.titleAndIcon)
                    }
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("sendButton")
            }
        }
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
        .onChange(of: fingerDraws) { _, on in session.canvas.setFingerDraws(on) }
        .onChange(of: scenePhase) { _, phase in if phase != .active { session.save() } }
        .onDisappear { session.save() }
        .task {
            guard Prefs.isUITest, session.canvas.strokeCount == 0 else { return }
            try? await Task.sleep(nanoseconds: 700_000_000)
            let args = ProcessInfo.processInfo.arguments
            await session.seedDemo(args.contains("ttt") ? "ttt" : "lesson")
        }
    }

    private var modeMenu: some View {
        Menu {
            Picker("Mode", selection: Binding(get: { session.board.mode }, set: { session.setMode($0) })) {
                ForEach(Mode.allCases) { m in Label(m.label, systemImage: m.symbol).tag(m) }
            }
        } label: {
            Label(session.board.mode.label, systemImage: session.board.mode.symbol).labelStyle(.titleAndIcon)
        }
        .accessibilityIdentifier("modeMenu")
    }

    private var addMenu: some View {
        Menu {
            Button { session.addCard(.sticky) } label: { Label("Sticky Note", systemImage: "note.text") }
            Button { session.addCard(.text) } label: { Label("Text", systemImage: "textformat") }
            Button { showPhotos = true } label: { Label("Photo", systemImage: "photo") }
            Button { showRecorder = true } label: { Label("Voice Note", systemImage: "mic") }
            Button { showImporter = true } label: { Label("File, Video or Audio", systemImage: "doc") }
        } label: {
            Image(systemName: "plus.square.on.square")
        }
        .accessibilityIdentifier("addMenu")
        .accessibilityLabel("Add")
    }

    private var micButton: some View {
        Image(systemName: speech.isRecording ? "waveform" : "mic.fill")
            .font(.system(size: 26, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 68, height: 68)
            .background(Circle().fill(speech.isRecording ? Color.red : Color(Ink.claude)))
            .shadow(color: .black.opacity(0.2), radius: 8, y: 3)
            .scaleEffect(pressing ? 1.1 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: pressing)
            .accessibilityIdentifier("micButton")
            .accessibilityLabel("Hold to talk")
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        guard !pressing else { return }
                        pressing = true
                        Task { await speech.start() }
                    }
                    .onEnded { _ in
                        pressing = false
                        Task {
                            let heard = await speech.stop()
                            if !heard.isEmpty { session.send(spoken: heard) }
                        }
                    }
            )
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
        .background(.regularMaterial, in: Capsule())
        .shadow(color: .black.opacity(0.1), radius: 6, y: 2)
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
