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

# Watch mode for continuous code generation during development
flutter packages pub run build_runner watch
```

### Build Commands
```bash
# Debug build with environment variables
flutter build apk --debug --dart-define=SUPABASE_URL=%SUPABASE_URL% --dart-define=SUPABASE_ANON_KEY=%SUPABASE_ANON_KEY% --dart-define=ONESIGNAL_APP_ID=%ONESIGNAL_APP_ID%

# Alternative: Use the provided build script (Windows)
build_with_env.bat

# Run app for development
flutter run
```

### Testing and Quality
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/path/to/specific_test.dart

# Run tests with coverage
flutter test --coverage

# Analyze code (uses very_good_analysis rules)
flutter analyze

# Check for unused dependencies
flutter pub deps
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
  - Riverpod providers for state management and code generation
  - Customer notes system with real-time updates and timestamped entries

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

### Core Features

#### Customer Notes System
- **Real-time Note Management**: CustomerNotesPage with instant CRUD operations
- **Timestamp Display**: Dual time format (HH:mm and relative "2h ago")
- **Offline-First Architecture**: Works without internet, syncs when available
- **CustomerNoteEntity**: Type ID 7, includes formatted/relative time methods

#### Dynamic Settings
- **Duration Service**: Customizable duration options stored in SharedPreferences
- **Platform Service**: Platform-specific utilities and configurations  
- **Environment Configuration**: Runtime environment variable loading with fallbacks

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

- `lib/main.dart`: App initialization, Hive adapter registration, route configuration with detailed logging
- `lib/core/services/`: External service integrations (Supabase, OneSignal, Hive, Duration, Platform)
- `lib/domain/entities/`: Core business entities with Hive type adapters (type IDs 3-7)
- `lib/presentation/pages/customers/customer_notes_page.dart`: Complete notes management UI
- `build_with_env.bat`: Windows build script with pre-configured environment variables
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

## Critical Implementation Paths

### Entity-First Development
1. All business logic starts with domain entities in `lib/domain/entities/`
2. Entities use Hive type adapters auto-generated from entity annotations
3. **Entity changes require build_runner execution**: `flutter packages pub run build_runner build`
4. **Type IDs are pre-assigned (3-7 range)** - do not modify existing IDs

### Known Project Characteristics

#### Hive Type ID Assignments
- Pre-assigned type IDs in range 3-7 for entity adapters
- **CustomerNoteEntity**: Type ID 7, fully implemented with generated `.g.dart` file
- **AccountType/AccountStatus/RecordType**: Enum adapters registered in main.dart
- **Critical**: Never modify existing type IDs as this breaks local storage

#### Environment Configuration Pattern
- External service keys loaded via `String.fromEnvironment()` with fallback defaults
- **Default values provided in AppConstants** for development/testing
- Production builds should override with proper environment variables

#### Dependency Management Strategy  
- Uses `any` versions in pubspec.yaml for development flexibility
- Core stack: flutter_riverpod, supabase_flutter, hive, go_router
- Code generation dependencies: build_runner, riverpod_generator, hive_generator

### Development Workflow Critical Points

#### When Making Entity Changes
1. Modify entity files in `lib/domain/entities/`
2. **Always regenerate code**: `flutter packages pub run build_runner build`
3. Verify `.g.dart` files are properly generated
4. **Use `--delete-conflicting-outputs`** if build conflicts occur

#### Build Strategy  
1. Start with `flutter pub get` to fetch dependencies
2. Run code generation to update generated files
3. Use `build_with_env.bat` for development builds with environment variables
4. Verify environment variables before building for external services

#### Error Resolution Priority
1. Check generated `.g.dart` files first
2. Verify Hive type adapters are registered in main.dart
3. Confirm environment variables are properly set
4. Review dependency conflicts in pubspec.lock

## Project-Specific Patterns

### Customer Notes Workflow
1. **Route Navigation**: Use `extra` parameter to pass CustomerEntity to CustomerNotesPage
2. **Provider Pattern**: Each customer has its own `customerNotesNotifierProvider(customerId)`
3. **Time Display**: Notes show both `formattedTime` (HH:mm) and `relativeTime` (2h ago)
4. **Error Handling**: Uses ErrorHandler.showSuccess/showError for consistent UX

### Service Integration
- **Duration Service**: Manages customizable duration options via SharedPreferences
- **Platform Service**: Handles platform-specific operations and configurations
- **Comprehensive Logging**: Detailed debug logging with emoji prefixes (🚦 [NAV], ✅ [BOOT])

### Navigation Patterns
- **GoRouter State Passing**: Complex data passed via `state.extra` as typed objects or Maps
- **Route Guards**: Authentication handled via AuthWrapper in root route
- **Route Logging**: All navigation events logged with _RouteLogger observer

## Troubleshooting Guide

### Common Issues
1. **Build Runner Conflicts**: Use `--delete-conflicting-outputs` flag
2. **Missing Adapters**: Check main.dart for proper Hive adapter registration
3. **Environment Variables**: Use build_with_env.bat for Windows development
4. **Async Provider Errors**: Ensure CustomerNoteEntity type ID 7 is registered

### Debug Commands
```bash
# Clean and regenerate everything
flutter clean && flutter pub get && flutter packages pub run build_runner build --delete-conflicting-outputs

# Check Hive box contents
flutter run --debug  # Look for [BOOT] logs in console

# Verify environment variables
echo %SUPABASE_URL%  # Windows
```

## Common Pitfalls to Avoid

- **Never modify generated `.g.dart` files directly**
- **Never change Hive type IDs once assigned** (breaks existing local data)
- **Always run code generation after entity changes** (prevents runtime errors)
- **Verify environment variables before building** for external service integration
- **Don't skip dependency installation** (`flutter pub get`) before code generation
- **Never commit build_with_env.bat** (contains actual API keys)