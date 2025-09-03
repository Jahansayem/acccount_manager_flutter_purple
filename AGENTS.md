# Repository Guidelines

## Project Structure & Module Organization
- Source: `lib/` using Clean Architecture:
  - `core/` shared constants, providers, services (Supabase, Hive, OneSignal), utils.
  - `domain/` entities, repositories (interfaces), usecases.
  - `data/` models, local/remote datasources, repository implementations.
  - `presentation/` pages, widgets, navigation, Riverpod providers.
- Tests mirror `lib/` under `test/unit`, `test/widget`, `test/integration`.
- Platforms: `android/`, `ios/`, `web/`, `linux/`, `macos/`, `windows/`.
- Config: copy `.env` from `.env.example`. DB schema: `supabase_schema.sql`.

## Build, Test, and Development Commands
- Install deps: `flutter pub get`.
- Generate code (models/providers): `dart run build_runner build --delete-conflicting-outputs`.
- Analyze code: `dart analyze` (fail PRs on warnings).
- Format: `dart format lib test` (2‑space indentation).
- Run app: `flutter run -d chrome` (web) or `flutter run -d windows`.
- Tests: `flutter test` (scope to folder/file as needed).
- Release builds: `flutter build apk --release`, `flutter build web`.

## Coding Style & Naming Conventions
- Lints: `very_good_analysis` (+ custom rules in `analysis_options.yaml`).
- Imports: always package imports (no relative from `lib/`).
- Names: files `snake_case.dart`; classes/enums PascalCase; methods/vars camelCase.
- Suffixes: `*_entity.dart`, `*_model.dart`, `*_repository.dart`, `*_provider.dart`.
- Avoid `print`; prefer logging/diagnostics; favor `const` where possible.

## Testing Guidelines
- Frameworks: `flutter_test`, `mockito`.
- Location: mirror `lib/` under `test/unit`, `test/widget`, `test/integration`.
- Naming: `*_test.dart`; group by feature and layer.
- Run locally with `flutter test`; add focused tests for changed code.

## Commit & Pull Request Guidelines
- Commits: Conventional Commits (`feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`); keep small and scoped.
- Before PR: `dart format`, `dart analyze`, `flutter test`, and regenerate code if annotations changed.
- PRs: clear description, link issues, screenshots for UI changes, and note env/config impacts.

## Security & Configuration Tips
- Do not commit secrets; keep `.env` out of VCS. Document new keys in `.env.example`.
- Manage Supabase/OneSignal keys via `.env`; confirm per‑platform setup.
- For platform builds, prefer provided scripts (e.g., `build_with_env.bat`) when available.

