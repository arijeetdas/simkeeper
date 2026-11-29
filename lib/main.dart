import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/database/app_database.dart';
import 'core/file_storage/file_storage.dart';
import 'core/notifications/notification_service.dart';
import 'core/services/background_tasks.dart';
import 'shared/providers/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Pre-load the Liquid Glass shaders so the first frame doesn't stutter.
  await LiquidGlassWidgets.initialize();

  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.open();
  final storage = await FileStorage.open();
  final notifications = NotificationService();

  // Neither of these may block the app from starting.
  try {
    await notifications.init();
  } catch (e) {
    debugPrint('Notification setup failed: $e');
  }
  try {
    await registerBackgroundTasks();
  } catch (e) {
    debugPrint('Background task registration failed: $e');
  }

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        fileStorageProvider.overrideWithValue(storage),
        notificationServiceProvider.overrideWithValue(notifications),
      ],
      child: LiquidGlassWidgets.wrap(
        // Glass follows the app's light/dark setting, not just the OS one.
        brightnessResolver: Theme.maybeBrightnessOf,
        respectSystemAccessibility: true,
        child: const SimKeeperApp(),
      ),
    ),
  );
}
