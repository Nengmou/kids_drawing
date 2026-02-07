import Foundation

/// Handles saving and loading app data (drawings, profiles) using JSON files in the documents directory.
class PersistenceService {
    static let shared = PersistenceService()

    private var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    // MARK: - Drawings

    private var drawingsFileURL: URL {
        documentsDirectory.appendingPathComponent("drawings.json")
    }

    func saveDrawings(_ drawings: [Drawing]) throws {
        let data = try JSONEncoder().encode(drawings)
        try data.write(to: drawingsFileURL)
    }

    func loadDrawings() -> [Drawing] {
        guard let data = try? Data(contentsOf: drawingsFileURL),
              let drawings = try? JSONDecoder().decode([Drawing].self, from: data) else {
            return []
        }
        return drawings
    }

    // MARK: - Profiles

    private var profilesFileURL: URL {
        documentsDirectory.appendingPathComponent("profiles.json")
    }

    func saveProfiles(_ profiles: [ChildProfile]) throws {
        let data = try JSONEncoder().encode(profiles)
        try data.write(to: profilesFileURL)
    }

    func loadProfiles() -> [ChildProfile] {
        guard let data = try? Data(contentsOf: profilesFileURL),
              let profiles = try? JSONDecoder().decode([ChildProfile].self, from: data) else {
            return []
        }
        return profiles
    }

    // MARK: - API Key

    private let apiKeyKey = "claude_api_key"

    func saveAPIKey(_ key: String) {
        UserDefaults.standard.set(key, forKey: apiKeyKey)
    }

    func loadAPIKey() -> String? {
        UserDefaults.standard.string(forKey: apiKeyKey)
    }

    func deleteAPIKey() {
        UserDefaults.standard.removeObject(forKey: apiKeyKey)
    }
}
