import SwiftUI

@main
struct PenPadApp: App {
    @StateObject private var store: BoardStore

    init() {
        Prefs.registerDefaults()
        if Prefs.isUITest {
            let root = FileManager.default.temporaryDirectory.appendingPathComponent("uitest-\(UUID().uuidString)")
            _store = StateObject(wrappedValue: BoardStore(root: root))
        } else {
            _store = StateObject(wrappedValue: BoardStore())
        }
        _ = PenEngine.shared
    }

    var body: some Scene {
        WindowGroup {
            BoardListView()
                .environmentObject(store)
                .tint(Theme.ink)
                .preferredColorScheme(.light)
        }
    }
}
