# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- Mark a debt as paid from the balances screen, recording a settlement.
- Typed navigation with `AppRoute`, `AppRouter` and `AppRouteDestination`.
- Domain rules for expenses: `ExpenseValidator` and `ExpenseShareCalculator`, enforced by
  `DefaultExpenseUseCase`.
- Unit tests for every ViewModel, the expense use case, the receipt file store and more
  balance scenarios.

### Changed

- Receipts are stored in Application Support with complete file protection.
- SwiftData entities are frozen inside `TripSplitSchemaV1` for safe future migrations.
- Receipt image compression runs off the main thread.
- Orphaned receipt files are cleaned once per launch instead of on every save.
- New expenses default to the device region's currency, validated against ISO 4217.
- Balances are calculated with participant ids; names are resolved in presentation.
- CI pins SwiftFormat and SwiftLint versions and treats warnings as errors.

### Fixed

- Expenses without shares no longer split across the trip's current participants.
