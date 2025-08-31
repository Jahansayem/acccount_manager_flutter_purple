# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Account Manager is a Flutter business application for managing subscription-based services, customer tracking, and financial reporting. It follows clean architecture principles with Riverpod state management and implements a local-first approach with cloud sync via Supabase.

## Common Development Commands

### Dependencies and Code Generation
```bash
# Install dependencies
flutter pub get

# Generate code (run after entity changes)
flutter packages pub run build_runner build

# Generate code with conflict resolution
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### Build Commands
```bash
# Debug build with environment variables
flutter build apk --debug --dart-define=SUPABASE_URL=%SUPABASE_URL% --dart-define=SUPABASE_ANON_KEY=%SUPABASE_ANON_KEY% --dart-define=ONESIGNAL_APP_ID=%ONESIGNAL_APP_ID%

# Alternative: Use the provided build script
build_with_env.bat
```

### Testing and Quality
```bash
# Run tests
flutter test

# Analyze code (uses very_good_analysis rules)
flutter analyze
```

## Architecture Overview

### Domain-Driven Design Structure
- **Domain Layer** (`lib/domain/`): Entities and repository interfaces
  - Entities are the core business objects with Hive type adapters
  - All entity changes require running `build_runner` to generate `.g.dart` files
  - Hive type IDs are pre-assigned (range 3-7) - do not modify

- **Data Layer** (`lib/data/`): Implementation of repositories, models, and data sources
  - Local data sources using Hive for offline-first approach
  - Remote data sources using Supabase for cloud sync
  - Repository pattern bridges domain and data layers

- **Presentation Layer** (`lib/presentation/`): UI components organized by feature
  - Pages structured by business feature (accounts, customers, expenses, reports)
  - Riverpod providers for state management

### State Management (Riverpod)
- Uses `flutter_riverpod` with code generation via `riverpod_generator`
- Provider pattern with dependency injection
- Async providers for data operations
- Provider annotations trigger code generation

### Navigation (GoRouter)
- Declarative routing with type-safe navigation
- State passing via `extra` parameter in route configuration
- Route guards for authentication (see main.dart routing setup)

### Data Storage Strategy
- **Local-first**: Hive boxes for offline capability
- **Cloud sync**: Supabase for backup and multi-device synchronization
- **Hybrid approach**: Local operations with background sync to cloud

## Critical Development Patterns

### Entity-First Development
1. All business logic starts with domain entities in `lib/domain/entities/`
2. Entities use Hive annotations for local storage type adapters
3. **Always run code generation after entity changes**: `flutter packages pub run build_runner build`
4. Generated `.g.dart` files must not be modified directly

### Environment Configuration
- External service configuration loaded via `String.fromEnvironment()`
- Required environment variables:
  - `SUPABASE_URL`: Supabase project URL
  - `SUPABASE_ANON_KEY`: Supabase anonymous key
  - `ONESIGNAL_APP_ID`: OneSignal app ID for notifications
- Use `build_with_env.bat` for development builds with pre-configured values

### Code Generation Dependencies
- **Generated files to verify**: `.g.dart` files for Hive adapters and Riverpod providers
- **When to regenerate**: After any changes to entities, providers with annotations, or JSON serializable models
- **Conflict resolution**: Use `--delete-conflicting-outputs` flag when build conflicts arise

## Key Files and Their Purposes

- `lib/main.dart`: App initialization, Hive setup, route configuration
- `lib/core/services/`: External service integrations (Supabase, OneSignal, Hive)
- `lib/domain/entities/`: Core business entities with Hive type adapters
- `pubspec.yaml`: Uses `any` versions for flexibility during development
- `analysis_options.yaml`: Enforces very_good_analysis lint rules
- `.cursorrules`: Detailed project intelligence and development patterns

## Development Workflow

1. **Entity modifications**: Always regenerate code after changes
2. **New features**: Start with domain entity, work outward to UI
3. **Build process**: Run `flutter pub get` → code generation → build
4. **Error resolution**: Check generated files first, then dependencies
5. **Environment setup**: Verify environment variables before building for external services

## Architectural Principles

- Clean architecture with clear separation of concerns
- Repository pattern for data access abstraction  
- Local-first data strategy with cloud synchronization
- Type-safe navigation and state management
- Code generation for boilerplate reduction
- Comprehensive linting with very_good_analysis rules