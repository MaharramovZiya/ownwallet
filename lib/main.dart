import 'package:flutter/material.dart';
import 'package:ownwallet/app.dart';
import 'package:ownwallet/core/utils/hive_initializer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await HiveInitializer.init();

  runApp(OwnWalletApp(storageService: storage));
}
