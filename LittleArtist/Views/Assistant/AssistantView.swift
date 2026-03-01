import SwiftUI

// MARK: - View Model

@MainActor
class AssistantViewModel: ObservableObject {
    @Published var messages: [AssistantMessage] = []
    @Published var inputText = ""
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service = AssistantService.shared

    func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isLoading else { return }

        inputText = ""
        errorMessage = nil

        let userMessage = AssistantMessage(role: .user, content: text)
        messages.append(userMessage)
        isLoading = true

        Task {
            do {
                // Pass all messages except the one we just added as history
                let history = messages.dropLast()
                let reply = try await service.sendMessage(text, history: Array(history))
                messages.append(AssistantMessage(role: .assistant, content: reply))
            } catch {
                errorMessage = error.localizedDescription
                // Remove the user message on failure so they can retry
                messages.removeLast()
                inputText = text
            }
            isLoading = false
        }
    }

    func useQuickPrompt(_ prompt: String) {
        inputText = prompt
        sendMessage()
    }
}

// MARK: - Main View

struct AssistantView: View {
    @StateObject private var viewModel = AssistantViewModel()
    @FocusState private var isInputFocused: Bool

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if viewModel.messages.isEmpty && !viewModel.isLoading {
                    WelcomeView(onQuickPrompt: viewModel.useQuickPrompt)
                } else {
                    MessageListView(
                        messages: viewModel.messages,
                        isLoading: viewModel.isLoading
                    )
                }

                if let error = viewModel.errorMessage {
                    ErrorBannerView(message: error) {
                        viewModel.errorMessage = nil
                    }
                }

                InputBarView(
                    text: $viewModel.inputText,
                    isFocused: $isInputFocused,
                    isLoading: viewModel.isLoading,
                    onSend: viewModel.sendMessage
                )
            }
            .navigationTitle("Assistant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !viewModel.messages.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Clear") {
                            viewModel.messages = []
                            viewModel.errorMessage = nil
                        }
                        .foregroundColor(.purple)
                    }
                }
            }
        }
    }
}

// MARK: - Welcome / Empty State

struct WelcomeView: View {
    let onQuickPrompt: (String) -> Void

    private let quickPrompts = [
        ("briefcase.fill", "Tips to improve my team's performance"),
        ("lightbulb.fill", "Fun learning activity for my elementary schooler"),
        ("cpu.fill", "Latest ML trends for product teams"),
        ("map.fill", "Weekend activities in the Bay Area with kids"),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Spacer(minLength: 32)

                // Icon + greeting
                VStack(spacing: 12) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 48))
                        .foregroundColor(.purple)

                    Text("Your Personal Assistant")
                        .font(.title2.bold())

                    Text("Ask me anything about work, your kids, career growth, or AI — I'm here to help.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                // Quick prompts
                VStack(alignment: .leading, spacing: 10) {
                    Text("Try asking…")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 20)

                    ForEach(quickPrompts, id: \.1) { icon, prompt in
                        Button {
                            onQuickPrompt(prompt)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: icon)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.purple)
                                    .frame(width: 28)

                                Text(prompt)
                                    .font(.subheadline)
                                    .foregroundColor(.primary)
                                    .multilineTextAlignment(.leading)

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 14)
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(12)
                            .padding(.horizontal, 16)
                        }
                    }
                }

                Spacer(minLength: 16)
            }
        }
    }
}

// MARK: - Message List

struct MessageListView: View {
    let messages: [AssistantMessage]
    let isLoading: Bool

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(messages) { message in
                        MessageBubble(message: message)
                            .id(message.id)
                    }
                    if isLoading {
                        TypingIndicator()
                            .id("typing")
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .onChange(of: messages.count) { _ in
                withAnimation {
                    if let last = messages.last {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }
            .onChange(of: isLoading) { loading in
                if loading {
                    withAnimation {
                        proxy.scrollTo("typing", anchor: .bottom)
                    }
                }
            }
        }
    }
}

// MARK: - Message Bubble

struct MessageBubble: View {
    let message: AssistantMessage

    private var isUser: Bool { message.role == .user }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if isUser { Spacer(minLength: 60) }

            if !isUser {
                Image(systemName: "sparkles")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 28, height: 28)
                    .background(Color.purple)
                    .clipShape(Circle())
            }

            Text(message.content)
                .font(.body)
                .foregroundColor(isUser ? .white : .primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(isUser ? Color.purple : Color(.secondarySystemBackground))
                .cornerRadius(18)

            if isUser {
                Image(systemName: "person.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 28, height: 28)
                    .background(Color(.systemGray3))
                    .clipShape(Circle())
            }

            if !isUser { Spacer(minLength: 60) }
        }
    }
}

// MARK: - Typing Indicator

struct TypingIndicator: View {
    @State private var dotOffset: [CGFloat] = [0, 0, 0]

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            Image(systemName: "sparkles")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(Color.purple)
                .clipShape(Circle())

            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(Color.secondary)
                        .frame(width: 8, height: 8)
                        .offset(y: dotOffset[index])
                        .onAppear {
                            withAnimation(
                                .easeInOut(duration: 0.5)
                                .repeatForever()
                                .delay(Double(index) * 0.15)
                            ) {
                                dotOffset[index] = -6
                            }
                        }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(18)

            Spacer(minLength: 60)
        }
    }
}

// MARK: - Error Banner

struct ErrorBannerView: View {
    let message: String
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundColor(.red)
            Text(message)
                .font(.footnote)
                .foregroundColor(.primary)
                .lineLimit(2)
            Spacer()
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.footnote.weight(.bold))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color(.systemBackground))
        .overlay(Rectangle().frame(height: 1).foregroundColor(Color(.systemGray5)), alignment: .top)
    }
}

// MARK: - Input Bar

struct InputBarView: View {
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    let isLoading: Bool
    let onSend: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            TextField("Ask me anything…", text: $text, axis: .vertical)
                .lineLimit(1...5)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(20)
                .focused(isFocused)
                .onSubmit {
                    // Submit on return key (unless shift is held — axis handles multiline)
                    onSend()
                }

            Button(action: onSend) {
                Image(systemName: isLoading ? "stop.fill" : "arrow.up.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(text.trimmingCharacters(in: .whitespaces).isEmpty && !isLoading ? .gray : .purple)
            }
            .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty && !isLoading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color(.systemBackground))
        .overlay(Rectangle().frame(height: 0.5).foregroundColor(Color(.systemGray4)), alignment: .top)
    }
}
