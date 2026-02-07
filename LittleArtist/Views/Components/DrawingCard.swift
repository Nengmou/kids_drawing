import SwiftUI

struct DrawingCard: View {
    let drawing: Drawing
    let image: UIImage?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 160)
                    .clipped()
            } else {
                Rectangle()
                    .fill(Color(.systemGray5))
                    .frame(height: 160)
                    .overlay {
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                    }
            }

            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(drawing.title)
                    .font(.headline)
                    .lineLimit(1)

                Text(drawing.dateCreated.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let analysis = drawing.analysis {
                    HStack(spacing: 4) {
                        Image(systemName: "sparkles")
                            .font(.caption2)
                        Text(analysis.developmentStage.rawValue)
                            .font(.caption)
                    }
                    .foregroundStyle(.purple)
                } else {
                    HStack(spacing: 4) {
                        Image(systemName: "wand.and.stars")
                            .font(.caption2)
                        Text("Tap to analyze")
                            .font(.caption)
                    }
                    .foregroundStyle(.orange)
                }
            }
            .padding(12)
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}
