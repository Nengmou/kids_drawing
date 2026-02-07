import Foundation

struct ChildProfile: Identifiable, Codable {
    let id: UUID
    var name: String
    var age: Int
    var avatarEmoji: String
    let dateCreated: Date

    init(
        id: UUID = UUID(),
        name: String,
        age: Int,
        avatarEmoji: String = "🎨",
        dateCreated: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.age = age
        self.avatarEmoji = avatarEmoji
        self.dateCreated = dateCreated
    }
}

struct ProgressSnapshot: Identifiable, Codable {
    let id: UUID
    let childId: UUID
    let date: Date
    let skillScores: [String: Int]
    let drawingCount: Int
    let latestStage: DevelopmentStage

    init(
        id: UUID = UUID(),
        childId: UUID,
        date: Date = Date(),
        skillScores: [String: Int],
        drawingCount: Int,
        latestStage: DevelopmentStage
    ) {
        self.id = id
        self.childId = childId
        self.date = date
        self.skillScores = skillScores
        self.drawingCount = drawingCount
        self.latestStage = latestStage
    }
}
