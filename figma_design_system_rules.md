# Figma Design System Integration Rules

## Project Overview

**Account Manager** is a Flutter business application built with clean architecture principles, local-first data strategy, and comprehensive state management using Riverpod. This document outlines the design system structure and integration patterns for implementing Figma designs.

## 1. Design System Structure

### 1.1 Token Definitions

**Location**: No centralized design token system currently exists
**Current State**: Hard-coded values throughout components
**Recommendations for Figma Integration**:

```dart
// Recommended token structure (to be created)
class AppTokens {
  // Colors from Figma
  static const Color primaryPurple = Color(0xFF673AB7);
  static const Color primaryPurpleLight = Color(0xFF9575CD);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color onSurfaceGrey = Color(0xFF757575);
  
  // Spacing tokens from Figma
  static const double spacingXS = 4.0;
  static const double spacingSM = 8.0;
  static const double spacingMD = 16.0;
  static const double spacingLG = 24.0;
  static const double spacingXL = 32.0;
  
  // Typography tokens from Figma
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
  );
  
  // Border radius tokens from Figma
  static const double borderRadiusSM = 8.0;
  static const double borderRadiusMD = 16.0;
}
```

**Figma Variable Mapping**:
- Extract design variables using `mcp__figma-dev-mode-mcp-server__get_variable_defs`
- Map Figma variables to Flutter constants
- Place in `lib/core/constants/design_tokens.dart`

### 1.2 Component Library

**Current Architecture**:
- **Location**: `lib/presentation/widgets/`
- **Structure**: Organized by feature domain
- **Pattern**: Stateless widgets with Riverpod ConsumerWidget pattern

```
lib/presentation/widgets/
├── accounts/          # Account-specific components
├── auth/             # Authentication components  
├── common/           # Shared/reusable components
├── customers/        # Customer management components
└── expenses/         # Expense tracking components
```

**Key Patterns**:
```dart
// Standard widget pattern
class AccountCard extends ConsumerWidget {
  const AccountCard({super.key, required this.account});
  
  final AccountEntity account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // Implementation using theme tokens
  }
}
```

## 2. Frameworks & Libraries

### 2.1 Core Flutter Stack
- **UI Framework**: Flutter SDK >=3.1.0
- **State Management**: `flutter_riverpod` with code generation
- **Navigation**: `go_router` for type-safe routing
- **Local Storage**: `hive` with type adapters
- **Backend**: `supabase_flutter` for cloud sync

### 2.2 Chart & Data Visualization
- **Charts**: `fl_chart` v0.68.0 and `syncfusion_flutter_charts`
- **Analytics**: Custom dashboard implementation

### 2.3 Build System
- **Code Generation**: `build_runner` for Riverpod providers and Hive adapters
- **Linting**: `very_good_analysis` for code quality
- **Commands**: 
  ```bash
  flutter packages pub run build_runner build --delete-conflicting-outputs
  flutter packages pub run build_runner watch  # Development mode
  ```

## 3. Styling Approach

### 3.1 Current Theme System
**Location**: `lib/main.dart:265-268`
```dart
theme: ThemeData(
  primarySwatch: Colors.deepPurple,
  visualDensity: VisualDensity.adaptivePlatformDensity,
),
```

**Limitations**: 
- No custom theme extension
- Hard-coded colors in components
- No dark mode support

### 3.2 Component-Level Styling Patterns

**Current Pattern - Gradient Cards**:
```dart
// lib/presentation/widgets/accounts/account_statistics_card.dart:22-32
Container(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(16),
    gradient: LinearGradient(
      colors: [
        Colors.deepPurple,
        Colors.deepPurple.shade300,
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  ),
)
```

**Loading States Pattern**:
```dart
// lib/presentation/widgets/common/loading_widget.dart:44-48
CircularProgressIndicator(
  strokeWidth: size == LoadingSize.small ? 2 : 3,
  valueColor: AlwaysStoppedAnimation<Color>(
    theme.colorScheme.primary,
  ),
),
```

### 3.3 Responsive Design
**Current Approach**: Flutter's adaptive layouts
**Pattern**: Uses `MediaQuery` and `LayoutBuilder` for responsive behavior

## 4. Asset Management

### 4.1 Current Asset Strategy
**Status**: Minimal asset usage
**Icon System**: `cupertino_icons` package + Material Design icons
**Images**: Only app launcher icons in `android/app/src/main/res/mipmap-*/`

### 4.2 Asset Integration for Figma
**Recommended Structure**:
```yaml
# pubspec.yaml additions
flutter:
  assets:
    - assets/images/
    - assets/icons/
    - assets/illustrations/
```

**File Organization**:
```
assets/
├── images/
│   ├── onboarding/
│   ├── dashboard/
│   └── common/
├── icons/
│   ├── nav/
│   ├── actions/
│   └── status/
└── illustrations/
    ├── empty-states/
    └── success/
```

## 5. Icon System Integration

### 5.1 Current Icon Usage
**Primary**: Material Design icons (`Icons.` namespace)
**Pattern**: Icon with container decoration for branded look

```dart
// lib/presentation/pages/accounts/accounts_page.dart:23-34
Container(
  padding: const EdgeInsets.all(6),
  decoration: BoxDecoration(
    color: Colors.white.withOpacity(0.2),
    borderRadius: BorderRadius.circular(8),
  ),
  child: const Icon(
    Icons.account_balance_wallet,
    color: Colors.white,
    size: 20,
  ),
),
```

