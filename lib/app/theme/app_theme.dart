import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 theme. Content stays on opaque, high-contrast surfaces; glass
/// is reserved for navigation, floating actions and overlays.
class AppTheme {
  AppTheme._();

  static ThemeData build(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: scheme.brightness,
      visualDensity: VisualDensity.standard,
    );
    final text = base.textTheme;
    final background = isDark
        ? const Color(0xFF0F1218)
        : const Color(0xFFF5F7FC);
    return base.copyWith(
      // Android: full-screen pages open over the tab shell. Holding the page
      // underneath still keeps the glass tab bar from sliding out and back
      // in from the left. iOS keeps its native transition and swipe-back.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          ...const PageTransitionsTheme().builders,
          TargetPlatform.android: const _StillBelowTransitionsBuilder(
            PredictiveBackPageTransitionsBuilder(),
          ),
        },
      ),
      scaffoldBackgroundColor: background,
      textTheme: text.copyWith(
        headlineMedium: text.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      // Opaque app bar in the page colour so scrolled content never shows
      // behind the pinned title. The title style is left to Material so
      // SliverAppBar.large keeps its large expanded headline.
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
              ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: isDark ? scheme.surfaceContainer : scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.6),
          ),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
        minVerticalPadding: 10,
      ),
      inputDecorationTheme: InputDecorationTheme(
        // Helper and error text wrap instead of ending in "…".
        helperMaxLines: 4,
        errorMaxLines: 4,
        filled: true,
        fillColor: isDark
            ? scheme.surfaceContainerHigh
            : scheme.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
        space: 1,
      ),
      // ---- Material 3 Expressive popups (used when glass is off) ----
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: text.headlineSmall?.copyWith(color: scheme.onSurface),
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        modalBackgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.onSurfaceVariant.withValues(alpha: 0.4),
        dragHandleSize: const Size(36, 4),
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainer),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(3),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          ),
        ),
      ),
      menuButtonTheme: MenuButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(180, 48)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          textStyle: WidgetStatePropertyAll(text.bodyLarge),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        headerHeadlineStyle: text.headlineMedium,
        dayShape: const WidgetStatePropertyAll(CircleBorder()),
        cancelButtonStyle: TextButton.styleFrom(shape: const StadiumBorder()),
        confirmButtonStyle: TextButton.styleFrom(shape: const StadiumBorder()),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        hourMinuteShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        dayPeriodShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        cancelButtonStyle: TextButton.styleFrom(shape: const StadiumBorder()),
        confirmButtonStyle: TextButton.styleFrom(shape: const StadiumBorder()),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: text.bodySmall?.copyWith(color: scheme.onInverseSurface),
      ),
    );
  }

  /// Status colours that keep their meaning in both themes.
  static Color success(ColorScheme s) => s.brightness == Brightness.dark
      ? const Color(0xFF5DD39E)
      : const Color(0xFF1B8A5A);
  static Color warning(ColorScheme s) => s.brightness == Brightness.dark
      ? const Color(0xFFFFC266)
      : const Color(0xFFB26A00);
  static Color danger(ColorScheme s) => s.error;
  static Color muted(ColorScheme s) => s.onSurfaceVariant;

  /// Background wash behind the glass hero card on the dashboard.
  static Gradient heroGradient(ColorScheme s) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.lerp(s.primary, const Color(0xFF3D5AFE), 0.35)!,
      Color.lerp(s.tertiary, const Color(0xFF00BFA5), 0.45)!,
    ],
  );

  /// Categorical chart colours in fixed order (validated reference palette:
  /// CVD-safe adjacent pairs), with separate steps for the dark surface.
  static List<Color> series(Brightness b) => b == Brightness.dark
      ? const [
          Color(0xFF3987E5),
          Color(0xFFD95926),
          Color(0xFF199E70),
          Color(0xFFC98500),
          Color(0xFFD55181),
        ]
      : const [
          Color(0xFF2A78D6),
          Color(0xFFEB6834),
          Color(0xFF1BAF7A),
          Color(0xFFEDA100),
          Color(0xFFE87BA4),
        ];

  static const accentChoices = <int>[
    0xFF3D5AFE,
    0xFF00897B,
    0xFF6A1B9A,
    0xFFD84315,
    0xFF2E7D32,
    0xFFC2185B,
    0xFF0277BD,
    0xFF5D4037,
  ];
}

/// Runs [inner]'s transition for the incoming page only; the page below
/// (the secondary animation) doesn't move.
class _StillBelowTransitionsBuilder extends PageTransitionsBuilder {
  const _StillBelowTransitionsBuilder(this.inner);

  final PageTransitionsBuilder inner;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => inner.buildTransitions(
    route,
    context,
    animation,
    kAlwaysDismissedAnimation,
    child,
  );
}
