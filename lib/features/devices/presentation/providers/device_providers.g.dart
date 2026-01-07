// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_providers.dart';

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
String _$deviceServiceHash() => r'a985c331d5d38152b63213fb9534c204f354a2fd';

/// 提供设备服务实例
///
/// Copied from [deviceService].
@ProviderFor(deviceService)
final deviceServiceProvider = AutoDisposeProvider<DeviceService>.internal(
  deviceService,
  name: r'deviceServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$deviceServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DeviceServiceRef = AutoDisposeProviderRef<DeviceService>;
String _$deviceDetailHash() => r'67a1fa7e7c1b4eef2e9eff4a1b57a4c3d1724ed4';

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

/// 设备详情状态通知器（family Provider）
///
/// Copied from [deviceDetail].
@ProviderFor(deviceDetail)
const deviceDetailProvider = DeviceDetailFamily();

/// 设备详情状态通知器（family Provider）
///
/// Copied from [deviceDetail].
class DeviceDetailFamily extends Family<AsyncValue<Device>> {
  /// 设备详情状态通知器（family Provider）
  ///
  /// Copied from [deviceDetail].
  const DeviceDetailFamily();

  /// 设备详情状态通知器（family Provider）
  ///
  /// Copied from [deviceDetail].
  DeviceDetailProvider call(String id) {
    return DeviceDetailProvider(id);
  }

  @override
  DeviceDetailProvider getProviderOverride(
    covariant DeviceDetailProvider provider,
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
  String? get name => r'deviceDetailProvider';
}

/// 设备详情状态通知器（family Provider）
///
/// Copied from [deviceDetail].
class DeviceDetailProvider extends AutoDisposeFutureProvider<Device> {
  /// 设备详情状态通知器（family Provider）
  ///
  /// Copied from [deviceDetail].
  DeviceDetailProvider(String id)
    : this._internal(
        (ref) => deviceDetail(ref as DeviceDetailRef, id),
        from: deviceDetailProvider,
        name: r'deviceDetailProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$deviceDetailHash,
        dependencies: DeviceDetailFamily._dependencies,
        allTransitiveDependencies:
            DeviceDetailFamily._allTransitiveDependencies,
        id: id,
      );

  DeviceDetailProvider._internal(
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
    FutureOr<Device> Function(DeviceDetailRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: DeviceDetailProvider._internal(
        (ref) => create(ref as DeviceDetailRef),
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
  AutoDisposeFutureProviderElement<Device> createElement() {
    return _DeviceDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceDetailProvider && other.id == id;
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
mixin DeviceDetailRef on AutoDisposeFutureProviderRef<Device> {
  /// The parameter `id` of this provider.
  String get id;
}

class _DeviceDetailProviderElement
    extends AutoDisposeFutureProviderElement<Device>
    with DeviceDetailRef {
  _DeviceDetailProviderElement(super.provider);

  @override
  String get id => (origin as DeviceDetailProvider).id;
}

String _$deviceListNotifierHash() =>
    r'c9ff171ee1de3ecf4e5a3b8c813ae377daa878ee';

/// 设备列表状态通知器
///
/// Copied from [DeviceListNotifier].
@ProviderFor(DeviceListNotifier)
final deviceListNotifierProvider =
    AutoDisposeAsyncNotifierProvider<DeviceListNotifier, List<Device>>.internal(
      DeviceListNotifier.new,
      name: r'deviceListNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$deviceListNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$DeviceListNotifier = AutoDisposeAsyncNotifier<List<Device>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
