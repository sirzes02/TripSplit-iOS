# TripSplit — Guidelines for Codex

## Change approval

- Never modify code, configuration, or any repository file without explicit approval.
- Before making changes, show the proposed result first: a diff, the full new file content, or the exact commands to run.
- Wait for a clear confirmation before applying edits, staging files, running `git rm`, committing, or pushing.
- Read-only inspection (reading files, `git status`, `git ls-files`, builds that do not modify sources) does not need approval.

## Architecture

- Use SwiftUI with `@Observable` for ViewModels. The app target uses `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`, so do not add `@MainActor` explicitly there; the test targets still need it.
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
- Unit tests use Swift Testing only; XCTest is reserved for UI tests.
- Do not mix XCTest and Swift Testing within a single file.
- Use XCUIAutomation for UI tests.
- Do not build the project or run tests unless explicitly asked; the developer builds and tests locally.
- When finishing a change, list which tests are relevant so the developer can run them.
- Do not modify unrelated files.

## Project conventions

### Structure

- Each feature lives in `Features/<Feature>/` with `Domain/{Models,Protocols,UseCases}`, `Data/{Entities,Mappers,Repositories,PreviewContent}` and `Presentation/{ViewModels,Models,Formatters}`. Folder names are PascalCase.
- One primary type per file; the file is named after the type. Helper structs used by a ViewModel go in `Presentation/Models/`.
- Do not add file header comments; SwiftFormat strips them (`--header strip`).
- No trailing commas (`--trailing-commas never`).
- Use `Id` in identifiers (`tripId`, `participantId`), never `ID`.

### Domain and data

- Protocols end in `Protocol` (`TripRepositoryProtocol`, `ReceiptFileStoreProtocol`). Implementations are prefixed by their kind: `Local*Repository`, `Default*UseCase`.
- Mappers are `enum`s with `static func toDomain(_:)` first and `static func toEntity(_:...)` second. Map with function references: `.map(TripMapper.toDomain)`.
- Repositories look up single entities through a `private func fetchEntity(id:)` that uses `#Predicate` and `fetchLimit = 1`. Never fetch everything and filter in memory.
- User-facing text goes through `AppStrings` and `Localizable.xcstrings` (English source, `es-419` translation). No string literals in views, except `Text(verbatim:)` for non-translatable symbols.

### ViewModels

- List ViewModels are named `<Feature>ListViewModel`; form ViewModels `<Feature>FormViewModel`; other screens `<Screen>ViewModel`.
- Inject explicit use cases (and the `tripId` context when needed) through `init`; never pass `AppDependencies` into a ViewModel. Views build their ViewModel from `AppDependencies`.
- Loading state is `private(set) var state: LoadState<T>`, with computed accessors (`items`, `isLoading`). Alerts use `var errorMessage: String?`.
- Lists expose `load()` (shows the spinner), `refresh()` (silent, keeps data on failure) and `delete(_:)`.
- Forms hold their editable fields as `var` properties bound with `$viewModel.field`, and expose `isEditing`, `canSave`, `isSaving` and `save()`.
- Every `do/catch` around async work handles `catch is CancellationError` first.

### MARK comments

- Use `// MARK: - Title`, with a blank line before and after, to split files into sections. List only the sections a file actually has, in this order:
  - ViewModels: `Dependencies`, `State`, `Init`, `Actions`, `Formatting`, `Private Methods`. Large ViewModels may replace `Actions` and `Private Methods` with topic sections (for example `Input`, `Receipt`, `Save`, `Validation`).
  - Views: `Properties`, `Init`, `Body`, `Subviews`, `Actions`, one section per file-private helper type (named after the type), then `Previews`.
  - Repositories: `Dependencies`, `Init`, the implemented protocol name (for example `TripRepositoryProtocol`), extra public methods, `Private Methods`.
  - Grouping types (`AppStrings`, `PreviewData`, `TestData`, formatters): one section per group.
  - Test spies: `Stubbed Data`, `Error Injection`, `Call Counts`, the implemented protocol name.
  - Test suites: `SUT Factory`, then one section per method under test.
- Skip MARKs in small, single-purpose files (roughly under 40 lines): models, entities, mappers, protocols and use cases.

### Previews and test doubles

- Previews build dependencies with `PreviewData.dependencies(trips:participants:expenses:settlements:)` and sample data from `PreviewData`.
- `Mock*Repository` types are in-memory implementations for previews (`Data/PreviewContent`).
- Test doubles live in `TripSplitTests/Mocks` and are named `*Spy`; they record call counts and allow injecting errors.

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
