import 'package:ownwallet/core/storage/local_storage_service.dart';

/// Initializes Hive local storage and exposes the shared [LocalStorageService].
abstract final class HiveInitializer {
  static LocalStorageService? _instance;

  static LocalStorageService get storage {
    final service = _instance;
    if (service == null || !service.isOpen) {
      throw StateError(
        'HiveInitializer.init() must be called before accessing storage.',
      );
    }
    return service;
  }

  static Future<LocalStorageService> init({String? storagePath}) async {
    if (_instance != null && _instance!.isOpen) return _instance!;
    _instance = await LocalStorageService.init(storagePath: storagePath);
    return _instance!;
  }

  static Future<void> reset() async {
    await _instance?.close();
    _instance = null;
  }
}