### 5.2 Figma Icon Integration Strategy
**For Custom Icons from Figma**:
1. Export SVG icons from Figma
2. Convert to Flutter-compatible format using `flutter_svg`
3. Create icon font using `icon_font_generator`
4. Organize in dedicated icon widget wrapper

```dart
// Recommended icon wrapper
class AppIcon extends StatelessWidget {
  const AppIcon(this.iconData, {super.key, this.size, this.color});
  
  final IconData iconData;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      iconData,
      size: size ?? 24,
      color: color ?? Theme.of(context).colorScheme.primary,
    );
  }
}
```

## 6. Project Structure Patterns

### 6.1 Clean Architecture Organization
```
lib/
├── core/                 # Shared utilities, constants, services
│   ├── constants/        # App constants, enums
│   ├── services/         # External service integrations  
│   └── utils/           # Helper utilities
├── data/                # Data layer implementation
│   ├── datasources/     # Local/remote data sources
│   ├── models/          # Data transfer objects
│   └── repositories/    # Repository implementations
├── domain/              # Business logic layer
│   ├── entities/        # Core business objects
│   └── repositories/    # Repository interfaces
└── presentation/        # UI layer
    ├── pages/          # Screen-level widgets
    ├── providers/      # Riverpod state providers
    └── widgets/        # Reusable UI components
```

### 6.2 Feature-Based Widget Organization
**Current Pattern**: Domain-driven widget folders
- `widgets/accounts/` - Account management UI
- `widgets/auth/` - Authentication UI
- `widgets/common/` - Shared components
- `widgets/customers/` - Customer management UI

## 7. Development Workflow for Figma Integration

### 7.1 Code Generation Workflow
**Critical Pattern**: Always regenerate after entity changes
```bash
# After any domain entity modifications
flutter packages pub run build_runner build --delete-conflicting-outputs

# Development with auto-regeneration
flutter packages pub run build_runner watch
```

### 7.2 Component Development Pattern
1. **Extract Design**: Use Figma MCP tools to get component code
2. **Create Entity**: Define data models in `domain/entities/` if needed
3. **Generate Code**: Run build_runner for type adapters
4. **Implement Widget**: Create in appropriate `widgets/` subdirectory
5. **Add Provider**: Create Riverpod provider if state needed
6. **Integrate Route**: Add to GoRouter configuration if page-level

### 7.3 Figma-to-Flutter Integration Steps

**Step 1: Extract Figma Component**
```dart
// Use MCP server to get component code
mcp__figma-dev-mode-mcp-server__get_code(nodeId: "123:456")
```

**Step 2: Adapt to Project Patterns**
```dart
// Convert to ConsumerWidget pattern
class FigmaExtractedComponent extends ConsumerWidget {
  const FigmaExtractedComponent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Adapt extracted code to use:
    // - Theme.of(context) for colors
    // - AppTokens for consistent spacing/sizing
    // - Riverpod providers for state
  }
}
```

**Step 3: Integration Testing**
```bash
# Run lints and tests
flutter analyze
flutter test

# Build verification
flutter build apk --debug
```

## 8. Integration Best Practices

### 8.1 Design Token Mapping
- **Colors**: Map Figma color variables to `AppTokens.colors`
- **Typography**: Extract text styles to `AppTokens.textStyles`
- **Spacing**: Convert Figma spacing to `AppTokens.spacing` constants
- **Components**: Adapt Figma components to Flutter widget patterns

### 8.2 State Management Integration
- **Data Binding**: Connect Figma components to Riverpod providers
- **Form Handling**: Integrate form components with existing validation patterns
- **Navigation**: Use GoRouter for navigation between Figma-designed screens

### 8.3 Asset Optimization
- **Image Compression**: Optimize exported images for mobile
- **SVG Processing**: Convert SVG icons to IconData or flutter_svg widgets
- **Bundle Size**: Monitor asset impact on app size

## 9. Quality Assurance

### 9.1 Code Quality Standards
**Linting**: Uses `very_good_analysis` rules
**Exclusions**: Generated files (`.g.dart`, `.freezed.dart`) excluded from analysis

### 9.2 Architecture Compliance
- **Clean Architecture**: Maintain separation between layers
- **Single Responsibility**: Each widget should have one clear purpose  
- **Dependency Injection**: Use Riverpod providers for dependencies
- **Type Safety**: Leverage Dart's type system and code generation

### 9.3 Testing Strategy
```bash
# Run all tests
flutter test

# Test specific components
flutter test test/widgets/accounts/
```

## 10. Migration Strategy

### 10.1 Incremental Approach
1. **Phase 1**: Create design token system from Figma variables
2. **Phase 2**: Migrate existing components to use design tokens
3. **Phase 3**: Implement new Figma components using established patterns
4. **Phase 4**: Add comprehensive theming and dark mode support

### 10.2 Risk Mitigation
- **Backup Current State**: Git branch before major design changes
- **Component-by-Component**: Migrate one UI area at a time
- **Testing at Each Step**: Verify functionality after each migration
- **Rollback Strategy**: Keep original components until migration verified

This design system documentation provides the foundation for integrating Figma designs into the Account Manager Flutter application while maintaining the existing architecture patterns and code quality standards.