import SwiftUI

struct SkillBar: View {
    let skill: SkillAssessment
    let animated: Bool

    @State private var animatedLevel: CGFloat = 0

    init(skill: SkillAssessment, animated: Bool = true) {
        self.skill = skill
        self.animated = animated
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(skill.skillName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text("\(skill.level)/5")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(.systemGray5))
                        .frame(height: 12)

                    RoundedRectangle(cornerRadius: 6)
                        .fill(colorForLevel(skill.level))
                        .frame(
                            width: geometry.size.width * (animated ? animatedLevel : CGFloat(skill.level)) / 5.0,
                            height: 12
                        )
                }
            }
            .frame(height: 12)

            Text(skill.comment)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .onAppear {
            if animated {
                withAnimation(.easeOut(duration: 0.8)) {
                    animatedLevel = CGFloat(skill.level)
                }
            }
        }
    }

    private func colorForLevel(_ level: Int) -> Color {
        switch level {
        case 1: return .orange
        case 2: return .yellow
        case 3: return .green
        case 4: return .blue
        case 5: return .purple
        default: return .gray
        }
    }
}
