import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ownwallet/core/constants/app_constants.dart';

/// Manages the application's [ThemeMode] and persists preference in Hive.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({Box<dynamic>? settingsBox})
      : _settingsBox = settingsBox,
        super(_readSavedThemeMode(settingsBox));

  final Box<dynamic>? _settingsBox;

  static ThemeMode _readSavedThemeMode(Box<dynamic>? box) {
    final stored = box?.get(AppConstants.themeModeKey) as String?;
    return switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _settingsBox?.put(AppConstants.themeModeKey, value);
  }

  Future<void> toggleBrightness(Brightness currentBrightness) async {
    final nextMode = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(nextMode);
  }
}
