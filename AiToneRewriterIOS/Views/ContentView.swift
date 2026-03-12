import SwiftUI

struct ContentView: View {
    @State private var apiKey: String = AIRewriteEngine.getAPIKey() ?? ""
    @State private var isAPIKeySaved = AIRewriteEngine.isAPIKeyConfigured
    @State private var showSavedAlert = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                headerSection

                // Setup Steps
                setupSection

                // API Key
                apiKeySection

                // How It Works
                howItWorksSection

                // Available Tones
                tonesSection

                // Privacy
                privacySection
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .background(Color(hex: "1A1A2E"))
        .alert("API Key Saved", isPresented: $showSavedAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your API key has been saved and is accessible by the keyboard extension.")
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("✍️")
                .font(.system(size: 56))
                .padding(.top, 40)

            Text("AI Tone Rewriter")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)

            Text("Rewrite your messages with the perfect tone")
                .font(.system(size: 14))
                .foregroundColor(Color.white.opacity(0.5))
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Setup

    private var setupSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Setup Instructions")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)

            SetupStepView(
                number: "1",
                title: "Add Keyboard",
                description: "Go to Settings → General → Keyboard → Keyboards → Add New Keyboard → Select \"Tone Rewriter\"",
                buttonTitle: "Open Settings",
                action: openKeyboardSettings
            )

            SetupStepView(
                number: "2",
                title: "Allow Full Access",
                description: "Tap \"Tone Rewriter\" in your keyboard list → Enable \"Allow Full Access\" (required for AI rewriting)",
                buttonTitle: nil,
                action: nil
            )

            SetupStepView(
                number: "3",
                title: "Set API Key",
                description: "Enter your OpenAI API key below so the keyboard can rewrite messages",
                buttonTitle: nil,
                action: nil
            )

            SetupStepView(
                number: "4",
                title: "Use It!",
                description: "Open any messaging app → Switch to \"Tone Rewriter\" keyboard → Type a message → Tap a tone!",
                buttonTitle: nil,
                action: nil
            )
        }
    }

    // MARK: - API Key

    private var apiKeySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("OpenAI API Key")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)

            HStack(spacing: 0) {
                TextField("sk-...", text: $apiKey)
                    .textFieldStyle(.plain)
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(14)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }
            .background(Color(hex: "16213E"))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )

            Button(action: saveAPIKey) {
                HStack {
                    Spacer()
                    Text(isAPIKeySaved ? "Update API Key" : "Save API Key")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.vertical, 14)
                .background(Color(hex: "6C63FF"))
                .cornerRadius(12)
            }

            if isAPIKeySaved {
                HStack(spacing: 6) {
                    Text("✅")
                    Text("API key configured")
                        .font(.system(size: 13))
                        .foregroundColor(Color.green.opacity(0.8))
                }
            }
        }
    }

    // MARK: - How It Works

    private var howItWorksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How It Works")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)

            VStack(alignment: .leading, spacing: 8) {
                FlowStepView(text: "Type a message in any app")
                FlowStepView(text: "Switch to the Tone Rewriter keyboard")
                FlowStepView(text: "Tap a tone from the bar (e.g. 💼 Professional)")
                FlowStepView(text: "Your message is instantly rewritten!")
            }
            .padding(16)
            .background(Color(hex: "16213E"))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.05), lineWidth: 1)
            )
        }
    }

    // MARK: - Tones

    private var tonesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Available Tones")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                ForEach(Mood.allCases) { mood in
                    HStack(spacing: 8) {
                        Text(mood.emoji)
                            .font(.system(size: 20))
                        Text(mood.displayName)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color(hex: "2A2A4A"))
                    .cornerRadius(10)
                }
            }
        }
    }

    // MARK: - Privacy

    private var privacySection: some View {
        VStack(spacing: 8) {
            Text("🔒 Privacy First")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.6))

            Text("Messages are never stored. Text is processed only when you tap a tone. Your API key is stored securely on-device.")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.3))
                .multilineTextAlignment(.center)
        }
        .padding(.top, 16)
    }

    // MARK: - Actions

    private func saveAPIKey() {
        let trimmed = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        AIRewriteEngine.saveAPIKey(trimmed)
        isAPIKeySaved = true
        showSavedAlert = true
    }

    private func openKeyboardSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Supporting Views

struct SetupStepView: View {
    let number: String
    let title: String
    let description: String
    let buttonTitle: String?
    let action: (() -> Void)?

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Text(number)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(Color(hex: "6C63FF"))
                .cornerRadius(14)

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)

                Text(description)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.5))
                    .fixedSize(horizontal: false, vertical: true)

                if let buttonTitle = buttonTitle, let action = action {
                    Button(action: action) {
                        Text(buttonTitle)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(hex: "6C63FF"))
                    }
                    .padding(.top, 2)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(hex: "16213E"))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}

struct FlowStepView: View {
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(Color(hex: "6C63FF"))
                .frame(width: 6, height: 6)
            Text(text)
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.7))
        }
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
