import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// Returns true when running inside `flutter test`.
bool get isFlutterTestEnv {
  if (const bool.fromEnvironment('FLUTTER_TEST')) {
    return true;
  }
  if (kIsWeb) {
    return false;
  }
  try {
    return Platform.environment.containsKey('FLUTTER_TEST');
  } on Object {
    return false;
  }
}
