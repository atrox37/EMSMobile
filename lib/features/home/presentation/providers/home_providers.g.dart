// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$dioClientHash() => r'a6442121957933511b3106ed72069e41424febfd';

/// 提供 Dio 客户端实例
///
/// Copied from [dioClient].
@ProviderFor(dioClient)
final dioClientProvider = AutoDisposeProvider<DioClient>.internal(
  dioClient,
  name: r'dioClientProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dioClientHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DioClientRef = AutoDisposeProviderRef<DioClient>;
String _$stationServiceHash() => r'9f431e0250122eeeb166dccf9fb144b0067a01cf';

/// 提供电站服务实例
///
/// Copied from [stationService].
@ProviderFor(stationService)
final stationServiceProvider = AutoDisposeProvider<StationService>.internal(
  stationService,
  name: r'stationServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$stationServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef StationServiceRef = AutoDisposeProviderRef<StationService>;
String _$homeServiceHash() => r'56c6f00676bd2dd12ee52afcd04d12cfe7c2ea02';

/// 提供首页服务实例
///
/// Copied from [homeService].
@ProviderFor(homeService)
final homeServiceProvider = AutoDisposeProvider<HomeService>.internal(
  homeService,
  name: r'homeServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$homeServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef HomeServiceRef = AutoDisposeProviderRef<HomeService>;
String _$homeStatsNotifierHash() => r'14119c7565cd2158c33752ec9683d88aa6282c9d';

/// 首页统计数据通知器
///
/// Copied from [HomeStatsNotifier].
@ProviderFor(HomeStatsNotifier)
final homeStatsNotifierProvider =
    AutoDisposeAsyncNotifierProvider<HomeStatsNotifier, HomeStats>.internal(
      HomeStatsNotifier.new,
      name: r'homeStatsNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$homeStatsNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$HomeStatsNotifier = AutoDisposeAsyncNotifier<HomeStats>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
