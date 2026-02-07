import Foundation
import UIKit
import SwiftUI

@MainActor
class DrawingStore: ObservableObject {
    @Published var drawings: [Drawing] = []
    @Published var isAnalyzing = false
    @Published var analysisError: String?

    private let persistence = PersistenceService.shared
    private let imageStorage = ImageStorageService.shared
    private let analysisService = DrawingAnalysisService.shared

    init() {
        drawings = persistence.loadDrawings()
    }

    // MARK: - Drawing Management

    func addDrawing(image: UIImage, title: String, childId: UUID) -> Drawing {
        let fileName = imageStorage.generateFileName()
        try? imageStorage.saveImage(image, fileName: fileName)

        let drawing = Drawing(
            childId: childId,
            title: title,
            imageFileName: fileName
        )
        drawings.insert(drawing, at: 0)
        save()
        return drawing
    }

    func deleteDrawing(_ drawing: Drawing) {
        imageStorage.deleteImage(fileName: drawing.imageFileName)
        drawings.removeAll { $0.id == drawing.id }
        save()
    }

    func getImage(for drawing: Drawing) -> UIImage? {
        imageStorage.loadImage(fileName: drawing.imageFileName)
    }

    func drawings(for childId: UUID) -> [Drawing] {
        drawings.filter { $0.childId == childId }
            .sorted { $0.dateCreated > $1.dateCreated }
    }

    // MARK: - Analysis

    func analyzeDrawing(_ drawing: Drawing, childAge: Int) async {
        guard let apiKey = persistence.loadAPIKey(), !apiKey.isEmpty else {
            analysisError = "Please set your API key in Settings first."
            return
        }

        guard let image = getImage(for: drawing) else {
            analysisError = "Could not load the drawing image."
            return
        }

        isAnalyzing = true
        analysisError = nil

        do {
            let analysis = try await analysisService.analyzeDrawing(
                image: image,
                childAge: childAge,
                apiKey: apiKey
            )

            if let index = drawings.firstIndex(where: { $0.id == drawing.id }) {
                drawings[index].analysis = analysis
                save()
            }
        } catch {
            analysisError = error.localizedDescription
        }

        isAnalyzing = false
    }

    // MARK: - Progress Tracking

    func progressData(for childId: UUID) -> [SkillProgressData] {
        let childDrawings = drawings(for: childId)
            .filter { $0.analysis != nil }
            .sorted { $0.dateCreated < $1.dateCreated }

        let skillNames = ["Creativity", "Color Use", "Shape Recognition",
                          "Storytelling", "Fine Motor Skills", "Spatial Awareness"]

        return skillNames.map { skillName in
            let dataPoints = childDrawings.compactMap { drawing -> SkillDataPoint? in
                guard let analysis = drawing.analysis,
                      let skill = analysis.skills.first(where: { $0.skillName == skillName }) else {
                    return nil
                }
                return SkillDataPoint(date: drawing.dateCreated, level: skill.level)
            }
            return SkillProgressData(skillName: skillName, dataPoints: dataPoints)
        }
    }

    func latestStage(for childId: UUID) -> DevelopmentStage? {
        drawings(for: childId)
            .compactMap { $0.analysis?.developmentStage }
            .first
    }

    // MARK: - Persistence

    private func save() {
        try? persistence.saveDrawings(drawings)
    }
}

struct SkillProgressData: Identifiable {
    var id: String { skillName }
    let skillName: String
    let dataPoints: [SkillDataPoint]

    var latestLevel: Int? { dataPoints.last?.level }
    var trend: Trend {
        guard dataPoints.count >= 2 else { return .stable }
        let last = dataPoints.suffix(2)
        let prev = last.first!.level
        let curr = last.last!.level
        if curr > prev { return .improving }
        if curr < prev { return .needsAttention }
        return .stable
    }
}

struct SkillDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let level: Int
}

enum Trend {
    case improving, stable, needsAttention

    var icon: String {
        switch self {
        case .improving: return "arrow.up.circle.fill"
        case .stable: return "equal.circle.fill"
        case .needsAttention: return "arrow.down.circle.fill"
        }
    }

    var color: String {
        switch self {
        case .improving: return "green"
        case .stable: return "blue"
        case .needsAttention: return "orange"
        }
    }

    var label: String {
        switch self {
        case .improving: return "Improving"
        case .stable: return "Steady"
        case .needsAttention: return "Keep Practicing"
        }
    }
}
