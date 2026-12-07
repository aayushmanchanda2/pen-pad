import SwiftUI

struct BoardListView: View {
    @EnvironmentObject private var store: BoardStore
    @State private var path: [UUID] = []
    @State private var showSettings = false
    @State private var renaming: BoardFile?
    @State private var deleting: BoardFile?
    @State private var newName = ""

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                if store.boards.isEmpty {
                    emptyState
                } else {
                    VStack(alignment: .leading, spacing: 32) {
                        if let last = store.boards.max(by: { $0.modified < $1.modified }) {
                            ContinueCard(board: last) { path.append(last.id) }
                        }
                        VStack(alignment: .leading, spacing: 14) {
                            Text("All boards")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(Theme.ink)
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), spacing: 24)], spacing: 28) {
                                ForEach(store.boards) { b in
                                    NavigationLink(value: b.id) { BoardTile(board: b) }
                                        .buttonStyle(PressScale())
                                        .contextMenu {
                                            Button { newName = b.name; renaming = b } label: { Label("Rename", systemImage: "pencil") }
                                            Button(role: .destructive) { deleting = b } label: { Label("Delete", systemImage: "trash") }
                                        }
                                }
                            }
                        }
                        Text("Boards are saved in Files › On My iPad › Pen Pad. Copy them somewhere safe before the app's 7-day reinstall.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 32)
                    .padding(.vertical, 20)
                }
            }
            .background(Theme.shelf.ignoresSafeArea())
            .navigationTitle("Pen Pad")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button { showSettings = true } label: { Image(systemName: "gearshape") }
                        .accessibilityIdentifier("settingsButton")
                        .accessibilityLabel("Settings")
                    Button { newBoard() } label: { Label("New board", systemImage: "plus") }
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
            .confirmationDialog("Delete \u{201C}\(deleting?.name ?? "")\u{201D}?",
                                isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                                titleVisibility: .visible) {
                Button("Delete board", role: .destructive) {
                    if let b = deleting { withAnimation(Theme.spring) { store.delete(b.id) } }
                    deleting = nil
                }
            } message: {
                Text("Its ink, cards and lesson progress are deleted from this iPad.")
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            HandwritingImage(text: "What do you want to figure out?", lineHeight: 46, lineWidth: 18)
            Text("Write with your Pencil or tap the mic. Claude answers on the board, in handwriting.")
                .font(.system(size: 17))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 440)
            Button { newBoard() } label: {
                Label("Start a board", systemImage: "pencil.tip")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 22)
                    .frame(height: 50)
                    .background(Theme.ink, in: Capsule())
            }
            .buttonStyle(PressScale())
            .accessibilityIdentifier("startBoard")
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 150)
    }

    private func newBoard() {
        let b = store.create(name: "Board \(store.boards.count + 1)")
        path.append(b.id)
    }
}

/// The most recent board, with Claude's next step, so picking up again is one tap.
private struct ContinueCard: View {
    @EnvironmentObject private var store: BoardStore
    let board: BoardFile
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            HStack(spacing: 24) {
                Thumbnail(board: board)
                    .frame(width: 260, height: 170)
                VStack(alignment: .leading, spacing: 10) {
                    Text("Pick up where you left off")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text(board.name)
                        .font(.system(size: 28, weight: .bold))
                        .tracking(-0.4)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    if let next = board.next, !next.isEmpty {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Image(systemName: "arrow.turn.down.right")
                                .font(.system(size: 14, weight: .semibold))
                            Text(next)
                                .font(.system(size: 17, weight: .medium))
                                .lineLimit(2)
                        }
                        .foregroundStyle(Theme.claude)
                    } else {
                        Text(board.modified, format: .relative(presentation: .named))
                            .font(.system(size: 15))
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                    Text("Continue")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .frame(height: 38)
                        .background(Theme.ink, in: Capsule())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(18)
            .frame(maxWidth: 880, minHeight: 206, maxHeight: 206)
            .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Theme.hairline, lineWidth: 0.5))
            .shadow(color: .black.opacity(0.06), radius: 16, y: 6)
        }
        .buttonStyle(PressScale())
        .accessibilityIdentifier("continueBoard")
    }
}

private struct Thumbnail: View {
    @EnvironmentObject private var store: BoardStore
    let board: BoardFile

    var body: some View {
        ZStack {
            Theme.paper
            if let img = store.thumbnail(board.id) {
                Image(uiImage: img).resizable().scaledToFit().padding(12)
            } else {
                Image(systemName: "scribble").font(.largeTitle).foregroundStyle(.tertiary)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.hairline, lineWidth: 0.5))
    }
}

private struct BoardTile: View {
    let board: BoardFile

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Thumbnail(board: board)
                .frame(height: 170)
                .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
                .padding(.bottom, 4)
            HStack(spacing: 6) {
                Image(systemName: board.mode.symbol)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(board.name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
            }
            if let next = board.next, !next.isEmpty {
                Text(next)
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.claude)
                    .lineLimit(1)
            } else {
                Text(board.modified, format: .relative(presentation: .named))
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
        }
    }
}
