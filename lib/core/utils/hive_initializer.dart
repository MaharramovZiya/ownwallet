import 'package:hive_flutter/hive_flutter.dart';
import 'package:ownwallet/core/constants/app_constants.dart';

/// Initializes Hive local storage and opens the application boxes.
abstract final class HiveInitializer {
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();

    await Future.wait(<Future<Box<dynamic>>>[
      Hive.openBox<dynamic>(AppConstants.settingsBox),
      Hive.openBox<dynamic>(AppConstants.transactionsBox),
      Hive.openBox<dynamic>(AppConstants.subscriptionsBox),
    ]);

    _initialized = true;
  }
}
