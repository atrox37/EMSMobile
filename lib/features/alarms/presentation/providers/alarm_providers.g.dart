// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alarm_providers.dart';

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
String _$alarmServiceHash() => r'68cf3069d6fe0b03afb50c221dd112e33edc933c';

/// 提供告警服务实例
///
/// Copied from [alarmService].
@ProviderFor(alarmService)
final alarmServiceProvider = AutoDisposeProvider<AlarmService>.internal(
  alarmService,
  name: r'alarmServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$alarmServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AlarmServiceRef = AutoDisposeProviderRef<AlarmService>;
String _$alarmListNotifierHash() => r'37a4eda0666f8a5b3cedf47f9e67b212a5cd5a76';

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

abstract class _$AlarmListNotifier
    extends BuildlessAutoDisposeAsyncNotifier<List<Alarm>> {
  late final String? stationId;
  late final String? level;
  late final String? deviceId;
  late final String? keyword;

  FutureOr<List<Alarm>> build({
    String? stationId,
    String? level,
    String? deviceId,
    String? keyword,
  });
}

/// 告警列表状态通知器（带筛选参数）
///
/// Copied from [AlarmListNotifier].
@ProviderFor(AlarmListNotifier)
const alarmListNotifierProvider = AlarmListNotifierFamily();

/// 告警列表状态通知器（带筛选参数）
///
/// Copied from [AlarmListNotifier].
class AlarmListNotifierFamily extends Family<AsyncValue<List<Alarm>>> {
  /// 告警列表状态通知器（带筛选参数）
  ///
  /// Copied from [AlarmListNotifier].
  const AlarmListNotifierFamily();

  /// 告警列表状态通知器（带筛选参数）
  ///
  /// Copied from [AlarmListNotifier].
  AlarmListNotifierProvider call({
    String? stationId,
    String? level,
    String? deviceId,
    String? keyword,
  }) {
    return AlarmListNotifierProvider(
      stationId: stationId,
      level: level,
      deviceId: deviceId,
      keyword: keyword,
    );
  }

  @override
  AlarmListNotifierProvider getProviderOverride(
    covariant AlarmListNotifierProvider provider,
  ) {
    return call(
      stationId: provider.stationId,
      level: provider.level,
      deviceId: provider.deviceId,
      keyword: provider.keyword,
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
  String? get name => r'alarmListNotifierProvider';
}

/// 告警列表状态通知器（带筛选参数）
///
/// Copied from [AlarmListNotifier].
class AlarmListNotifierProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<AlarmListNotifier, List<Alarm>> {
  /// 告警列表状态通知器（带筛选参数）
  ///
  /// Copied from [AlarmListNotifier].
  AlarmListNotifierProvider({
    String? stationId,
    String? level,
    String? deviceId,
    String? keyword,
  }) : this._internal(
         () => AlarmListNotifier()
           ..stationId = stationId
           ..level = level
           ..deviceId = deviceId
           ..keyword = keyword,
         from: alarmListNotifierProvider,
         name: r'alarmListNotifierProvider',
         debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
             ? null
             : _$alarmListNotifierHash,
         dependencies: AlarmListNotifierFamily._dependencies,
         allTransitiveDependencies:
             AlarmListNotifierFamily._allTransitiveDependencies,
         stationId: stationId,
         level: level,
         deviceId: deviceId,
         keyword: keyword,
       );

  AlarmListNotifierProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.stationId,
    required this.level,
    required this.deviceId,
    required this.keyword,
  }) : super.internal();

  final String? stationId;
  final String? level;
  final String? deviceId;
  final String? keyword;

  @override
  FutureOr<List<Alarm>> runNotifierBuild(covariant AlarmListNotifier notifier) {
    return notifier.build(
      stationId: stationId,
      level: level,
      deviceId: deviceId,
      keyword: keyword,
    );
  }

  @override
  Override overrideWith(AlarmListNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: AlarmListNotifierProvider._internal(
        () => create()
          ..stationId = stationId
          ..level = level
          ..deviceId = deviceId
          ..keyword = keyword,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        stationId: stationId,
        level: level,
        deviceId: deviceId,
        keyword: keyword,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<AlarmListNotifier, List<Alarm>>
  createElement() {
    return _AlarmListNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AlarmListNotifierProvider &&
        other.stationId == stationId &&
        other.level == level &&
        other.deviceId == deviceId &&
        other.keyword == keyword;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, stationId.hashCode);
    hash = _SystemHash.combine(hash, level.hashCode);
    hash = _SystemHash.combine(hash, deviceId.hashCode);
    hash = _SystemHash.combine(hash, keyword.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin AlarmListNotifierRef on AutoDisposeAsyncNotifierProviderRef<List<Alarm>> {
  /// The parameter `stationId` of this provider.
  String? get stationId;

  /// The parameter `level` of this provider.
  String? get level;

  /// The parameter `deviceId` of this provider.
  String? get deviceId;

  /// The parameter `keyword` of this provider.
  String? get keyword;
}

class _AlarmListNotifierProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<AlarmListNotifier, List<Alarm>>
    with AlarmListNotifierRef {
  _AlarmListNotifierProviderElement(super.provider);

  @override
  String? get stationId => (origin as AlarmListNotifierProvider).stationId;
  @override
  String? get level => (origin as AlarmListNotifierProvider).level;
  @override
  String? get deviceId => (origin as AlarmListNotifierProvider).deviceId;
  @override
  String? get keyword => (origin as AlarmListNotifierProvider).keyword;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
