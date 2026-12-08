import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ownwallet/app.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/utils/hive_initializer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveInitializer.init();

  final settingsBox = Hive.box<dynamic>(AppConstants.settingsBox);
  runApp(OwnWalletApp(settingsBox: settingsBox));
}
