import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import 'package:student_card_mobile/core/logging/app_logger.dart';

class AppRouteObserver extends NavigatorObserver {
  final Logger _log = AppLogger.tagged('ROUTE');

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    final to = _routeName(route);
    final from = _routeName(previousRoute);
    if (from == null) {
      _log.i('GOING TO ROUTE $to');
    } else {
      _log.i('GOING TO ROUTE $to (from $from)');
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    final from = _routeName(route);
    final to = _routeName(previousRoute);
    _log.i('BACK TO ROUTE ${to ?? 'root'} (from ${from ?? 'unknown'})');
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _log.i(
      'REPLACED ROUTE ${_routeName(oldRoute) ?? 'unknown'} → '
      '${_routeName(newRoute) ?? 'unknown'}',
    );
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    _log.d('REMOVED ROUTE ${_routeName(route) ?? 'unknown'}');
  }

  String? _routeName(Route<dynamic>? route) {
    if (route == null) return null;
    final name = route.settings.name;
    if (name != null && name.isNotEmpty) return name;
    if (route is PopupRoute) return 'Dialog/Sheet';
    return route.runtimeType.toString();
  }
}
