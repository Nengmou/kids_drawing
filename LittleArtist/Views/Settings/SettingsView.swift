import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var profileStore: ProfileStore
    @State private var apiKey: String = ""
    @State private var showAPIKey = false
    @State private var showSavedAlert = false

    private let persistence = PersistenceService.shared

    var body: some View {
        NavigationStack {
            Form {
                // API Key Section
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("This app uses Claude AI to analyze drawings. You need an Anthropic API key to use this feature.")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        HStack {
                            if showAPIKey {
                                TextField("sk-ant-...", text: $apiKey)
                                    .textFieldStyle(.roundedBorder)
                                    .font(.system(.body, design: .monospaced))
                                    .autocapitalization(.none)
                                    .disableAutocorrection(true)
                            } else {
                                SecureField("sk-ant-...", text: $apiKey)
                                    .textFieldStyle(.roundedBorder)
                                    .font(.system(.body, design: .monospaced))
                                    .autocapitalization(.none)
                                    .disableAutocorrection(true)
                            }

                            Button {
                                showAPIKey.toggle()
                            } label: {
                                Image(systemName: showAPIKey ? "eye.slash" : "eye")
                                    .foregroundStyle(.secondary)
                            }
                        }

                        HStack {
                            Button("Save Key") {
                                persistence.saveAPIKey(apiKey)
                                showSavedAlert = true
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.purple)
                            .disabled(apiKey.trimmingCharacters(in: .whitespaces).isEmpty)

                            if persistence.loadAPIKey() != nil {
                                Button("Remove Key") {
                                    persistence.deleteAPIKey()
                                    apiKey = ""
                                }
                                .buttonStyle(.bordered)
                                .tint(.red)
                            }
                        }
                    }
                } header: {
                    Text("API Key")
                } footer: {
                    Text("Get your API key at console.anthropic.com. Your key is stored locally on your device.")
                }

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
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                apiKey = persistence.loadAPIKey() ?? ""
            }
            .alert("API Key Saved", isPresented: $showSavedAlert) {
                Button("OK") {}
            } message: {
                Text("Your API key has been saved. You can now analyze drawings.")
            }
        }
    }
}
