// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [AboutPage]
class AboutRoute extends PageRouteInfo<void> {
  const AboutRoute({List<PageRouteInfo>? children})
    : super(AboutRoute.name, initialChildren: children);

  static const String name = 'AboutRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AboutPage();
    },
  );
}

/// generated route for
/// [AlarmListPage]
class AlarmListRoute extends PageRouteInfo<AlarmListRouteArgs> {
  AlarmListRoute({
    Key? key,
    String? initialStationId,
    String? initialDeviceId,
    List<PageRouteInfo>? children,
  }) : super(
         AlarmListRoute.name,
         args: AlarmListRouteArgs(
           key: key,
           initialStationId: initialStationId,
           initialDeviceId: initialDeviceId,
         ),
         initialChildren: children,
       );

  static const String name = 'AlarmListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AlarmListRouteArgs>(
        orElse: () => const AlarmListRouteArgs(),
      );
      return AlarmListPage(
        key: args.key,
        initialStationId: args.initialStationId,
        initialDeviceId: args.initialDeviceId,
      );
    },
  );
}

class AlarmListRouteArgs {
  const AlarmListRouteArgs({
    this.key,
    this.initialStationId,
    this.initialDeviceId,
  });

  final Key? key;

  final String? initialStationId;

  final String? initialDeviceId;

  @override
  String toString() {
    return 'AlarmListRouteArgs{key: $key, initialStationId: $initialStationId, initialDeviceId: $initialDeviceId}';
  }
}

/// generated route for
/// [AlarmSearchPage]
class AlarmSearchRoute extends PageRouteInfo<AlarmSearchRouteArgs> {
  AlarmSearchRoute({
    Key? key,
    String? initialQuery,
    List<PageRouteInfo>? children,
  }) : super(
         AlarmSearchRoute.name,
         args: AlarmSearchRouteArgs(key: key, initialQuery: initialQuery),
         initialChildren: children,
       );

  static const String name = 'AlarmSearchRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AlarmSearchRouteArgs>(
        orElse: () => const AlarmSearchRouteArgs(),
      );
      return AlarmSearchPage(key: args.key, initialQuery: args.initialQuery);
    },
  );
}

class AlarmSearchRouteArgs {
  const AlarmSearchRouteArgs({this.key, this.initialQuery});

  final Key? key;

  final String? initialQuery;

  @override
  String toString() {
    return 'AlarmSearchRouteArgs{key: $key, initialQuery: $initialQuery}';
  }
}

/// generated route for
/// [AppSharePage]
class AppShareRoute extends PageRouteInfo<void> {
  const AppShareRoute({List<PageRouteInfo>? children})
    : super(AppShareRoute.name, initialChildren: children);

  static const String name = 'AppShareRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AppSharePage();
    },
  );
}

/// generated route for
/// [ChangePasswordPage]
class ChangePasswordRoute extends PageRouteInfo<void> {
  const ChangePasswordRoute({List<PageRouteInfo>? children})
    : super(ChangePasswordRoute.name, initialChildren: children);

  static const String name = 'ChangePasswordRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ChangePasswordPage();
    },
  );
}

/// generated route for
/// [DeviceDetailPage]
class DeviceDetailRoute extends PageRouteInfo<DeviceDetailRouteArgs> {
  DeviceDetailRoute({
    Key? key,
    required String id,
    List<PageRouteInfo>? children,
  }) : super(
         DeviceDetailRoute.name,
         args: DeviceDetailRouteArgs(key: key, id: id),
         rawPathParams: {'id': id},
         initialChildren: children,
       );

  static const String name = 'DeviceDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<DeviceDetailRouteArgs>(
        orElse: () => DeviceDetailRouteArgs(id: pathParams.getString('id')),
      );
      return DeviceDetailPage(key: args.key, id: args.id);
    },
  );
}

class DeviceDetailRouteArgs {
  const DeviceDetailRouteArgs({this.key, required this.id});

  final Key? key;

  final String id;

  @override
  String toString() {
    return 'DeviceDetailRouteArgs{key: $key, id: $id}';
  }
}

/// generated route for
/// [DeviceListPage]
class DeviceListRoute extends PageRouteInfo<void> {
  const DeviceListRoute({List<PageRouteInfo>? children})
    : super(DeviceListRoute.name, initialChildren: children);

  static const String name = 'DeviceListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const DeviceListPage();
    },
  );
}

/// generated route for
/// [HomePage]
class HomeRoute extends PageRouteInfo<void> {
  const HomeRoute({List<PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const HomePage();
    },
  );
}

