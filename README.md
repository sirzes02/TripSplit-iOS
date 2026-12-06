# TripSplit

TripSplit is an iOS app for tracking shared trip expenses.

## Development setup

Install the Swift tools used by the project: [SwiftFormat](https://github.com/nicklockwood/SwiftFormat) and [SwiftLint](https://github.com/realm/SwiftLint). Make sure both commands are available in your `PATH`.

After cloning the repository, run this once from the project directory to enable the shared pre-commit hook:

```sh
git config core.hooksPath scripts/hooks
```

The hook runs SwiftFormat and SwiftLint before each commit. SwiftFormat applies formatting automatically and stages the formatted Swift files. If SwiftLint reports errors, the commit is stopped; fix the reported issues and try again.

The commit message is also validated. Use the Conventional Commits format:

```text
type: short description
type(scope): short description
```

Allowed types are `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, and `revert`. For example: `feat(expenses): add shared expense tracking`.

You can also run both tools manually at any time:

```sh
./format.sh
```

## Requirements

- Xcode 27.2 or later, iOS 27.1 deployment target
- SwiftFormat 0.64.7 and SwiftLint 0.65.1. CI pins these versions in
  `.github/workflows/ios-ci.yml`; update both places together.

## Architecture

Each feature lives in `TripSplit/Features/<Feature>/` and is split into three layers:

- `Domain`: models, pure rules (`BalanceCalculator`, `ExpenseValidator`,
  `ExpenseShareCalculator`), repository and use case protocols, and `Default*UseCase`
  implementations.
- `Data`: SwiftData entities, mappers and `Local*Repository` implementations, plus
  in-memory `Mock*Repository` types for previews.
- `Presentation`: SwiftUI views and `@Observable` ViewModels that talk only to use cases.

`AppDependencies` builds the use cases once and views create their ViewModels from it.
Navigation uses typed `AppRoute` values resolved in `AppRouteDestination`.

### Persistence

SwiftData models are versioned in `TripSplitSchemaV1`. Never edit a frozen schema:
add `TripSplitSchemaV2`, point the entity typealiases to it and add a migration stage
to `TripSplitMigrationPlan`. Receipt images are stored as protected files in
Application Support.

## Running tests

```sh
xcodebuild test \
  -project TripSplit.xcodeproj \
  -scheme TripSplit \
  -destination 'platform=iOS Simulator,name=iPhone Duo,OS=27.1'
```

Unit tests use Swift Testing; UI tests use XCTest. Test doubles live in
`TripSplitTests/Mocks` and are named `*Spy`.

## Localization

User-facing text goes through `AppStrings` and `Localizable.xcstrings`
(English source, `es-419` translation).

## License

Copyright (c) 2026 Santi. All rights reserved. See [LICENSE](LICENSE).
