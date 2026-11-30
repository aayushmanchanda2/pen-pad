import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Prefs.modelKey) private var model = ClaudeModel.opus.rawValue
    @AppStorage(Prefs.handKey) private var hand = "wsqyb"
    @AppStorage(Prefs.inkSizeKey) private var inkSize = 34.0
    @AppStorage(Prefs.autoSendKey) private var autoSend = true
    @AppStorage(Prefs.autoSendDelayKey) private var autoSendDelay = 1.5
    @AppStorage(Prefs.speakKey) private var speak = false
    @AppStorage(Prefs.fingerDrawsKey) private var fingerDraws = false
    @AppStorage(Prefs.typedKey) private var typed = false
    @State private var key = ""
    @State private var hasKey = Keychain.apiKey != nil

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if hasKey {
                        LabeledContent("API key", value: "Saved in Keychain")
                        Button("Remove key", role: .destructive) { Keychain.apiKey = nil; hasKey = false }
                    } else {
                        SecureField("Paste your Anthropic API key", text: $key)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .accessibilityIdentifier("apiKeyField")
                        Button("Save key") {
                            Keychain.apiKey = key
                            key = ""
                            hasKey = Keychain.apiKey != nil
                        }
                        .disabled(key.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    Picker("Model", selection: $model) {
                        ForEach(ClaudeModel.allCases) { Text($0.label).tag($0.rawValue) }
                    }
                } header: {
                    Text("Claude")
                } footer: {
                    Text("The key stays in this iPad's Keychain and is sent only to api.anthropic.com. Set a monthly spend limit for it at console.anthropic.com.")
                }

                Section("Claude's handwriting") {
                    Picker("Hand", selection: $hand) {
                        ForEach(Hands.all, id: \.id) { Text($0.label).tag($0.id) }
                    }
                    VStack(alignment: .leading) {
                        Text("Size")
                        Slider(value: $inkSize, in: 22...64, step: 2)
                    }
                    Toggle("Typed text instead of handwriting", isOn: $typed)
                }

                Section {
                    Toggle("Send when I pause writing", isOn: $autoSend)
                    if autoSend {
                        VStack(alignment: .leading) {
                            Text("Pause before sending: \(autoSendDelay, specifier: "%.1f") s")
                            Slider(value: $autoSendDelay, in: 0.8...5, step: 0.1)
                        }
                    }
                    Toggle("Speak Claude's replies", isOn: $speak)
                    Toggle("Draw with finger", isOn: $fingerDraws)
                } header: {
                    Text("Writing and talking")
                } footer: {
                    Text("Double-tap the Apple Pencil, or press Send, to send right away. Hold the microphone button to talk.")
                }

                Section("About") {
                    Text("Handwriting by PenGPT, Sam Greydanus (Apache-2.0), running on this iPad. Teach mode follows the Socratic tutoring method from Jane Street's socratic-tutor skill.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}
