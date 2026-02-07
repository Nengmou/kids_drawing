import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var profileStore: ProfileStore

    var body: some View {
        NavigationStack {
            Form {
                // Profiles Section
                Section("Profiles") {
                    ForEach(profileStore.profiles) { profile in
                        HStack {
                            Text(profile.avatarEmoji)
                                .font(.title2)
                            VStack(alignment: .leading) {
                                Text(profile.name)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                Text("Age \(profile.age)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            profileStore.deleteProfile(profileStore.profiles[index])
                        }
                    }
                }

                // About Section
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Little Artist")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Text("Helping parents understand and encourage their children's artistic development through AI-powered analysis.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Image(systemName: "checkmark.shield.fill")
                            .foregroundStyle(.green)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Privacy")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text("Your drawings are sent securely to our server for analysis and are never stored on our servers. All your data is saved locally on your device.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
