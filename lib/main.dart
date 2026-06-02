import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/constants/app_constants.dart';
import 'injection/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load env variables first — other inits depend on them
  await dotenv.load(fileName: '.env');

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  // Hive local storage
  await Hive.initFlutter();
  await _openHiveBoxes();

  // Supabase backend
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
    realtimeClientOptions: const RealtimeClientOptions(
      logLevel: RealtimeLogLevel.info,
    ),
  );

  // RevenueCat subscriptions
  await _initRevenueCat();

  // Dependency injection container
  await configureDependencies();

  runApp(
    const ProviderScope(
      child: HeavenMemorialApp(),
    ),
  );
}

Future<void> _openHiveBoxes() async {
  await Hive.openBox<dynamic>(AppConstants.journalBox);
  await Hive.openBox<dynamic>(AppConstants.taskBox);
  await Hive.openBox<dynamic>(AppConstants.settingsBox);
  await Hive.openBox<dynamic>(AppConstants.moodBox);
}

Future<void> _initRevenueCat() async {
  try {
    await Purchases.setLogLevel(LogLevel.debug);

    final PurchasesConfiguration configuration;
    if (Platform.isIOS) {
      configuration = PurchasesConfiguration(
        dotenv.env['REVENUECAT_IOS_KEY'] ?? '',
      );
    } else {
      configuration = PurchasesConfiguration(
        dotenv.env['REVENUECAT_ANDROID_KEY'] ?? '',
      );
    }

    await Purchases.configure(configuration);
  } catch (e) {
    debugPrint('[RevenueCat] Init error: $e');
  }
}
