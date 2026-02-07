import SwiftUI

struct GalleryView: View {
    @EnvironmentObject var drawingStore: DrawingStore
    @EnvironmentObject var profileStore: ProfileStore
    @State private var searchText = ""
    @State private var sortNewestFirst = true

    private var filteredDrawings: [Drawing] {
        guard let profile = profileStore.selectedProfile else { return [] }
        var drawings = drawingStore.drawings(for: profile.id)

        if !searchText.isEmpty {
            drawings = drawings.filter { drawing in
                drawing.title.localizedCaseInsensitiveContains(searchText) ||
                drawing.tags.contains { $0.localizedCaseInsensitiveContains(searchText) } ||
                (drawing.analysis?.summary.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }

        return drawings.sorted {
            sortNewestFirst ? $0.dateCreated > $1.dateCreated : $0.dateCreated < $1.dateCreated
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if filteredDrawings.isEmpty {
                    emptyGallery
                } else {
                    galleryGrid
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Gallery")
            .searchable(text: $searchText, prompt: "Search artwork")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            sortNewestFirst = true
                        } label: {
                            Label("Newest First", systemImage: sortNewestFirst ? "checkmark" : "")
                        }
                        Button {
                            sortNewestFirst = false
                        } label: {
                            Label("Oldest First", systemImage: sortNewestFirst ? "" : "checkmark")
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down.circle")
                    }
                }
            }
        }
    }

    private var galleryGrid: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ],
                spacing: 12
            ) {
                ForEach(filteredDrawings) { drawing in
                    NavigationLink {
                        AnalysisView(drawing: drawing)
                    } label: {
                        DrawingCard(
                            drawing: drawing,
                            image: drawingStore.getImage(for: drawing)
                        )
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            drawingStore.deleteDrawing(drawing)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
            .padding()
        }
    }

    private var emptyGallery: some View {
        ContentUnavailableView {
            Label("No Artwork Yet", systemImage: "paintbrush.pointed")
        } description: {
            Text("Start by adding your child's first artwork from the Home screen.")
        }
    }
}
