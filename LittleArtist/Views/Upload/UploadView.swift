import SwiftUI

struct UploadView: View {
    @EnvironmentObject var drawingStore: DrawingStore
    @EnvironmentObject var profileStore: ProfileStore
    @Environment(\.dismiss) var dismiss

    @State private var selectedImage: UIImage?
    @State private var drawingTitle = ""
    @State private var showCamera = false
    @State private var showPhotoLibrary = false
    @State private var showAnalysis = false
    @State private var savedDrawing: Drawing?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Image Preview
                    imagePreview

                    // Source Buttons
                    if selectedImage == nil {
                        sourceButtons
                    }

                    // Title Input
                    if selectedImage != nil {
                        titleInput
                        saveButton
                    }
                }
                .padding()
            }
            .navigationTitle("Add Artwork")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $showCamera) {
                ImagePicker(image: $selectedImage, sourceType: .camera)
                    .ignoresSafeArea()
            }
            .sheet(isPresented: $showPhotoLibrary) {
                PhotosPicker(image: $selectedImage)
                    .ignoresSafeArea()
            }
            .fullScreenCover(isPresented: $showAnalysis) {
                if let drawing = savedDrawing {
                    NavigationStack {
                        AnalysisView(drawing: drawing)
                            .toolbar {
                                ToolbarItem(placement: .topBarTrailing) {
                                    Button("Done") {
                                        showAnalysis = false
                                        dismiss()
                                    }
                                }
                            }
                    }
                }
            }
        }
    }

    private var imagePreview: some View {
        Group {
            if let image = selectedImage {
                VStack(spacing: 12) {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxHeight: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)

                    Button {
                        selectedImage = nil
                        drawingTitle = ""
                    } label: {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Choose Different Photo")
                        }
                        .font(.subheadline)
                        .foregroundStyle(.purple)
                    }
                }
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "photo.artframe")
                        .font(.system(size: 60))
                        .foregroundStyle(.purple.opacity(0.4))

                    Text("Add your child's artwork")
                        .font(.headline)
                        .foregroundStyle(.secondary)

                    Text("Take a photo or choose from your library")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 250)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
    }

    private var sourceButtons: some View {
        VStack(spacing: 12) {
            Button {
                showCamera = true
            } label: {
                HStack {
                    Image(systemName: "camera.fill")
                    Text("Take Photo")
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.purple)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }

            Button {
                showPhotoLibrary = true
            } label: {
                HStack {
                    Image(systemName: "photo.on.rectangle")
                    Text("Choose from Library")
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.systemGray5))
                .foregroundStyle(.primary)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    private var titleInput: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Give it a title")
                .font(.subheadline)
                .fontWeight(.medium)

            TextField("e.g., My Rainbow House", text: $drawingTitle)
                .textFieldStyle(.roundedBorder)
                .font(.body)
        }
    }

    private var saveButton: some View {
        Button {
            guard let image = selectedImage,
                  let profile = profileStore.selectedProfile else { return }

            let title = drawingTitle.trimmingCharacters(in: .whitespaces).isEmpty
                ? "Drawing \(Date().formatted(date: .abbreviated, time: .omitted))"
                : drawingTitle.trimmingCharacters(in: .whitespaces)

            let drawing = drawingStore.addDrawing(
                image: image,
                title: title,
                childId: profile.id
            )
            savedDrawing = drawing
            showAnalysis = true
        } label: {
            HStack {
                Image(systemName: "wand.and.stars")
                Text("Save & Analyze")
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                LinearGradient(
                    colors: [.purple, .pink],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .purple.opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }
}
