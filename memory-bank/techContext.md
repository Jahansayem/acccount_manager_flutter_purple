# Technical Context: Account Manager

## Technology Stack

### Frontend Framework
- **Flutter SDK**: Cross-platform mobile development
- **Dart Language**: Version >=3.1.0 <4.0.0
- **Target Platforms**: Android, iOS, Web, Desktop (Linux, macOS, Windows)

### State Management & Architecture
- **flutter_riverpod**: Reactive state management
- **riverpod_annotation**: Code generation for providers
- **riverpod_generator**: Build-time provider generation

### Backend & Cloud Services
- **Supabase**: Backend-as-a-Service
  - PostgreSQL database
  - Real-time subscriptions
  - Authentication service
  - Row Level Security (RLS)

### Local Storage & Caching
- **Hive**: Fast, lightweight NoSQL database
- **hive_flutter**: Flutter integration
- **hive_generator**: Type adapter generation
- **path_provider**: File system access
- **shared_preferences**: Simple key-value storage

### Navigation & Routing
- **go_router**: Declarative routing
- **Deep linking**: Support for URL-based navigation
- **Route guards**: Authentication-based access control

### UI & User Experience
- **Material Design**: Flutter's built-in design system
- **flutter_native_splash**: Custom splash screen
- **Responsive Design**: Adaptive layouts for different screen sizes

### Charts & Data Visualization
- **fl_chart**: Lightweight charting library
- **syncfusion_flutter_charts**: Advanced charting capabilities
- **Interactive Charts**: Touch gestures and animations

### Notifications
- **onesignal_flutter**: Push notification service
- **Background Processing**: Scheduled notifications
- **Rich Notifications**: Custom actions and content

### Utilities & Helpers
- **intl**: Internationalization and date formatting
- **uuid**: Unique identifier generation
- **json_annotation**: JSON serialization annotations
- **json_serializable**: JSON code generation

### Development Tools
- **build_runner**: Code generation orchestrator
- **flutter_lints**: Official linting rules
- **very_good_analysis**: Enhanced static analysis
- **analyzer**: Dart static analysis

### Testing Framework
- **flutter_test**: Widget and unit testing
- **mockito**: Mock object generation for testing
- **Integration Tests**: End-to-end testing capabilities

## Development Setup

### Prerequisites
- Flutter SDK 3.1.0 or higher
- Dart SDK (included with Flutter)
- Android Studio / VS Code with Flutter extensions
- Git for version control

### Environment Configuration
Required environment variables:
```
SUPABASE_URL=your_supabase_project_url
SUPABASE_ANON_KEY=your_supabase_anon_key
ONESIGNAL_APP_ID=your_onesignal_app_id
```

### Build Configuration
- **Android**: Minimum SDK 21, Target SDK 34
- **iOS**: Minimum iOS 11.0
- **Code Generation**: Run `flutter packages pub run build_runner build`

## Technical Constraints

### Performance Requirements
- App launch time: < 3 seconds
- Database queries: < 500ms response time
- UI responsiveness: 60 FPS on target devices
- Memory usage: < 200MB typical operation

### Platform Limitations
- **Android**: Background processing restrictions
- **iOS**: App Store review guidelines
- **Web**: Limited local storage capabilities
- **Desktop**: Platform-specific UI adaptations

### Data Constraints
- **Local Storage**: Hive database size limits
- **Remote Storage**: Supabase row limits and quotas
- **Sync Frequency**: Rate limiting for API calls
- **Offline Duration**: 30-day offline capability target

## Dependencies Management

### Core Dependencies
```yaml
flutter_riverpod: any          # State management
supabase_flutter: any          # Backend services
hive: any                      # Local database
go_router: any                 # Navigation
fl_chart: any                  # Charts
onesignal_flutter: any         # Notifications
```

### Development Dependencies
```yaml
build_runner: any              # Code generation
riverpod_generator: ^2.4.0     # Provider generation
hive_generator: any            # Hive adapters
json_serializable: any         # JSON serialization
flutter_lints: any             # Code quality
```

### Version Management
- Use `any` for flexibility during development
- Lock versions for production releases
- Regular dependency updates for security

## Build & Deployment

### Development Builds
```bash
flutter run                    # Debug mode
flutter run --release          # Release mode
flutter build apk --debug      # Debug APK
```

### Production Builds
```bash
flutter build apk --release    # Android production
flutter build ios --release    # iOS production
flutter build web --release    # Web deployment
```

### Code Generation
```bash
flutter packages pub run build_runner build          # One-time generation
flutter packages pub run build_runner watch         # Watch mode
flutter packages pub run build_runner build --delete-conflicting-outputs  # Clean build
```

## Security Considerations

### Data Protection
- Sensitive data encrypted in Hive storage
- API keys stored in environment variables
- User authentication via Supabase Auth
- Row Level Security (RLS) in database

### Network Security
- HTTPS for all API communications
- Certificate pinning for production
- API rate limiting and abuse prevention
- Secure token storage and refresh

### Platform Security
- Obfuscated builds for production
- ProGuard/R8 for Android code optimization
- iOS keychain for secure storage
- Biometric authentication support




