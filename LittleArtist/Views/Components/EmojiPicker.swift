import SwiftUI

struct EmojiPicker: View {
    @Binding var selectedEmoji: String

    let emojis = [
        "🎨", "🖌️", "✏️", "🖍️", "🌈", "⭐", "🦋", "🌸",
        "🚀", "🦄", "🐱", "🐶", "🌻", "🎭", "🎪", "🎵",
        "🐙", "🦕", "🌍", "🎸", "🏰", "🎠", "🦊", "🐼"
    ]

    let columns = Array(repeating: GridItem(.flexible()), count: 6)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(emojis, id: \.self) { emoji in
                Text(emoji)
                    .font(.title)
                    .padding(8)
                    .background(
                        Circle()
                            .fill(selectedEmoji == emoji ? Color.purple.opacity(0.2) : Color.clear)
                    )
                    .overlay(
                        Circle()
                            .stroke(selectedEmoji == emoji ? Color.purple : Color.clear, lineWidth: 2)
                    )
                    .onTapGesture {
                        selectedEmoji = emoji
                    }
            }
        }
    }
}
