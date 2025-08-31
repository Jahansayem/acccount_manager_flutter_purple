# System Patterns: Account Manager

## Architecture Overview
The Account Manager follows a **Clean Architecture** pattern with clear separation of concerns:

```
Presentation Layer (UI/Widgets)
    ↓
Domain Layer (Business Logic)
    ↓
Data Layer (Repositories/DataSources)
```

## Key Technical Decisions

### 1. State Management: Riverpod
- **Choice**: Flutter Riverpod with code generation
- **Rationale**: Type-safe, testable, and excellent for dependency injection
- **Implementation**: Providers for business logic, UI state, and data management
- **Pattern**: Repository pattern with async providers

### 2. Data Architecture: Hybrid Storage
- **Remote**: Supabase (PostgreSQL) for cloud sync and backup
- **Local**: Hive for offline capability and fast access
- **Sync Strategy**: Local-first with cloud synchronization
- **Conflict Resolution**: Last-write-wins with timestamp comparison

### 3. Navigation: GoRouter
- **Choice**: Declarative routing with GoRouter
- **Benefits**: Type-safe navigation, deep linking support
- **Structure**: Route-based navigation with state passing via `extra` parameter

## Design Patterns in Use

### 1. Repository Pattern
```dart
abstract class AccountRepository {
  Future<List<AccountEntity>> getAccounts();
  Future<void> createAccount(AccountEntity account);
  // ... other methods
}

class AccountRepositoryImpl implements AccountRepository {
  final AccountRemoteDataSource remoteDataSource;
  final AccountLocalDataSource localDataSource;
  // Implementation with local-first strategy
}
```

### 2. Entity-Model Separation
- **Entities**: Pure business objects in domain layer
- **Models**: Data transfer objects with JSON serialization
- **Mappers**: Convert between entities and models

### 3. Use Case Pattern
- Each business operation has dedicated use case class
- Encapsulates business logic and validation
- Called from presentation layer via providers

### 4. Provider Pattern (Riverpod)
- **Repository Providers**: Singleton instances of repositories
- **Use Case Providers**: Business logic providers
- **State Providers**: UI state management
- **Future Providers**: Async data fetching

## Component Relationships

### Data Flow
```
UI Widget → Provider → Use Case → Repository → DataSource
    ↑                                            ↓
    ←←←←← State Updates ←←←←← Data Response ←←←←←←
```

### Key Components

#### 1. Entities (Domain Layer)
- `AccountEntity`: Business account representation
- `CustomerEntity`: Customer subscription data
- `ExpenseEntity`: Financial expense records
- `PlatformEntity`: Service platform definitions
- `UserEntity`: User profile information

#### 2. Use Cases (Domain Layer)
- Account management: Create, update, delete accounts
- Customer operations: Add, modify, track customers
- Financial tracking: Record expenses, generate reports
- Notification handling: Send reminders, track status

#### 3. Repositories (Data Layer)
- Abstract interfaces in domain layer
- Concrete implementations in data layer
- Handle local-remote data synchronization

#### 4. Data Sources (Data Layer)
- **Remote**: Supabase client implementations
- **Local**: Hive box operations
- **Sync**: Background synchronization logic

## Architectural Benefits

### 1. Testability
- Clear separation enables unit testing
- Mock repositories for isolated testing
- Use cases testable without UI dependencies

### 2. Maintainability
- Single responsibility principle
- Dependency inversion for flexibility
- Clean interfaces between layers

### 3. Scalability
- Easy to add new features
- Modular component structure
- Pluggable data sources

### 4. Offline-First
- Local storage ensures app functionality
- Background sync when network available
- Conflict resolution for data consistency

## Code Generation Strategy
- **Hive**: Type adapters for local storage
- **Riverpod**: Provider code generation
- **JSON**: Serialization for API communication
- **Build Runner**: Automated code generation pipeline

## Error Handling Patterns
- Result pattern for operation outcomes
- Exception handling at repository level
- User-friendly error messages in UI
- Graceful degradation for network issues

## Performance Optimizations
- Lazy loading for large datasets
- Efficient Hive queries with indexing
- Image caching for platform icons
- Pagination for customer lists
- Background sync to avoid UI blocking




