import SwiftUI

struct ContentView: View {
    // MARK: - Properties

    @Environment(\.appDependencies) private var dependencies
    @State private var hasStarted = false

    // MARK: - Body

    var body: some View {
        Group {
            if hasStarted {
                if let dependencies {
                    TripListView(dependencies: dependencies)
                } else {
                    ContentUnavailableView(
                        AppStrings.startupFailureTitle,
                        systemImage: "exclamationmark.triangle"
                    )
                }
            } else {
                WelcomeView {
                    hasStarted = true
                }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: hasStarted)
    }
}

// MARK: - WelcomeView

private struct WelcomeView: View {
    let onStart: () -> Void

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                Spacer(minLength: 24)

                VStack(spacing: 20) {
                    Image("TripSplitBrand")
                        .resizable()
                        .scaledToFit()
                        .frame(width: min(geometry.size.width * 0.58, 250))
                        .accessibilityLabel(Text(verbatim: "TripSplit"))

                    Text(AppStrings.welcomeTagline)
                        .font(.title3)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 28)
                .frame(maxWidth: .infinity)
                .tripSplitCard()

                Spacer(minLength: 32)

                VStack(spacing: 14) {
                    Button(action: onStart) {
                        Label(AppStrings.welcomeStart, systemImage: "arrow.right")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.tripSplitBlue)
                    .controlSize(.large)
                    .accessibilityIdentifier("welcome.start")

                    Button(AppStrings.welcomeSignIn) {}
                        .font(.body)
                        .buttonStyle(.plain)
                        .foregroundStyle(Color.tripSplitBlue)
                        .disabled(true)
                        .accessibilityHint(String(localized: AppStrings.welcomeSignInDisabledHint))
                }
                .padding(.horizontal, 12)
                .padding(.bottom, max(geometry.safeAreaInsets.bottom == 0 ? 20 : 12, 12))
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(TripSplitScreenBackground())
        }
    }
}

// MARK: - Previews

#Preview("Content") {
    ContentView()
        .environment(\.appDependencies, PreviewData.dependencies())
}
