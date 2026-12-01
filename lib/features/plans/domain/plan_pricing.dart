import '../../../core/database/app_database.dart';

/// Price arithmetic for plan presets, in minor units.
abstract final class PlanPricing {
  /// Tax on [baseMinor] at [percent]%, rounded to the nearest minor unit.
  static int gst(int baseMinor, int percent) =>
      (baseMinor * percent / 100).round();

  /// What is actually paid: the base price plus GST when [addGst].
  static int total(int baseMinor, {required bool addGst, int percent = 18}) =>
      baseMinor + (addGst ? gst(baseMinor, percent) : 0);

  static int totalOf(PlanPreset p) =>
      total(p.basePrice, addGst: p.addGst, percent: p.gstPercent);
}
