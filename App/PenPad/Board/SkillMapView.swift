import SwiftUI

/// Claude's skill map in Teach mode: what you are working on now, then each sub-skill's level out of 5.
struct SkillMapView: View {
    let title: String
    let skills: [Skill]
    /// Skills whose level just went up. Their new segment pops in.
    var raised: Set<String> = []

    static let maxRows = 6
    static let width: CGFloat = 360

    /// Card text holds one skill per line as "name|level|focus".
    static func parse(_ text: String) -> [Skill] {
        text.split(separator: "\n").compactMap { line in
            let p = line.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard p.count >= 2 else { return nil }
            return Skill(name: p[0], level: max(0, min(5, Int(p[1]) ?? 0)), focus: p.count > 2 && p[2] == "1")
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "graduationcap.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.claude)
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
            }
            if let now = skills.first(where: \.focus) {
                HStack(spacing: 6) {
                    Text("NOW")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(0.6)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Theme.claude, in: Capsule())
                    Text(now.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                }
            }
            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 9) {
                ForEach(Array(skills.prefix(Self.maxRows).enumerated()), id: \.offset) { _, skill in
                    GridRow {
                        Text(skill.name)
                            .font(.system(size: 15, weight: skill.focus ? .semibold : .regular))
                            .foregroundStyle(Theme.ink.opacity(skill.focus ? 1 : 0.8))
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        LevelBar(level: skill.level, popLast: raised.contains(skill.name))
                        Text("\(skill.level)/5")
                            .font(.system(size: 13, weight: .medium).monospacedDigit())
                            .foregroundStyle(.secondary)
                            .frame(width: 28, alignment: .trailing)
                    }
                }
            }
            if skills.count > Self.maxRows {
                Text("+\(skills.count - Self.maxRows) more")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(width: Self.width, alignment: .leading)
    }

    /// The card height that fits this map.
    @MainActor
    static func height(title: String, skills: [Skill]) -> CGFloat {
        let host = UIHostingController(rootView: SkillMapView(title: title, skills: skills))
        let size = host.sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude))
        return ceil(size.height)
    }
}

private struct LevelBar: View {
    let level: Int
    var popLast = false
    @State private var popped = false

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<5, id: \.self) { i in
                let filled = i < level
                let isNew = popLast && i == level - 1
                RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                    .fill(filled ? Theme.claude : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                            .stroke(Color.black.opacity(filled ? 0 : 0.22), lineWidth: 1)
                    )
                    .frame(width: 16, height: 8)
                    .scaleEffect(isNew && !popped ? 0.2 : 1)
                    .opacity(isNew && !popped ? 0 : 1)
            }
        }
        .fixedSize()
        .onAppear {
            guard popLast else { return }
            withAnimation(.spring(response: 0.45, dampingFraction: 0.55).delay(0.35)) { popped = true }
        }
    }
}
