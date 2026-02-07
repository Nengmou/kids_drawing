import SwiftUI

struct HomeView: View {
    @EnvironmentObject var profileStore: ProfileStore
    @EnvironmentObject var drawingStore: DrawingStore
    @State private var showUpload = false
    @State private var showProfilePicker = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Header
                    if let profile = profileStore.selectedProfile {
                        profileHeader(profile)
                    }

                    // Quick Actions
                    uploadButton

                    // Recent Drawings
                    recentDrawings

                    // Quick Stats
                    if let profile = profileStore.selectedProfile {
                        quickStats(for: profile)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Little Artist")
            .sheet(isPresented: $showUpload) {
                UploadView()
            }
            .sheet(isPresented: $showProfilePicker) {
                ProfilePickerView()
            }
        }
    }

    private func profileHeader(_ profile: ChildProfile) -> some View {
        Button {
            showProfilePicker = true
        } label: {
            HStack(spacing: 14) {
                Text(profile.avatarEmoji)
                    .font(.system(size: 44))
                    .frame(width: 60, height: 60)
                    .background(Color.purple.opacity(0.15))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text("Welcome back!")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(profile.name)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                    Text("Age \(profile.age)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.down.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.purple)
            }
            .padding()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
        }
    }

    private var uploadButton: some View {
        Button {
            showUpload = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                Text("Add New Artwork")
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(
                LinearGradient(
                    colors: [.purple, .pink],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .purple.opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }

    private var recentDrawings: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Artwork")
                    .font(.headline)
                Spacer()
                NavigationLink("See All") {
                    GalleryView()
                }
                .font(.subheadline)
                .foregroundStyle(.purple)
            }

            if let profile = profileStore.selectedProfile {
                let recent = drawingStore.drawings(for: profile.id).prefix(4)
                if recent.isEmpty {
                    emptyState
                } else {
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12)
                        ],
                        spacing: 12
                    ) {
                        ForEach(Array(recent)) { drawing in
                            NavigationLink {
                                AnalysisView(drawing: drawing)
                            } label: {
                                DrawingCard(
                                    drawing: drawing,
                                    image: drawingStore.getImage(for: drawing)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "paintbrush.pointed")
                .font(.system(size: 40))
                .foregroundStyle(.purple.opacity(0.5))

            Text("No artwork yet")
                .font(.subheadline)
                .fontWeight(.medium)

            Text("Take a photo of your child's drawing to get started!")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func quickStats(for profile: ChildProfile) -> some View {
        let drawings = drawingStore.drawings(for: profile.id)
        let analyzedCount = drawings.filter { $0.analysis != nil }.count

        return VStack(alignment: .leading, spacing: 12) {
            Text("Quick Stats")
                .font(.headline)

            HStack(spacing: 12) {
                StatCard(
                    icon: "photo.stack",
                    value: "\(drawings.count)",
                    label: "Artworks",
                    color: .purple
                )
                StatCard(
                    icon: "sparkles",
                    value: "\(analyzedCount)",
                    label: "Analyzed",
                    color: .orange
                )
                StatCard(
                    icon: "star.fill",
                    value: drawingStore.latestStage(for: profile.id)?.rawValue ?? "N/A",
                    label: "Stage",
                    color: .green
                )
            }
        }
    }
}

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)

            Text(value)
                .font(.subheadline)
                .fontWeight(.bold)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
    }
}
