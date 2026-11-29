import 'dart:math' as math;

import '../../../core/database/app_database.dart';
import '../../../shared/models/enums.dart';

/// A SIM already placed in a device (from any connection).
class PlacedSim {
  const PlacedSim({
    required this.connectionId,
    required this.deviceId,
    required this.slot,
    required this.form,
    required this.label,
  });

  final String connectionId;
  final String deviceId;
  final SimSlot slot;
  final SimForm form;

  /// Shown when the slot is taken, e.g. "Jio · 98765 43210".
  final String label;

  bool get isEsim => slot == SimSlot.esim || form == SimForm.esim;

  /// Whether it sits in a numbered slot (SIM 1…3).
  bool get isNumbered => DeviceSlots.numbered.contains(slot);
}

/// "Physical SIM 2", "eSIM 1", or just "eSIM" / "Physical SIM" when the
/// slot number isn't known.
String simSlotLabel(SimSlot slot, SimForm form) {
  final kind = form == SimForm.esim ? 'eSIM' : 'Physical SIM';
  final n = DeviceSlots.numbered.indexOf(slot);
  if (slot == SimSlot.esim) return 'eSIM';
  return n < 0 ? kind : '$kind ${n + 1}';
}

/// SIM slots of [device] under the Dual SIM standby rule used by phones:
///
/// * The device's slot count is how many SIMs it can use at once, in any
///   mix of physical SIMs and eSIMs (a dual-SIM phone takes 2 physical,
///   2 eSIMs, or one of each).
/// * Each SIM occupies one numbered slot (SIM 1…SIM n; the picker offers at
///   most three). Older records without a slot number still use one up.
/// * Routers and dongles don't take eSIMs.
class DeviceSlots {
  DeviceSlots(this.device, Iterable<PlacedSim> placed, {String? except}) {
    for (final s in placed) {
      if (s.deviceId != device.id || s.connectionId == except) continue;
      if (s.isNumbered && !taken.containsKey(s.slot)) {
        taken[s.slot] = s;
      } else {
        unnumbered.add(s);
      }
    }
  }

  final Device device;

  /// Numbered slots in use, with what's in them.
  final Map<SimSlot, PlacedSim> taken = {};

  /// SIMs in the device without a (distinct) slot number.
  final List<PlacedSim> unnumbered = [];

  static const numbered = [SimSlot.sim1, SimSlot.sim2, SimSlot.sim3];

  /// How many SIMs the device can use at once.
  int get capacity => device.deviceType.hasSimSlots
      ? math.min(device.simSlotCount, numbered.length)
      : 0;

  /// SIM 1…SIM n for this device.
  List<SimSlot> get slots => numbered.take(capacity).toList();

  int get inUse => taken.length + unnumbered.length;

  bool get isFull => inUse >= capacity;

  /// Numbered slots that are free.
  List<SimSlot> get freeSlots =>
      isFull ? const [] : slots.where((s) => !taken.containsKey(s)).toList();

  List<PlacedSim> get esims => [
    for (final s in [...taken.values, ...unnumbered])
      if (s.isEsim) s,
  ];

  bool get supportsEsim => switch (device.deviceType) {
    DeviceType.smartphone ||
    DeviceType.tablet ||
    DeviceType.hotspot ||
    DeviceType.other => true,
    DeviceType.router || DeviceType.dongle => false,
  };

  /// Whether a SIM of [form] can be placed in this device.
  bool accepts(SimForm form) =>
      freeSlots.isNotEmpty && (form != SimForm.esim || supportsEsim);

  /// Slots a SIM of [form] can use here.
  List<SimSlot> slotsFor(SimForm form) => accepts(form) ? freeSlots : const [];

  /// Short status for pickers and cards.
  String summary() {
    if (capacity == 0) return 'No SIM slots';
    final free = math.max(0, capacity - inUse);
    if (free == 0) {
      return capacity == 1 ? 'SIM slot in use' : 'All slots in use';
    }
    return '$free of $capacity ${capacity == 1 ? 'slot' : 'slots'} free';
  }

  String get _allSlots => switch (capacity) {
    1 => 'Its SIM slot',
    2 => 'Both SIM slots',
    _ => 'All $capacity SIM slots',
  };

  /// A friendly sentence explaining why a SIM of [form] can't be placed
  /// here and what to do about it, or null when it can.
  String? explain(SimForm form) {
    if (accepts(form)) return null;
    final name = device.name;
    if (capacity == 0) return "$name doesn't take SIMs.";
    if (isFull) {
      return '$_allSlots in $name ${capacity == 1 ? 'is' : 'are'} in use '
          '(physical SIMs and eSIMs share them). Move a SIM out of $name to '
          'free one.';
    }
    return "$name doesn't support eSIMs. Choose Physical SIM, or a "
        'different device.';
  }

  /// Short reason for lists, or null when a SIM of [form] fits.
  String? reasonUnavailable(SimForm form) {
    if (accepts(form)) return null;
    if (capacity == 0) return 'No SIM slots';
    if (isFull) return 'All slots in use';
    return 'No eSIM support';
  }
}
