# TripSplit — Guidelines for Codex

## Change approval

- Never modify code, configuration, or any repository file without explicit approval.
- Before making changes, show the proposed result first: a diff, the full new file content, or the exact commands to run.
- Wait for a clear confirmation before applying edits, staging files, running `git rm`, committing, or pushing.
- Read-only inspection (reading files, `git status`, `git ls-files`, builds that do not modify sources) does not need approval.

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

- Use Swift Testing (`@Suite`, `@Test`, `#expect`, `#require`) for new unit tests.
- Existing XCTest unit tests are being migrated incrementally; when you substantially edit an XCTest file, migrate it to Swift Testing in the same change.
- Do not mix XCTest and Swift Testing within a single file.
- Use XCUIAutomation for UI tests.
- Do not build the project or run tests unless explicitly asked; the developer builds and tests locally.
- When finishing a change, list which tests are relevant so the developer can run them.
- Do not modify unrelated files.

## Xcode workflow

- Use Xcode project tools to read and edit source files.
- Do not call `BuildProject`, `XcodeRefreshCodeIssuesInFile`, or run test actions unless explicitly asked.
- Preserve existing previews and mock repositories.

## Token usage

- Keep responses short: lead with the answer or the proposed change, skip recaps of what was already said.
- Read only the files and line ranges the task needs; prefer `grep`/search over reading whole files.
- Do not re-read a file that was just read or edited unless it may have changed.
- Show diffs instead of full file contents, except for new or very small files.
- Batch related read-only commands into a single call.
- Do not explore the whole repository for small, localized tasks; follow "Repository discovery" only when the task touches CI, tooling, build configuration, or cross-cutting changes.
- Ask a short clarifying question instead of exploring multiple speculative approaches.
- Do not generate documentation, summaries, or extra files unless requested.

## Repository discovery

- Treat the repository root as the source of truth, not only the files visible in the Xcode project navigator.
- For audits or cross-cutting changes, inspect tracked files with `git ls-files` and include hidden files and directories when auditing the project.
- Review `.github/workflows`, scripts, format/lint configuration, documentation, and project configuration files when the task involves CI, testing, tooling, or build behavior.
- Xcode project tools may omit hidden files such as `.github`; use a read-only repository scan when those files are relevant.
- Do not modify or index generated files, `.git` internals, build products, or local user data unless explicitly requested.
