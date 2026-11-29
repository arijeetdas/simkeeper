import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../shared/providers/providers.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class SimKeeperApp extends ConsumerWidget {
  const SimKeeperApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(routerProvider);
    // Keep OS-scheduled reminders in step with the database for the whole
    // app lifetime.
    ref.watch(reminderSyncProvider);

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final seed = Color(settings.accentColor);
        final useDynamic =
            settings.useDynamicColor &&
            lightDynamic != null &&
            darkDynamic != null;
        final light = useDynamic
            ? lightDynamic.harmonized()
            : ColorScheme.fromSeed(
                seedColor: seed,
                brightness: Brightness.light,
              );
        final dark = useDynamic
            ? darkDynamic.harmonized()
            : ColorScheme.fromSeed(
                seedColor: seed,
                brightness: Brightness.dark,
              );
        return MaterialApp.router(
          title: 'SIMKeeper',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(light),
          darkTheme: AppTheme.build(dark),
          themeMode: settings.themeMode,
          routerConfig: router,
          // liquid_glass_widgets is Material-free; give glass overlays a
          // Material ancestor so Material text and ink work inside them.
          builder: (context, child) =>
              Material(type: MaterialType.transparency, child: child),
        );
      },
    );
  }
}
