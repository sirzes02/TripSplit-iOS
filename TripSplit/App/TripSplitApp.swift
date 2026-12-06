import SwiftData
import SwiftUI

@main
struct TripSplitApp: App {
    var body: some Scene {
        WindowGroup {
            AppBootstrapView()
        }
    }
}

// MARK: - AppBootstrapView

private struct AppBootstrapView: View {
    @State private var dependencyContainer: DependencyContainer?
    @State private var startupError: StartupError?

    var body: some View {
        Group {
            if let dependencyContainer {
                ContentView()
                    .environment(
                        \.appDependencies,
                        dependencyContainer.appDependencies
                    )
                    .environment(
                        \.modelContext,
                        dependencyContainer.modelContainer.mainContext
                    )
                    .modelContainer(dependencyContainer.modelContainer)
            } else if let startupError {
                StartupFailureView(
                    technicalDetails: startupError.technicalDetails,
                    onRetry: initializeDependencies
                )
            } else {
                ProgressView(AppStrings.startupLoading)
                    .controlSize(.large)
                    .tint(.tripSplitBlue)
            }
        }
        .task {
            initializeDependenciesIfNeeded()
        }
    }

    private func initializeDependenciesIfNeeded() {
        guard dependencyContainer == nil, startupError == nil else {
            return
        }

        initializeDependencies()
    }

    private func initializeDependencies() {
        startupError = nil

        do {
            let environment: AppEnvironment = ProcessInfo.processInfo.arguments.contains("-ui-testing")
                ? .testing
                : .production
            dependencyContainer = try DependencyContainer(environment: environment)
        } catch {
            dependencyContainer = nil
            startupError = StartupError(error: error)
        }
    }
}

// MARK: - StartupError

private struct StartupError {
    let technicalDetails: String?

    init(error: Error) {
        #if DEBUG
            technicalDetails = String(reflecting: error)
        #else
            technicalDetails = nil
        #endif
    }
}

// MARK: - StartupFailureView

private struct StartupFailureView: View {
    let technicalDetails: String?
    let onRetry: () -> Void

    var body: some View {
        ZStack {
            TripSplitScreenBackground()

            ContentUnavailableView {
                Label(
                    AppStrings.startupFailureTitle,
                    systemImage: "externaldrive.badge.exclamationmark"
                )
            } description: {
                Text(AppStrings.startupFailureMessage)
            } actions: {
                Button(AppStrings.startupRetry, action: onRetry)
                    .buttonStyle(.borderedProminent)
                    .tint(Color.tripSplitBlue)

                #if DEBUG
                    if let technicalDetails {
                        Text(technicalDetails)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .textSelection(.enabled)
                            .padding(.top, 8)
                    }
                #endif
            }
        }
    }
}
