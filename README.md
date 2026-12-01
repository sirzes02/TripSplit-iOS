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
