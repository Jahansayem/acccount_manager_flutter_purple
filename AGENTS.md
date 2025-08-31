# Repository Guidelines

## Project Structure & Module Organization
- lib/: Clean architecture layers
  - core/: shared constants, providers, services (Supabase, Hive, OneSignal), utils.
  - domain/: entities, repositories (interfaces), usecases.
  - data/: models, local/remote datasources, repository implementations.
  - presentation/: pages, widgets, navigation, Riverpod providers.
- test/: unit/, widget/, integration/ organized to mirror lib/.
- platform targets: android/, ios/, web/, linux/, macos/, windows/.
- Config: .env (copy from .env.example). Schema: supabase_schema.sql.

## Build, Test, and Development Commands
- Install deps: `flutter pub get`
- Codegen (models/providers): `dart run build_runner build --delete-conflicting-outputs`
- Analyze: `dart analyze`
- Format: `dart format lib test`
- Run app (example): `flutter run -d chrome` or `flutter run -d windows`
- Tests (all): `flutter test`
- Build release (examples): `flutter build apk --release`, `flutter build web`

## Coding Style & Naming Conventions
- Lints: `very_good_analysis` with custom rules in `analysis_options.yaml` (e.g., always_use_package_imports, avoid_print, prefer_const_*).
- Indentation: 2 spaces; file names snake_case (e.g., `expense_model.dart`).
- Types: Classes/Enums PascalCase; methods/vars camelCase.
- Suffixes: `*_entity.dart`, `*_model.dart`, `*_repository.dart`, `*_provider.dart`.

## Testing Guidelines
- Frameworks: `flutter_test`, `mockito`.
- Location: mirror `lib/` under `test/unit`, `test/widget`, `test/integration`.
- Naming: `*_test.dart`; group by feature (e.g., `test/unit/data/repositories/expense_repository_impl_test.dart`).
- Run: `flutter test` or scope to a folder/file.

## Commit & Pull Request Guidelines
- Commits: Prefer Conventional Commits (feat:, fix:, refactor:, test:, docs:, chore:). Keep them small and focused.
- Before PR: `dart format`, `dart analyze`, `flutter test`, and regenerate code if annotations changed.
- PRs: clear description, link issues, include screenshots for UI changes, note env/config impacts.

## Security & Configuration Tips
- Secrets: never commit `.env`. Start from `.env.example` and document any new keys.
- Supabase/OneSignal: manage keys via `.env`; verify platform setup per target.
- Platform builds: use `build_with_env.bat` or equivalent scripts when provided.

