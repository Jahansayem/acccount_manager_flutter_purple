// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_note_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$customerNoteLocalDataSourceHash() =>
    r'222d53030bc7e08a79c884aed443dec5cdc20162';

/// Provider for customer note local data source
///
/// Copied from [customerNoteLocalDataSource].
@ProviderFor(customerNoteLocalDataSource)
final customerNoteLocalDataSourceProvider =
    AutoDisposeProvider<CustomerNoteLocalDataSource>.internal(
  customerNoteLocalDataSource,
  name: r'customerNoteLocalDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$customerNoteLocalDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef CustomerNoteLocalDataSourceRef
    = AutoDisposeProviderRef<CustomerNoteLocalDataSource>;
String _$customerNoteRemoteDataSourceHash() =>
    r'0eef60d898789a9c8466e9266d3f580549d357c5';

/// Provider for customer note remote data source
///
/// Copied from [customerNoteRemoteDataSource].
@ProviderFor(customerNoteRemoteDataSource)
final customerNoteRemoteDataSourceProvider =
    AutoDisposeProvider<CustomerNoteRemoteDataSource>.internal(
  customerNoteRemoteDataSource,
  name: r'customerNoteRemoteDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$customerNoteRemoteDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef CustomerNoteRemoteDataSourceRef
    = AutoDisposeProviderRef<CustomerNoteRemoteDataSource>;
String _$customerNoteRepositoryHash() =>
    r'65aa6d73620a103de6b54e7615692dc491e21369';

/// Provider for customer note repository
///
/// Copied from [customerNoteRepository].
@ProviderFor(customerNoteRepository)
final customerNoteRepositoryProvider =
    AutoDisposeProvider<CustomerNoteRepository>.internal(
  customerNoteRepository,
  name: r'customerNoteRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$customerNoteRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef CustomerNoteRepositoryRef
    = AutoDisposeProviderRef<CustomerNoteRepository>;
String _$customerNotesNotifierHash() =>
    r'18e49ae8e2283896d6961a6451cb5e16dac851c2';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$CustomerNotesNotifier
    extends BuildlessAutoDisposeAsyncNotifier<List<CustomerNoteEntity>> {
  late final String customerId;

  FutureOr<List<CustomerNoteEntity>> build(
    String customerId,
  );
}

/// Provider for customer notes by customer ID
///
/// Copied from [CustomerNotesNotifier].
@ProviderFor(CustomerNotesNotifier)
const customerNotesNotifierProvider = CustomerNotesNotifierFamily();

/// Provider for customer notes by customer ID
///
/// Copied from [CustomerNotesNotifier].
class CustomerNotesNotifierFamily
    extends Family<AsyncValue<List<CustomerNoteEntity>>> {
  /// Provider for customer notes by customer ID
  ///
  /// Copied from [CustomerNotesNotifier].
  const CustomerNotesNotifierFamily();

  /// Provider for customer notes by customer ID
  ///
  /// Copied from [CustomerNotesNotifier].
  CustomerNotesNotifierProvider call(
    String customerId,
  ) {
    return CustomerNotesNotifierProvider(
      customerId,
    );
  }

  @override
  CustomerNotesNotifierProvider getProviderOverride(
    covariant CustomerNotesNotifierProvider provider,
  ) {
    return call(
      provider.customerId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'customerNotesNotifierProvider';
}

/// Provider for customer notes by customer ID
///
/// Copied from [CustomerNotesNotifier].
class CustomerNotesNotifierProvider
    extends AutoDisposeAsyncNotifierProviderImpl<CustomerNotesNotifier,
        List<CustomerNoteEntity>> {
  /// Provider for customer notes by customer ID
  ///
  /// Copied from [CustomerNotesNotifier].
  CustomerNotesNotifierProvider(
    String customerId,
  ) : this._internal(
          () => CustomerNotesNotifier()..customerId = customerId,
          from: customerNotesNotifierProvider,
          name: r'customerNotesNotifierProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$customerNotesNotifierHash,
          dependencies: CustomerNotesNotifierFamily._dependencies,
          allTransitiveDependencies:
              CustomerNotesNotifierFamily._allTransitiveDependencies,
          customerId: customerId,
        );

  CustomerNotesNotifierProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.customerId,
  }) : super.internal();

  final String customerId;

  @override
  FutureOr<List<CustomerNoteEntity>> runNotifierBuild(
    covariant CustomerNotesNotifier notifier,
  ) {
    return notifier.build(
      customerId,
    );
  }

  @override
  Override overrideWith(CustomerNotesNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: CustomerNotesNotifierProvider._internal(
        () => create()..customerId = customerId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        customerId: customerId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<CustomerNotesNotifier,
      List<CustomerNoteEntity>> createElement() {
    return _CustomerNotesNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CustomerNotesNotifierProvider &&
        other.customerId == customerId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, customerId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin CustomerNotesNotifierRef
    on AutoDisposeAsyncNotifierProviderRef<List<CustomerNoteEntity>> {
  /// The parameter `customerId` of this provider.
  String get customerId;
}

class _CustomerNotesNotifierProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<CustomerNotesNotifier,
        List<CustomerNoteEntity>> with CustomerNotesNotifierRef {
  _CustomerNotesNotifierProviderElement(super.provider);

  @override
  String get customerId => (origin as CustomerNotesNotifierProvider).customerId;
}

String _$customerNotesCountNotifierHash() =>
    r'c5d9ad1ff599f0e05e834b7122d24ba6fb6f910b';

abstract class _$CustomerNotesCountNotifier
    extends BuildlessAutoDisposeAsyncNotifier<int> {
  late final String customerId;

  FutureOr<int> build(
    String customerId,
  );
}

/// Provider for notes count by customer ID
///
/// Copied from [CustomerNotesCountNotifier].
@ProviderFor(CustomerNotesCountNotifier)
const customerNotesCountNotifierProvider = CustomerNotesCountNotifierFamily();

/// Provider for notes count by customer ID
///
/// Copied from [CustomerNotesCountNotifier].
class CustomerNotesCountNotifierFamily extends Family<AsyncValue<int>> {
  /// Provider for notes count by customer ID
  ///
  /// Copied from [CustomerNotesCountNotifier].
  const CustomerNotesCountNotifierFamily();

  /// Provider for notes count by customer ID
  ///
  /// Copied from [CustomerNotesCountNotifier].
  CustomerNotesCountNotifierProvider call(
    String customerId,
  ) {
    return CustomerNotesCountNotifierProvider(
      customerId,
    );
  }

  @override
  CustomerNotesCountNotifierProvider getProviderOverride(
    covariant CustomerNotesCountNotifierProvider provider,
  ) {
    return call(
      provider.customerId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'customerNotesCountNotifierProvider';
}

/// Provider for notes count by customer ID
///
/// Copied from [CustomerNotesCountNotifier].
class CustomerNotesCountNotifierProvider
    extends AutoDisposeAsyncNotifierProviderImpl<CustomerNotesCountNotifier,
        int> {
  /// Provider for notes count by customer ID
  ///
  /// Copied from [CustomerNotesCountNotifier].
  CustomerNotesCountNotifierProvider(
    String customerId,
  ) : this._internal(
          () => CustomerNotesCountNotifier()..customerId = customerId,
          from: customerNotesCountNotifierProvider,
          name: r'customerNotesCountNotifierProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$customerNotesCountNotifierHash,
          dependencies: CustomerNotesCountNotifierFamily._dependencies,
          allTransitiveDependencies:
              CustomerNotesCountNotifierFamily._allTransitiveDependencies,
          customerId: customerId,
        );

  CustomerNotesCountNotifierProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.customerId,
  }) : super.internal();

  final String customerId;

  @override
  FutureOr<int> runNotifierBuild(
    covariant CustomerNotesCountNotifier notifier,
  ) {
    return notifier.build(
      customerId,
    );
  }

  @override
  Override overrideWith(CustomerNotesCountNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: CustomerNotesCountNotifierProvider._internal(
        () => create()..customerId = customerId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        customerId: customerId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<CustomerNotesCountNotifier, int>
      createElement() {
    return _CustomerNotesCountNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CustomerNotesCountNotifierProvider &&
        other.customerId == customerId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, customerId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin CustomerNotesCountNotifierRef
    on AutoDisposeAsyncNotifierProviderRef<int> {
  /// The parameter `customerId` of this provider.
  String get customerId;
}

class _CustomerNotesCountNotifierProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<CustomerNotesCountNotifier,
        int> with CustomerNotesCountNotifierRef {
  _CustomerNotesCountNotifierProviderElement(super.provider);

  @override
  String get customerId =>
      (origin as CustomerNotesCountNotifierProvider).customerId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