/// generated route for
/// [HomeTabPage]
class HomeTabRoute extends PageRouteInfo<void> {
  const HomeTabRoute({List<PageRouteInfo>? children})
    : super(HomeTabRoute.name, initialChildren: children);

  static const String name = 'HomeTabRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const HomeTabPage();
    },
  );
}

/// generated route for
/// [LoginPage]
class LoginRoute extends PageRouteInfo<void> {
  const LoginRoute({List<PageRouteInfo>? children})
    : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const LoginPage();
    },
  );
}

/// generated route for
/// [PrivacyPolicyPage]
class PrivacyPolicyRoute extends PageRouteInfo<void> {
  const PrivacyPolicyRoute({List<PageRouteInfo>? children})
    : super(PrivacyPolicyRoute.name, initialChildren: children);

  static const String name = 'PrivacyPolicyRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const PrivacyPolicyPage();
    },
  );
}

/// generated route for
/// [SettingsPage]
class SettingsRoute extends PageRouteInfo<void> {
  const SettingsRoute({List<PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SettingsPage();
    },
  );
}

/// generated route for
/// [StationDetailPage]
class StationDetailRoute extends PageRouteInfo<StationDetailRouteArgs> {
  StationDetailRoute({
    Key? key,
    required String id,
    List<PageRouteInfo>? children,
  }) : super(
         StationDetailRoute.name,
         args: StationDetailRouteArgs(key: key, id: id),
         rawPathParams: {'id': id},
         initialChildren: children,
       );

  static const String name = 'StationDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<StationDetailRouteArgs>(
        orElse: () => StationDetailRouteArgs(id: pathParams.getString('id')),
      );
      return StationDetailPage(key: args.key, id: args.id);
    },
  );
}

class StationDetailRouteArgs {
  const StationDetailRouteArgs({this.key, required this.id});

  final Key? key;

  final String id;

  @override
  String toString() {
    return 'StationDetailRouteArgs{key: $key, id: $id}';
  }
}

/// generated route for
/// [StationListPage]
class StationListRoute extends PageRouteInfo<StationListRouteArgs> {
  StationListRoute({
    Key? key,
    int? initialTabIndex,
    List<PageRouteInfo>? children,
  }) : super(
         StationListRoute.name,
         args: StationListRouteArgs(key: key, initialTabIndex: initialTabIndex),
         initialChildren: children,
       );

  static const String name = 'StationListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<StationListRouteArgs>(
        orElse: () => const StationListRouteArgs(),
      );
      return StationListPage(
        key: args.key,
        initialTabIndex: args.initialTabIndex,
      );
    },
  );
}

class StationListRouteArgs {
  const StationListRouteArgs({this.key, this.initialTabIndex});

  final Key? key;

  final int? initialTabIndex;

  @override
  String toString() {
    return 'StationListRouteArgs{key: $key, initialTabIndex: $initialTabIndex}';
  }
}

/// generated route for
/// [StationSearchPage]
class StationSearchRoute extends PageRouteInfo<StationSearchRouteArgs> {
  StationSearchRoute({
    Key? key,
    String? initialQuery,
    List<PageRouteInfo>? children,
  }) : super(
         StationSearchRoute.name,
         args: StationSearchRouteArgs(key: key, initialQuery: initialQuery),
         initialChildren: children,
       );

  static const String name = 'StationSearchRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<StationSearchRouteArgs>(
        orElse: () => const StationSearchRouteArgs(),
      );
      return StationSearchPage(key: args.key, initialQuery: args.initialQuery);
    },
  );
}

class StationSearchRouteArgs {
  const StationSearchRouteArgs({this.key, this.initialQuery});

  final Key? key;

  final String? initialQuery;

  @override
  String toString() {
    return 'StationSearchRouteArgs{key: $key, initialQuery: $initialQuery}';
  }
}

/// generated route for
/// [TermsPage]
class TermsRoute extends PageRouteInfo<void> {
  const TermsRoute({List<PageRouteInfo>? children})
    : super(TermsRoute.name, initialChildren: children);

  static const String name = 'TermsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TermsPage();
    },
  );
}

/// generated route for
/// [UsageStatementPage]
class UsageStatementRoute extends PageRouteInfo<void> {
  const UsageStatementRoute({List<PageRouteInfo>? children})
    : super(UsageStatementRoute.name, initialChildren: children);

  static const String name = 'UsageStatementRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const UsageStatementPage();
    },
  );
}

/// generated route for
/// [UserDetailPage]
class UserDetailRoute extends PageRouteInfo<void> {
  const UserDetailRoute({List<PageRouteInfo>? children})
    : super(UserDetailRoute.name, initialChildren: children);

  static const String name = 'UserDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const UserDetailPage();
    },
  );
}
