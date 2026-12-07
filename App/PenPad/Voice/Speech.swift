import AVFoundation
import Speech

/// Hold-to-talk speech recognition, on the device where the iPad supports it.
@MainActor
final class SpeechInput: ObservableObject {
    @Published var isRecording = false
    @Published var text = ""
    @Published var error: String?

    private let recognizer = SFSpeechRecognizer()
    private let engine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var gotFinal = false
    private var wanted = false

    func start() async {
        guard !isRecording else { return }
        wanted = true
        error = nil
        text = ""
        gotFinal = false
        let speechOK = await withCheckedContinuation { (c: CheckedContinuation<Bool, Never>) in
            SFSpeechRecognizer.requestAuthorization { c.resume(returning: $0 == .authorized) }
        }
        let micOK = await AVAudioApplication.requestRecordPermission()
        guard wanted else { return }
        guard speechOK, micOK else {
            error = "Allow the microphone and speech recognition in Settings to talk to Claude."
            return
        }
        guard let recognizer, recognizer.isAvailable else {
            error = "Speech recognition is not available right now."
            return
        }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
            let req = SFSpeechAudioBufferRecognitionRequest()
            req.shouldReportPartialResults = true
            if recognizer.supportsOnDeviceRecognition { req.requiresOnDeviceRecognition = true }
            request = req
            let input = engine.inputNode
            input.removeTap(onBus: 0)
            input.installTap(onBus: 0, bufferSize: 1024, format: input.outputFormat(forBus: 0)) { buffer, _ in
                req.append(buffer)
            }
            engine.prepare()
            try engine.start()
            isRecording = true
            task = recognizer.recognitionTask(with: req) { [weak self] result, err in
                Task { @MainActor in
                    guard let self else { return }
                    if let result { self.text = result.bestTranscription.formattedString }
                    if err != nil || (result?.isFinal ?? false) { self.gotFinal = true }
                }
            }
        } catch {
            self.error = "Could not start the microphone: \(error.localizedDescription)"
        }
    }

    /// Stop listening and return what was heard.
    func stop() async -> String {
        wanted = false
        guard isRecording else { return text }
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        isRecording = false
        // Wait up to 1.2 s for the final transcript.
        for _ in 0..<12 where !gotFinal {
            try? await Task.sleep(nanoseconds: 100_000_000)
        }
        task?.cancel()
        task = nil
        request = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// Records a voice note for an audio card.
@MainActor
final class AudioNoteRecorder: ObservableObject {
    @Published var isRecording = false
    @Published var seconds = 0
    private var recorder: AVAudioRecorder?
    private var timer: Timer?
    private(set) var url: URL?

    func start() async -> Bool {
        guard await AVAudioApplication.requestRecordPermission() else { return false }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".m4a")
        do {
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, options: .defaultToSpeaker)
            try AVAudioSession.sharedInstance().setActive(true)
            let r = try AVAudioRecorder(url: url, settings: [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC), AVSampleRateKey: 44_100, AVNumberOfChannelsKey: 1,
            ])
            r.record()
            recorder = r
            self.url = url
            isRecording = true
            seconds = 0
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                Task { @MainActor in self?.seconds += 1 }
            }
            return true
        } catch {
            return false
        }
    }

    func stop() -> URL? {
        recorder?.stop()
        timer?.invalidate()
        isRecording = false
        return url
    }
}
