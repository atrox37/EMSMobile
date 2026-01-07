// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'station_providers.dart';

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
String _$stationDetailHash() => r'd96aae30c3ccd2e020a94df2def1e4c6badadad1';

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

/// 电站详情状态通知器（family Provider）
///
/// Copied from [stationDetail].
@ProviderFor(stationDetail)
const stationDetailProvider = StationDetailFamily();

/// 电站详情状态通知器（family Provider）
///
/// Copied from [stationDetail].
class StationDetailFamily extends Family<AsyncValue<Station>> {
  /// 电站详情状态通知器（family Provider）
  ///
  /// Copied from [stationDetail].
  const StationDetailFamily();

  /// 电站详情状态通知器（family Provider）
  ///
  /// Copied from [stationDetail].
  StationDetailProvider call(String id) {
    return StationDetailProvider(id);
  }

  @override
  StationDetailProvider getProviderOverride(
    covariant StationDetailProvider provider,
  ) {
    return call(provider.id);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'stationDetailProvider';
}

/// 电站详情状态通知器（family Provider）
///
/// Copied from [stationDetail].
class StationDetailProvider extends AutoDisposeFutureProvider<Station> {
  /// 电站详情状态通知器（family Provider）
  ///
  /// Copied from [stationDetail].
  StationDetailProvider(String id)
    : this._internal(
        (ref) => stationDetail(ref as StationDetailRef, id),
        from: stationDetailProvider,
        name: r'stationDetailProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$stationDetailHash,
        dependencies: StationDetailFamily._dependencies,
        allTransitiveDependencies:
            StationDetailFamily._allTransitiveDependencies,
        id: id,
      );

  StationDetailProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.id,
  }) : super.internal();

  final String id;

  @override
  Override overrideWith(
    FutureOr<Station> Function(StationDetailRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: StationDetailProvider._internal(
        (ref) => create(ref as StationDetailRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        id: id,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<Station> createElement() {
    return _StationDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is StationDetailProvider && other.id == id;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, id.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin StationDetailRef on AutoDisposeFutureProviderRef<Station> {
  /// The parameter `id` of this provider.
  String get id;
}

class _StationDetailProviderElement
    extends AutoDisposeFutureProviderElement<Station>
    with StationDetailRef {
  _StationDetailProviderElement(super.provider);

  @override
  String get id => (origin as StationDetailProvider).id;
}

String _$stationListNotifierHash() =>
    r'38c3b89009fe0355cf2d4c907d62f12bbde1f69e';

/// 电站列表状态通知器
///
/// Copied from [StationListNotifier].
@ProviderFor(StationListNotifier)
final stationListNotifierProvider =
    AutoDisposeAsyncNotifierProvider<
      StationListNotifier,
      List<Station>
    >.internal(
      StationListNotifier.new,
      name: r'stationListNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$stationListNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$StationListNotifier = AutoDisposeAsyncNotifier<List<Station>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
