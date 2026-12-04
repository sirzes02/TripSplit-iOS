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

## Repository discovery

- Treat the repository root as the source of truth, not only the files visible in the Xcode project navigator.
- Before planning changes, inspect tracked files with `git ls-files` and include hidden files and directories when auditing the project.
- Review `.github/workflows`, scripts, format/lint configuration, documentation, and project configuration files when the task involves CI, testing, tooling, or build behavior.
- Xcode project tools may omit hidden files such as `.github`; use a read-only repository scan when those files are relevant.
- Do not modify or index generated files, `.git` internals, build products, or local user data unless explicitly requested.
