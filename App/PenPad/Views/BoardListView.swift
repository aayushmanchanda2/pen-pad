import SwiftUI

struct BoardListView: View {
    @EnvironmentObject private var store: BoardStore
    @State private var path: [UUID] = []
    @State private var showSettings = false
    @State private var renaming: BoardFile?
    @State private var newName = ""

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                if store.boards.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "pencil.and.scribble").font(.system(size: 48)).foregroundStyle(.secondary)
                        Text("No boards yet").font(.title2.weight(.semibold))
                        Text("Make a board, write with your Pencil, and Claude writes back.")
                            .foregroundStyle(.secondary)
                        Button("New Board") { newBoard() }.buttonStyle(.borderedProminent).padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 140)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), spacing: 24)], spacing: 28) {
                        ForEach(store.boards) { b in
                            NavigationLink(value: b.id) { BoardTile(board: b) }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button { newName = b.name; renaming = b } label: { Label("Rename", systemImage: "pencil") }
                                    Button(role: .destructive) { store.delete(b.id) } label: { Label("Delete", systemImage: "trash") }
                                }
                        }
                    }
                    .padding(28)
                    Text("Boards are saved in Files › On My iPad › Pen Pad. Copy them somewhere safe before the app's 7-day reinstall.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 24)
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Pen Pad")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button { showSettings = true } label: { Image(systemName: "gearshape") }
                        .accessibilityIdentifier("settingsButton")
                        .accessibilityLabel("Settings")
                    Button { newBoard() } label: { Label("New Board", systemImage: "plus") }
                        .accessibilityIdentifier("newBoard")
                }
            }
            .navigationDestination(for: UUID.self) { id in
                if let b = store.board(id) {
                    BoardScreen(board: b, store: store)
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .alert("Rename board", isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
                TextField("Name", text: $newName)
                Button("Rename") { if let b = renaming { store.rename(b.id, to: newName) }; renaming = nil }
                Button("Cancel", role: .cancel) { renaming = nil }
            }
        }
    }

    private func newBoard() {
        let b = store.create(name: "Board \(store.boards.count + 1)")
        path.append(b.id)
    }
}

private struct BoardTile: View {
    @EnvironmentObject private var store: BoardStore
    let board: BoardFile

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                Color(Ink.paper)
                if let img = store.thumbnail(board.id) {
                    Image(uiImage: img).resizable().scaledToFit().padding(12)
                } else {
                    Image(systemName: "scribble").font(.largeTitle).foregroundStyle(.tertiary)
                }
            }
            .frame(height: 170)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.black.opacity(0.08)))
            .shadow(color: .black.opacity(0.06), radius: 8, y: 3)
            Text(board.name).font(.headline).lineLimit(1)
            Text(board.modified, format: .relative(presentation: .named))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}
