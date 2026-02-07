import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var profileStore: ProfileStore
    @State private var childName = ""
    @State private var childAge = 5
    @State private var selectedEmoji = "🎨"
    @State private var currentStep = 0

    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 8) {
                Text("Little Artist")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.purple, .pink, .orange],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text("Discover the artist in your child")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 60)
            .padding(.bottom, 40)

            if currentStep == 0 {
                welcomeStep
            } else {
                profileStep
            }

            Spacer()
        }
        .padding()
    }

    private var welcomeStep: some View {
        VStack(spacing: 32) {
            VStack(spacing: 20) {
                FeatureRow(
                    icon: "camera.fill",
                    color: .purple,
                    title: "Capture Artwork",
                    description: "Take photos of your child's drawings and paintings"
                )
                FeatureRow(
                    icon: "sparkles",
                    color: .orange,
                    title: "Understand Their Art",
                    description: "Get insights into what your child is expressing"
                )
                FeatureRow(
                    icon: "chart.line.uptrend.xyaxis",
                    color: .green,
                    title: "Track Progress",
                    description: "Watch their artistic skills grow over time"
                )
                FeatureRow(
                    icon: "heart.fill",
                    color: .pink,
                    title: "Encourage Growth",
                    description: "Receive tips to nurture their creativity"
                )
            }
            .padding(.horizontal)

            Button {
                withAnimation {
                    currentStep = 1
                }
            } label: {
                Text("Get Started")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.purple)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal)
        }
    }

    private var profileStep: some View {
        VStack(spacing: 24) {
            Text("Create Your Child's Profile")
                .font(.title2)
                .fontWeight(.semibold)

            VStack(spacing: 16) {
                // Name
                VStack(alignment: .leading, spacing: 6) {
                    Text("Child's Name")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    TextField("Enter name", text: $childName)
                        .textFieldStyle(.roundedBorder)
                        .font(.body)
                }

                // Age
                VStack(alignment: .leading, spacing: 6) {
                    Text("Age: \(childAge)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Stepper("Age: \(childAge)", value: $childAge, in: 1...18)
                        .labelsHidden()
                }

                // Avatar
                VStack(alignment: .leading, spacing: 6) {
                    Text("Choose an Avatar")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    EmojiPicker(selectedEmoji: $selectedEmoji)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 16))

            Button {
                guard !childName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                profileStore.addProfile(
                    name: childName.trimmingCharacters(in: .whitespaces),
                    age: childAge,
                    emoji: selectedEmoji
                )
            } label: {
                Text("Create Profile")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        childName.trimmingCharacters(in: .whitespaces).isEmpty
                        ? Color.gray
                        : Color.purple
                    )
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .disabled(childName.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding(.horizontal)
    }
}

struct FeatureRow: View {
    let icon: String
    let color: Color
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 44, height: 44)
                .background(color.opacity(0.15))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }
}
