import Foundation
import SwiftUI

@MainActor
class ProfileStore: ObservableObject {
    @Published var profiles: [ChildProfile] = []
    @Published var selectedProfile: ChildProfile?

    private let persistence = PersistenceService.shared

    init() {
        profiles = persistence.loadProfiles()
        selectedProfile = profiles.first
    }

    func addProfile(name: String, age: Int, emoji: String) {
        let profile = ChildProfile(name: name, age: age, avatarEmoji: emoji)
        profiles.append(profile)
        if selectedProfile == nil {
            selectedProfile = profile
        }
        save()
    }

    func updateProfile(_ profile: ChildProfile) {
        if let index = profiles.firstIndex(where: { $0.id == profile.id }) {
            profiles[index] = profile
            if selectedProfile?.id == profile.id {
                selectedProfile = profile
            }
            save()
        }
    }

    func deleteProfile(_ profile: ChildProfile) {
        profiles.removeAll { $0.id == profile.id }
        if selectedProfile?.id == profile.id {
            selectedProfile = profiles.first
        }
        save()
    }

    func selectProfile(_ profile: ChildProfile) {
        selectedProfile = profile
    }

    private func save() {
        try? persistence.saveProfiles(profiles)
    }
}
