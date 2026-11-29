import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

/// User preferences. Persisted in SharedPreferences and included in backups.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.useDynamicColor = true,
    this.accentColor = 0xFF3D5AFE,
    this.reduceTransparency = false,
    this.defaultCountryIso = 'IN',
    this.defaultCurrency = 'INR',
    this.expiringSoonDays = 7,
    this.countRechargeDay = true,
    this.defaultReminderMinutes = 540,
    this.maskNumbersInNotifications = true,
    this.preciseReminders = false,
    this.confirmationNotifications = true,
    this.smsImportEnabled = true,
    this.onboardingComplete = false,
    this.rememberRechargeEntry = false,
    this.rechargeEntryByExpiry = false,
  });

  final ThemeMode themeMode;

  /// Use the Android 12+ wallpaper palette when available.
  final bool useDynamicColor;
  final int accentColor;

  /// Replace glass navigation with solid surfaces (accessibility).
  final bool reduceTransparency;
  final String defaultCountryIso;
  final String defaultCurrency;

  /// A plan with this many days left (or a bill due within them) is "soon".
  final int expiringSoonDays;

  /// True: a 28-day pack bought on 1 Jan is valid through 28 Jan.
  final bool countRechargeDay;
  final int defaultReminderMinutes;
  final bool maskNumbersInNotifications;

  /// Android: try exact alarms when the user has granted the permission.
  final bool preciseReminders;
  final bool confirmationNotifications;
  final bool smsImportEnabled;
  final bool onboardingComplete;

  /// Recharge form: reopen with the last way of entering dates (recharge
  /// date or expiry date) instead of always starting with the recharge date.
  final bool rememberRechargeEntry;

  /// The last way used, when [rememberRechargeEntry] is on.
  final bool rechargeEntryByExpiry;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? useDynamicColor,
    int? accentColor,
    bool? reduceTransparency,
    String? defaultCountryIso,
    String? defaultCurrency,
    int? expiringSoonDays,
    bool? countRechargeDay,
    int? defaultReminderMinutes,
    bool? maskNumbersInNotifications,
    bool? preciseReminders,
    bool? confirmationNotifications,
    bool? smsImportEnabled,
    bool? onboardingComplete,
    bool? rememberRechargeEntry,
    bool? rechargeEntryByExpiry,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    useDynamicColor: useDynamicColor ?? this.useDynamicColor,
    accentColor: accentColor ?? this.accentColor,
    reduceTransparency: reduceTransparency ?? this.reduceTransparency,
    defaultCountryIso: defaultCountryIso ?? this.defaultCountryIso,
    defaultCurrency: defaultCurrency ?? this.defaultCurrency,
    expiringSoonDays: expiringSoonDays ?? this.expiringSoonDays,
    countRechargeDay: countRechargeDay ?? this.countRechargeDay,
    defaultReminderMinutes:
        defaultReminderMinutes ?? this.defaultReminderMinutes,
    maskNumbersInNotifications:
        maskNumbersInNotifications ?? this.maskNumbersInNotifications,
    preciseReminders: preciseReminders ?? this.preciseReminders,
    confirmationNotifications:
        confirmationNotifications ?? this.confirmationNotifications,
    smsImportEnabled: smsImportEnabled ?? this.smsImportEnabled,
    onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    rememberRechargeEntry: rememberRechargeEntry ?? this.rememberRechargeEntry,
    rechargeEntryByExpiry: rechargeEntryByExpiry ?? this.rechargeEntryByExpiry,
  );

  Map<String, Object> toJson() => {
    'themeMode': themeMode.name,
    'useDynamicColor': useDynamicColor,
    'accentColor': accentColor,
    'reduceTransparency': reduceTransparency,
    'defaultCountryIso': defaultCountryIso,
    'defaultCurrency': defaultCurrency,
    'expiringSoonDays': expiringSoonDays,
    'countRechargeDay': countRechargeDay,
    'defaultReminderMinutes': defaultReminderMinutes,
    'maskNumbersInNotifications': maskNumbersInNotifications,
    'preciseReminders': preciseReminders,
    'confirmationNotifications': confirmationNotifications,
    'smsImportEnabled': smsImportEnabled,
    'onboardingComplete': onboardingComplete,
    'rememberRechargeEntry': rememberRechargeEntry,
    'rechargeEntryByExpiry': rechargeEntryByExpiry,
  };

  /// Tolerant: unknown keys are ignored and bad values fall back to defaults,
  /// so an older or hand-edited backup never breaks the app.
  factory AppSettings.fromJson(Map<String, Object?> json) {
    const d = AppSettings();
    T pick<T>(String key, T fallback) {
      final v = json[key];
      return v is T ? v : fallback;
    }

    int range(String key, int fallback, int min, int max) {
      final v = pick<int>(key, fallback);
      return v < min || v > max ? fallback : v;
    }

    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == json['themeMode'],
        orElse: () => d.themeMode,
      ),
      useDynamicColor: pick('useDynamicColor', d.useDynamicColor),
      accentColor: pick('accentColor', d.accentColor),
      reduceTransparency: pick('reduceTransparency', d.reduceTransparency),
      defaultCountryIso: pick('defaultCountryIso', d.defaultCountryIso),
      defaultCurrency: pick('defaultCurrency', d.defaultCurrency),
      expiringSoonDays: range('expiringSoonDays', d.expiringSoonDays, 1, 60),
      countRechargeDay: pick('countRechargeDay', d.countRechargeDay),
      defaultReminderMinutes: range(
        'defaultReminderMinutes',
        d.defaultReminderMinutes,
        0,
        1439,
      ),
      maskNumbersInNotifications: pick(
        'maskNumbersInNotifications',
        d.maskNumbersInNotifications,
      ),
      preciseReminders: pick('preciseReminders', d.preciseReminders),
      confirmationNotifications: pick(
        'confirmationNotifications',
        d.confirmationNotifications,
      ),
      smsImportEnabled: pick('smsImportEnabled', d.smsImportEnabled),
      onboardingComplete: pick('onboardingComplete', d.onboardingComplete),
      rememberRechargeEntry: pick(
        'rememberRechargeEntry',
        d.rememberRechargeEntry,
      ),
      rechargeEntryByExpiry: pick(
        'rechargeEntryByExpiry',
        d.rechargeEntryByExpiry,
      ),
    );
  }
}

/// Reads and writes [AppSettings] as individual SharedPreferences keys.
class SettingsStore {
  SettingsStore(this.prefs);

  final SharedPreferences prefs;
  static const _prefix = 'settings.';

  AppSettings load() {
    final json = <String, Object?>{};
    for (final key in const AppSettings().toJson().keys) {
      json[key] = prefs.get('$_prefix$key');
    }
    return AppSettings.fromJson(json);
  }

  Future<void> save(AppSettings settings) async {
    for (final entry in settings.toJson().entries) {
      final key = '$_prefix${entry.key}';
      switch (entry.value) {
        case final bool v:
          await prefs.setBool(key, v);
        case final int v:
          await prefs.setInt(key, v);
        case final String v:
          await prefs.setString(key, v);
      }
    }
  }
}
