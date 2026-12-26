# AFENTS.md

## Project overview

Kelivo is an Android LLM chat client built with Flutter. Package name is `Kelivo` — imports use `package:Kelivo/...`.

## Architecture

- **Feature-based structure**: `lib/features/<feature>/` with `pages/`, `widgets/`, `models/`, `utils/` subdirectories.
- **State management**: Provider (`lib/core/providers/`).
- **Database**: Drift (`lib/core/database/`). Schema versions tracked in `drift_schemas/`.
- **Workspace environment**: the workspace shell runs in an Ubuntu environment embedded through PRoot (`tool/fetch_proot.sh`, `integration_test/workspace/android_proot_test.dart`). There is no desktop or iOS shell target.
- **Localization**: edit `lib/l10n/app_en.arb` and `app_zh.arb` for product changes. Give every English key an `@key.description` explaining its UI location, meaning, and placeholders; update that description when the meaning changes. Keep both source key sets identical. Run `python3 tool/l10n/translate.py sync`, then `python3 tool/l10n/translate.py check`; commit the translated ARBs, translation state, and generated Dart output. The tool synchronizes `app_zh_Hans.arb` and translates the other languages from both sources plus the descriptions. For credentials, adding languages, or translation corrections, read [the localization workflow](tool/l10n/README.md). Inspect affected keys and tool summaries instead of loading every language file into the agent context.

## Pre-commit checklist

Format changed Dart files with `dart format`, including files under `lib/`,
`test/`, `integration_test/`, `tool/`, `dependencies/markstream/lib/`, and
`dependencies/markstream/test/`. For code changes, run static analysis before
committing:

```bash
flutter pub get --directory tool/l10n --enforce-lockfile
dart analyze --fatal-infos lib test integration_test tool
(cd dependencies/markstream && flutter pub get && dart analyze --fatal-infos)
```

For ordinary changes, run only the test files or directories covering the
changed behavior and affected callers, using `flutter test <test paths>`.
If `markstream` is affected, also run its relevant tests from
`dependencies/markstream`; root-package checks do not cover this path package.

Run the full test suites locally only when merging a major feature, such as a
cross-feature integration or broad architectural change:

```bash
flutter test
(cd dependencies/markstream && flutter pub get && flutter test)
```

All required checks must pass. Documentation-only changes do not require Dart
analysis or Flutter tests. CI (`pr-check.yml`) still runs static analysis and
the full test suites for both packages on every PR.

## Benchmarks are not tests

`test/perf/*_bench.dart` print timings and contain no `expect()`, so they cannot
fail. They are named out of the default `_test.dart` glob and so are skipped by
`flutter test`. Run one explicitly:

```bash
flutter test test/perf/timeline_scroll_bench.dart
```

## UI guidelines

- **Use app-defined widgets** from `lib/shared/widgets/` and `lib/shared/dialogs/` instead of raw Flutter/Material widgets wherever an equivalent exists (e.g. `SectionCard`, `CustomBottomSheet`, `IosFormTextField`, `IosCheckbox`, `InteractiveDrawer`).
- **BottomSheet**: both Flutter's built-in bottom sheet and `CustomBottomSheet` are fine.
- **Icons**: use `lucide_icons_flutter`, not `Icons.*` from Material.
- **Animations**: use `flutter_animate` / `animations` for motion.
- When building a new page, make one layout that adapts to the phone screen and to wide windows; do not add a separate desktop layout.

## Code style

- Do not preserve backward compatibility. Remove obsolete paths instead of adding compatibility layers, fallbacks, or migrations.
- Choose the simplest implementation that fully meets the current requirements. Avoid speculative abstractions, configuration, and indirection.
- Grow the system in layers. Start from the smallest version that works end to end, and add each new capability on top of a product that already works. Never trade a working product for unfinished complexity.
- Keep components modular and concerns clearly separated.
- Prefer established, well-maintained libraries when they reduce overall complexity or improve reliability. Do not reimplement common functionality without a clear reason.
- Lean on the dependencies already in the project before writing your own implementation or adding packages. Do not assume a library lacks a capability without checking its documentation and types.
- Make architectural decisions for the long term. Do not accept a stopgap that only works for now and is meant to be replaced later.

## Local dependencies

Several packages live under `dependencies/` and are referenced by path in `pubspec.yaml` (e.g. `markstream`, `mcp_client`, `flutter_tts`, `flutter_math_fork`, `downsize`, `flutter_inappwebview_android`, `terminal_view`). The analyzer excludes the vendored packages listed under `exclude` in `analysis_options.yaml`.

## Useful commands

```bash
flutter pub get                             # install dependencies
flutter gen-l10n                            # regenerate l10n files
dart run build_runner build                 # regenerate Drift code
```

## Message search index

`message_search_fts` is a derived index tokenized on the SQLite worker by
`kelivo_search_text`. `AppDatabase.open` registers it; a test that searches an
in-memory database must pass `setup: AppDatabase.installSearchFunctions` to
`NativeDatabase.memory`, as `test/support/business_test_harness.dart` does.

## Message favorites

A starred reply is an `extension_entity_rows` row of kind `messageFavorite`
whose `id` is the message, so nothing cascades. `deleteConversation`,
`_deleteMessages` and `clearAllData` remove it with the message; a new path
that deletes `message_rows` must do the same. `MessageFavoritesProvider` sweeps
what is left at startup, and the list query joins `message_rows` so an orphan is
never shown.

## App control

When changing a setting exposed by the `kelivo` tool, update its option,
validation and help in `lib/core/services/app_control/`. Keep credential
values write-only. Update the corresponding page in
`assets/app_control/manual/` and its example tests when rendering changes.
