// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$platformLocalDatasourceHash() =>
    r'87603d384866ce72055648b2cbd356357d902a7f';

/// Provider for platform local datasource
///
/// Copied from [platformLocalDatasource].
@ProviderFor(platformLocalDatasource)
final platformLocalDatasourceProvider =
    AutoDisposeProvider<PlatformLocalDatasource>.internal(
  platformLocalDatasource,
  name: r'platformLocalDatasourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$platformLocalDatasourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef PlatformLocalDatasourceRef
    = AutoDisposeProviderRef<PlatformLocalDatasource>;
String _$platformRemoteDatasourceHash() =>
    r'd8030fc6e3bc133fa116b72c9823286a2db7f593';

/// Provider for platform remote datasource
///
/// Copied from [platformRemoteDatasource].
@ProviderFor(platformRemoteDatasource)
final platformRemoteDatasourceProvider =
    AutoDisposeProvider<PlatformRemoteDatasource>.internal(
  platformRemoteDatasource,
  name: r'platformRemoteDatasourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$platformRemoteDatasourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef PlatformRemoteDatasourceRef
    = AutoDisposeProviderRef<PlatformRemoteDatasource>;
String _$platformRepositoryHash() =>
    r'23652af438a412bce664a72f56970b1b4ccd06e4';

/// Provider for platform repository
///
/// Copied from [platformRepository].
@ProviderFor(platformRepository)
final platformRepositoryProvider =
    AutoDisposeProvider<PlatformRepository>.internal(
  platformRepository,
  name: r'platformRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$platformRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef PlatformRepositoryRef = AutoDisposeProviderRef<PlatformRepository>;
String _$platformsLoadingHash() => r'986aa5545917e8cc234fc37eeea0f020a630224e';

/// Provider for checking if platforms are loading
///
/// Copied from [platformsLoading].
@ProviderFor(platformsLoading)
final platformsLoadingProvider = AutoDisposeProvider<bool>.internal(
  platformsLoading,
  name: r'platformsLoadingProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$platformsLoadingHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef PlatformsLoadingRef = AutoDisposeProviderRef<bool>;
String _$hasPlatformsHash() => r'66b3aee0985f3453da819e9588570b934f551547';

/// Provider for checking if there are any platforms
///
/// Copied from [hasPlatforms].
@ProviderFor(hasPlatforms)
final hasPlatformsProvider = AutoDisposeProvider<bool>.internal(
  hasPlatforms,
  name: r'hasPlatformsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$hasPlatformsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef HasPlatformsRef = AutoDisposeProviderRef<bool>;
String _$platformStreamHash() => r'81fdd32796142d5bd500b083eb81c8963aaf42eb';

/// Provider for getting platforms as a stream (for real-time updates)
///
/// Copied from [platformStream].
@ProviderFor(platformStream)
final platformStreamProvider =
    AutoDisposeStreamProvider<List<PlatformEntity>>.internal(
  platformStream,
  name: r'platformStreamProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$platformStreamHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef PlatformStreamRef = AutoDisposeStreamProviderRef<List<PlatformEntity>>;
String _$platformNotifierHash() => r'ac859480d6d52cc698ee48acc2b419e3c794d0a0';

/// Provider for platform list with loading state
///
/// Copied from [PlatformNotifier].
@ProviderFor(PlatformNotifier)
final platformNotifierProvider = AutoDisposeAsyncNotifierProvider<
    PlatformNotifier, List<PlatformEntity>>.internal(
  PlatformNotifier.new,
  name: r'platformNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$platformNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$PlatformNotifier = AutoDisposeAsyncNotifier<List<PlatformEntity>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
