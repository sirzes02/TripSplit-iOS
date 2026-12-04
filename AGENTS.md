# TripSplit — Guidelines for Codex

## Architecture

- Use SwiftUI with `@Observable` and `@MainActor` for ViewModels.
- Store observable ViewModels in views using `@State private`.
- Use `AppDependencies` for dependency injection.
- Access repositories through `AppDependencies`, not through global state.
- Keep Views focused on presentation and user interaction.
- Keep validation, loading, saving and error handling inside ViewModels.
- Repositories must remain behind domain protocols.

## Swift style

- Use 4-space indentation.
- Use PascalCase for types and camelCase for properties and methods.
- Prefer `async/await`.
- Avoid `Combine` and `ObservableObject`.
- Avoid force unwraps.
- Use stable `Identifiable` IDs in `ForEach`.

## Testing

- Use Swift Testing for unit tests.
- Use XCUIAutomation for UI tests.
- Build the project after changes.
- Run the relevant tests before finishing.
- Do not modify unrelated files.

## Xcode workflow

- Use Xcode project tools to read and edit source files.
- Use `BuildProject` to validate compilation.
- Use `XcodeRefreshCodeIssuesInFile` while editing.
- Preserve existing previews and mock repositories.
