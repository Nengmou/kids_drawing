import Foundation
import UIKit

struct Drawing: Identifiable, Codable {
    let id: UUID
    let childId: UUID
    let title: String
    let imageFileName: String
    let dateCreated: Date
    var analysis: DrawingAnalysis?
    var tags: [String]

    init(
        id: UUID = UUID(),
        childId: UUID,
        title: String,
        imageFileName: String,
        dateCreated: Date = Date(),
        analysis: DrawingAnalysis? = nil,
        tags: [String] = []
    ) {
        self.id = id
        self.childId = childId
        self.title = title
        self.imageFileName = imageFileName
        self.dateCreated = dateCreated
        self.analysis = analysis
        self.tags = tags
    }
}

struct DrawingAnalysis: Codable {
    let summary: String
    let detailedDescription: String
    let skills: [SkillAssessment]
    let feedback: String
    let tips: [String]
    let emotionalThemes: [String]
    let developmentStage: DevelopmentStage
    let encouragement: String
}

struct SkillAssessment: Codable, Identifiable {
    var id: String { skillName }
    let skillName: String
    let level: Int // 1-5
    let comment: String
}

enum DevelopmentStage: String, Codable, CaseIterable {
    case scribbling = "Scribbling"
    case preschematic = "Pre-Schematic"
    case schematic = "Schematic"
    case dawningRealism = "Dawning Realism"
    case pseudoRealistic = "Pseudo-Realistic"
    case realism = "Realism"

    var ageRange: String {
        switch self {
        case .scribbling: return "Ages 2-4"
        case .preschematic: return "Ages 4-7"
        case .schematic: return "Ages 7-9"
        case .dawningRealism: return "Ages 9-11"
        case .pseudoRealistic: return "Ages 11-13"
        case .realism: return "Ages 13+"
        }
    }

    var description: String {
        switch self {
        case .scribbling:
            return "Exploring marks and movement. This is the foundation of all art!"
        case .preschematic:
            return "Starting to create symbols for people and objects. Imagination is blooming!"
        case .schematic:
            return "Developing consistent symbols and spatial awareness. Ideas are getting organized!"
        case .dawningRealism:
            return "Beginning to notice details and proportions. Critical thinking is growing!"
        case .pseudoRealistic:
            return "Working toward realistic representation. Technical skills are developing!"
        case .realism:
            return "Achieving realistic depiction with personal style. Artistic voice is emerging!"
        }
    }
}
