import SwiftUI

struct ProgressView: View {
    @EnvironmentObject var drawingStore: DrawingStore
    @EnvironmentObject var profileStore: ProfileStore

    var body: some View {
        NavigationStack {
            ScrollView {
                if let profile = profileStore.selectedProfile {
                    let progressData = drawingStore.progressData(for: profile.id)
                    let drawings = drawingStore.drawings(for: profile.id)
                        .filter { $0.analysis != nil }

                    if drawings.isEmpty {
                        emptyProgress
                    } else {
                        VStack(spacing: 20) {
                            // Overview
                            overviewCard(drawings: drawings)

                            // Development Stage
                            if let stage = drawingStore.latestStage(for: profile.id) {
                                developmentStageCard(stage)
                            }

                            // Skills Overview
                            skillsOverview(progressData)

                            // Timeline Comparison
                            if drawings.count >= 2 {
                                comparisonSection(drawings)
                            }
                        }
                        .padding()
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Progress")
        }
    }

    // MARK: - Overview Card

    private func overviewCard(drawings: [Drawing]) -> some View {
        let totalDrawings = drawings.count
        let avgSkillLevel: Double = {
            let allSkills = drawings.compactMap { $0.analysis?.skills }.flatMap { $0 }
            guard !allSkills.isEmpty else { return 0 }
            return Double(allSkills.map { $0.level }.reduce(0, +)) / Double(allSkills.count)
        }()

        return VStack(spacing: 12) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundStyle(.purple)
                Text("Overview")
                    .font(.headline)
                Spacer()
            }

            HStack(spacing: 16) {
                VStack(spacing: 4) {
                    Text("\(totalDrawings)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundStyle(.purple)
                    Text("Analyzed")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)

                Divider()
                    .frame(height: 40)

                VStack(spacing: 4) {
                    Text(String(format: "%.1f", avgSkillLevel))
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundStyle(.green)
                    Text("Avg Skill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)

                Divider()
                    .frame(height: 40)

                VStack(spacing: 4) {
                    let firstDate = drawings.last?.dateCreated ?? Date()
                    let days = Calendar.current.dateComponents([.day], from: firstDate, to: Date()).day ?? 0
                    Text("\(days)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundStyle(.orange)
                    Text("Days")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
    }

    // MARK: - Development Stage Card

    private func developmentStageCard(_ stage: DevelopmentStage) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "star.fill")
                    .foregroundStyle(.orange)
                Text("Current Development Stage")
                    .font(.headline)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(stage.rawValue)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(.orange)

                Text(stage.ageRange)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(stage.description)
                    .font(.body)
            }

            // Stage Progress Bar
            HStack(spacing: 4) {
                ForEach(DevelopmentStage.allCases, id: \.self) { s in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(stageColor(s, current: stage))
                        .frame(height: 8)
                }
            }
            .padding(.top, 4)

            HStack {
                Text("Scribbling")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("Realism")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
    }

    private func stageColor(_ stage: DevelopmentStage, current: DevelopmentStage) -> Color {
        let allStages = DevelopmentStage.allCases
        guard let stageIndex = allStages.firstIndex(of: stage),
              let currentIndex = allStages.firstIndex(of: current) else {
            return Color(.systemGray5)
        }
        return stageIndex <= currentIndex ? .orange : Color(.systemGray5)
    }

    // MARK: - Skills Overview

    private func skillsOverview(_ progressData: [SkillProgressData]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundStyle(.green)
                Text("Skills Overview")
                    .font(.headline)
            }

            VStack(spacing: 16) {
                ForEach(progressData) { data in
                    HStack(spacing: 12) {
                        Text(data.skillName)
                            .font(.subheadline)
                            .frame(width: 100, alignment: .leading)

                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color(.systemGray5))
                                    .frame(height: 16)

                                RoundedRectangle(cornerRadius: 6)
                                    .fill(
                                        LinearGradient(
                                            colors: [.purple, .pink],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(
                                        width: geometry.size.width * CGFloat(data.latestLevel ?? 0) / 5.0,
                                        height: 16
                                    )
                            }
                        }
                        .frame(height: 16)

                        Image(systemName: data.trend.icon)
                            .font(.caption)
                            .foregroundStyle(trendColor(data.trend))
                    }
                }
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
    }

    private func trendColor(_ trend: Trend) -> Color {
        switch trend {
        case .improving: return .green
        case .stable: return .blue
        case .needsAttention: return .orange
        }
    }

    // MARK: - Comparison Section

    private func comparisonSection(_ drawings: [Drawing]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "arrow.left.arrow.right")
                    .foregroundStyle(.blue)
                Text("Compare Progress")
                    .font(.headline)
            }

            Text("See how your child's artwork has evolved over time")
                .font(.caption)
                .foregroundStyle(.secondary)

            // Show first vs latest
            let oldest = drawings.last!
            let newest = drawings.first!

            HStack(spacing: 12) {
                comparisonDrawing(oldest, label: "First")
                comparisonDrawing(newest, label: "Latest")
            }

            // Skill comparison
            if let oldAnalysis = oldest.analysis, let newAnalysis = newest.analysis {
                VStack(spacing: 8) {
                    ForEach(newAnalysis.skills) { newSkill in
                        if let oldSkill = oldAnalysis.skills.first(where: { $0.skillName == newSkill.skillName }) {
                            HStack {
                                Text(newSkill.skillName)
                                    .font(.caption)
                                    .frame(width: 80, alignment: .leading)

                                Text("\(oldSkill.level)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)

                                Image(systemName: "arrow.right")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)

                                Text("\(newSkill.level)")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundStyle(newSkill.level >= oldSkill.level ? .green : .orange)

                                if newSkill.level > oldSkill.level {
                                    Image(systemName: "arrow.up")
                                        .font(.caption2)
                                        .foregroundStyle(.green)
                                }
                            }
                        }
                    }
                }
                .padding(12)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
    }

    private func comparisonDrawing(_ drawing: Drawing, label: String) -> some View {
        VStack(spacing: 8) {
            if let image = drawingStore.getImage(for: drawing) {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 120)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            VStack(spacing: 2) {
                Text(label)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(.purple)
                Text(drawing.dateCreated.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Empty State

    private var emptyProgress: some View {
        ContentUnavailableView {
            Label("No Progress Data Yet", systemImage: "chart.line.uptrend.xyaxis")
        } description: {
            Text("Analyze some drawings to start tracking your child's artistic progress.")
        }
        .padding(.top, 60)
    }
}
