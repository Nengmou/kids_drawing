import SwiftUI

struct ProfilePickerView: View {
    @EnvironmentObject var profileStore: ProfileStore
    @Environment(\.dismiss) var dismiss
    @State private var showAddProfile = false

    var body: some View {
        NavigationStack {
            List {
                Section("Select a Profile") {
                    ForEach(profileStore.profiles) { profile in
                        Button {
                            profileStore.selectProfile(profile)
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                Text(profile.avatarEmoji)
                                    .font(.title)
                                    .frame(width: 44, height: 44)
                                    .background(Color.purple.opacity(0.1))
                                    .clipShape(Circle())

                                VStack(alignment: .leading) {
                                    Text(profile.name)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    Text("Age \(profile.age)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                if profileStore.selectedProfile?.id == profile.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.purple)
                                }
                            }
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            profileStore.deleteProfile(profileStore.profiles[index])
                        }
                    }
                }

                Section {
                    Button {
                        showAddProfile = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(.purple)
                            Text("Add New Profile")
                                .foregroundStyle(.purple)
                        }
                    }
                }
            }
            .navigationTitle("Profiles")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showAddProfile) {
                AddProfileView()
            }
        }
    }
}

struct AddProfileView: View {
    @EnvironmentObject var profileStore: ProfileStore
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var age = 5
    @State private var emoji = "🎨"

    var body: some View {
        NavigationStack {
            Form {
                Section("Child's Name") {
                    TextField("Enter name", text: $name)
                }

                Section("Age") {
                    Stepper("Age: \(age)", value: $age, in: 1...18)
                }

                Section("Avatar") {
                    EmojiPicker(selectedEmoji: $emoji)
                }
            }
            .navigationTitle("New Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        profileStore.addProfile(name: name, age: age, emoji: emoji)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
