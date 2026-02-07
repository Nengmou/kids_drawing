import SwiftUI

struct AnalysisView: View {
    let drawing: Drawing
    @EnvironmentObject var drawingStore: DrawingStore
    @EnvironmentObject var profileStore: ProfileStore

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Drawing Image
                if let image = drawingStore.getImage(for: drawing) {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxHeight: 280)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                }

                // Title and Date
                VStack(spacing: 4) {
                    Text(drawing.title)
                        .font(.title2)
                        .fontWeight(.bold)

                    Text(drawing.dateCreated.formatted(date: .long, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let analysis = drawing.analysis {
                    analysisContent(analysis)
                } else if drawingStore.isAnalyzing {
                    analyzingState
                } else if let error = drawingStore.analysisError {
                    errorState(error)
                } else {
                    analyzeButton
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Artwork Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Analysis Content

    private func analysisContent(_ analysis: DrawingAnalysis) -> some View {
        VStack(spacing: 20) {
            // Encouragement for the child
            encouragementCard(analysis.encouragement)

            // Summary
            sectionCard(title: "What We See", icon: "eye.fill", color: .purple) {
                Text(analysis.summary)
                    .font(.body)
            }

            // Detailed Description
            sectionCard(title: "Detailed Look", icon: "magnifyingglass", color: .blue) {
                Text(analysis.detailedDescription)
                    .font(.body)
            }

            // Development Stage
            sectionCard(title: "Development Stage", icon: "star.fill", color: .orange) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(analysis.developmentStage.rawValue)
                        .font(.headline)
                        .foregroundStyle(.orange)
                    Text(analysis.developmentStage.ageRange)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(analysis.developmentStage.description)
                        .font(.body)
                }
            }

            // Skills
            sectionCard(title: "Skills Assessment", icon: "chart.bar.fill", color: .green) {
                VStack(spacing: 16) {
                    ForEach(analysis.skills) { skill in
                        SkillBar(skill: skill)
                    }
                }
            }

            // Emotional Themes
            if !analysis.emotionalThemes.isEmpty {
                sectionCard(title: "Emotional Themes", icon: "heart.fill", color: .pink) {
                    FlowLayout(spacing: 8) {
                        ForEach(analysis.emotionalThemes, id: \.self) { theme in
                            Text(theme)
                                .font(.subheadline)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 6)
                                .background(Color.pink.opacity(0.15))
                                .foregroundStyle(.pink)
                                .clipShape(Capsule())
                        }
                    }
                }
            }

            // Positive Feedback
            sectionCard(title: "Positive Feedback", icon: "hands.clap.fill", color: .purple) {
                Text(analysis.feedback)
                    .font(.body)
            }

            // Tips
            sectionCard(title: "Tips for Growth", icon: "lightbulb.fill", color: .yellow) {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(analysis.tips.enumerated()), id: \.offset) { index, tip in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(index + 1)")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                                .frame(width: 24, height: 24)
                                .background(Color.orange)
                                .clipShape(Circle())

                            Text(tip)
                                .font(.body)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Encouragement

    private func encouragementCard(_ message: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.title)
                .foregroundStyle(.yellow)

            Text(message)
                .font(.body)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .italic()
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(
            LinearGradient(
                colors: [.purple.opacity(0.15), .pink.opacity(0.15)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    // MARK: - Section Card

    private func sectionCard<Content: View>(
        title: String,
        icon: String,
        color: Color,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text(title)
                    .font(.headline)
            }

            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
    }

    // MARK: - States

    private var analyzingState: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)

            Text("Analyzing artwork...")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text("Our art expert is studying this masterpiece")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func errorState(_ error: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.title)
                .foregroundStyle(.orange)

            Text(error)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            analyzeButton
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var analyzeButton: some View {
        Button {
            Task {
                let age = profileStore.selectedProfile?.age ?? 5
                await drawingStore.analyzeDrawing(drawing, childAge: age)
            }
        } label: {
            HStack {
                Image(systemName: "wand.and.stars")
                Text("Analyze This Drawing")
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                LinearGradient(
                    colors: [.purple, .pink],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}

// MARK: - Flow Layout for Tags

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(in: proposal.width ?? 0, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(in: bounds.width, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                proposal: .unspecified
            )
        }
    }

    private func layout(in width: CGFloat, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > width, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxWidth = max(maxWidth, x)
        }

        return (CGSize(width: maxWidth, height: y + rowHeight), positions)
    }
}
