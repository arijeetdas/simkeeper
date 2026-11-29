/// Enums persisted by name in SQLite and in backups. Renaming a value is a
/// schema change — add new values instead and keep old names readable.
library;

// ------------------------------------------------------------------ owners

enum Relationship {
  self('Self'),
  father('Father'),
  mother('Mother'),
  brother('Brother'),
  sister('Sister'),
  spouse('Spouse'),
  child('Child'),
  friend('Friend'),
  relative('Relative'),
  other('Other');

  const Relationship(this.label);
  final String label;

  bool get isFamily => switch (this) {
    father || mother || brother || sister || spouse || child => true,
    _ => false,
  };
}

// ----------------------------------------------------------------- devices

/// Operating-system family. Decides the Android vs Apple device artwork.
enum DevicePlatform {
  android('Android'),
  apple('Apple'),
  other('Other');

  const DevicePlatform(this.label);
  final String label;
}

enum DeviceType {
  smartphone('Smartphone'),
  tablet('Tablet'),
  router('Router / ONT'),
  hotspot('Portable hotspot'),
  dongle('Data dongle'),
  other('Other');

  const DeviceType(this.label);
  final String label;

  /// Types offered a SIM-slot count in the device form.
  bool get hasSimSlots => this != router;
}

// ------------------------------------------------------------- connections

enum ConnectionKind {
  mobileSim('Mobile SIM', 'SIMs'),
  broadband('Broadband', 'Broadband'),
  fixedWireless('Fixed wireless', 'Wireless'),
  dataConnection('Data connection', 'Data'),
  other('Other', 'Other');

  const ConnectionKind(this.label, this.tabLabel);
  final String label;
  final String tabLabel;

  /// Kinds that carry a phone number / SIM details.
  bool get hasSim => this == mobileSim || this == dataConnection;

  /// Kinds that carry account / address / speed details.
  bool get hasLineDetails => this == broadband || this == fixedWireless;

  /// Default plan model for new connections of this kind.
  ServiceModel get defaultModel => switch (this) {
    mobileSim || dataConnection => ServiceModel.prepaid,
    _ => ServiceModel.billing,
  };
}

/// How the service is paid for and therefore how "validity" is computed.
enum ServiceModel {
  /// Prepaid recharges with validity periods (most Indian SIMs).
  prepaid('Prepaid · recharge validity'),

  /// Recurring bills with due dates (broadband, postpaid SIMs).
  billing('Billed · recurring payments');

  const ServiceModel(this.label);
  final String label;
}

/// The real-world state of the service, set by the user. Separate from the
/// date-derived recharge / billing status: an expired recharge does not mean
/// the operator has deactivated the SIM.
enum ServiceStatus {
  active('Active'),
  suspended('Suspended'),
  deactivated('Deactivated'),
  pendingActivation('Pending activation'),
  unknown('Unknown');

  const ServiceStatus(this.label);
  final String label;

  /// Broadband lines are "disconnected" rather than "deactivated".
  String labelFor(ConnectionKind kind) =>
      this == deactivated && kind.hasLineDetails ? 'Disconnected' : label;
}

/// Access technology for broadband / fixed-wireless lines.
enum LineTechnology {
  fiber('Fiber (FTTH)'),
  cable('Cable'),
  dsl('DSL'),
  fixedWireless('Fixed wireless'),
  fiveGHome('5G home internet'),
  other('Other');

  const LineTechnology(this.label);
  final String label;
}

enum ConnectionCategory {
  personal('Personal'),
  work('Work'),
  banking('Banking'),
  secondary('Secondary'),
  emergency('Emergency');

  const ConnectionCategory(this.label);
  final String label;
}

// -------------------------------------------------------------------- SIMs

enum SimSlot {
  sim1('SIM 1'),
  sim2('SIM 2'),
  sim3('SIM 3'),
  esim('eSIM'),
  unassigned('Other / Unassigned');

  const SimSlot(this.label);
  final String label;
}

enum SimForm {
  nano('Physical Nano SIM'),
  micro('Physical Micro SIM'),
  standard('Physical Standard SIM'),
  esim('eSIM'),
  other('Other');

  const SimForm(this.label);
  final String label;

  bool get isPhysical => this == nano || this == micro || this == standard;
}

enum SimUsage {
  voiceData('Voice + Data'),
  voiceOnly('Voice only'),
  dataOnly('Data only'),
  iot('IoT / M2M'),
  other('Other');

  const SimUsage(this.label);
  final String label;
}

// --------------------------------------------------------------- recharges

/// How a recharge's expiry date is determined.
enum ValidityKind {
  days('Days'),
  months('Months'),
  manualDate('Specific date'),

  /// Lifetime / unlimited validity: the SIM stays active indefinitely.
  unlimited('Unlimited validity'),

  /// The pack itself has no expiry (e.g. talk-time top-up).
  noExpiry('No expiry');

  const ValidityKind(this.label);
  final String label;

  bool get hasExpiry => this != unlimited && this != noExpiry;
}

/// What a prepaid plan includes.
enum RechargePlanType {
  combo('Voice + data'),
  voiceOnly('Voice & SMS only'),
  dataOnly('Data only'),
  topUp('Talktime top-up');

  const RechargePlanType(this.label);
  final String label;
}

enum RecordSource {
  manual('Manual entry'),
  sms('SMS import'),
  backup('Backup restore'),

  /// Recorded by SIMKeeper when an auto-renewing plan started again.
  autoRenew('Auto-renewed');

  const RecordSource(this.label);
  final String label;
}

// ----------------------------------------------------------------- billing

enum BillingCycle {
  monthly('Monthly', 1),
  bimonthly('Every 2 months', 2),
  quarterly('Quarterly', 3),
  halfYearly('Every 6 months', 6),
  yearly('Annual', 12),
  customDays('Custom (days)', 0);

  const BillingCycle(this.label, this.months);
  final String label;

  /// Calendar months per cycle; 0 for [customDays].
  final int months;
}

/// Bill status. Only [waived] is stored (as a flag); the others are derived
/// from the payments recorded against the bill and its due date.
enum BillStatus {
  paid('Paid'),
  partiallyPaid('Partially paid'),
  pending('Pending'),
  overdue('Overdue'),
  waived('Waived');

  const BillStatus(this.label);
  final String label;

  bool get isOutstanding =>
      this == pending || this == overdue || this == partiallyPaid;
}

/// A payment adds to expenditure; a refund subtracts from it.
enum PaymentKind {
  payment('Payment'),
  refund('Refund');

  const PaymentKind(this.label);
  final String label;
}

/// What an attachment belongs to.
enum AttachmentTarget { connection, recharge, bill, payment }

enum CustomReminderRepeat {
  none('Does not repeat'),
  monthly('Every month'),
  yearly('Every year');

  const CustomReminderRepeat(this.label);
  final String label;
}

// ---------------------------------------------------------------- timeline

enum TimelineEventType {
  created('Connection added'),
  updated('Details updated'),
  notesUpdated('Notes updated'),
  ownerChanged('Owner changed'),
  payerChanged('Payer changed'),
  deviceChanged('Device assignment changed'),
  providerChanged('Provider changed (ported)'),
  planChanged('Plan changed'),
  statusChanged('Service status changed'),
  rechargeAdded('Recharge recorded'),
  rechargeUpdated('Recharge updated'),
  rechargeDeleted('Recharge deleted'),
  billAdded('Bill recorded'),
  billUpdated('Bill updated'),
  billDeleted('Bill deleted'),
  paymentRecorded('Payment recorded'),
  paymentUpdated('Payment updated'),
  paymentDeleted('Payment deleted'),
  imported('Imported from SMS'),
  backupRestored('Restored from backup'),
  attachmentAdded('Attachment added'),
  attachmentRemoved('Attachment removed'),
  archived('Connection archived'),
  unarchived('Connection restored'),
  deleted('Connection deleted');

  const TimelineEventType(this.label);
  final String label;
}

enum SmsImportStatus { pending, confirmed, rejected, duplicate }

// ------------------------------------------------------------ derived only

/// Status of one recharge, or of a SIM's validity coverage, on a given day.
enum ValidityStatus {
  none('No recharge'),
  upcoming('Upcoming'),
  active('Active'),
  expiringSoon('Expiring soon'),
  expired('Expired'),
  unlimited('No expiry');

  const ValidityStatus(this.label);
  final String label;

  bool get isValid =>
      this == active || this == expiringSoon || this == unlimited;
}

/// Display status for lists: the service status when it isn't active,
/// otherwise the derived recharge / billing state.
enum ConnectionStatus {
  active('Active'),
  expiringSoon('Expiring soon'),
  expired('Expired recharge'),
  dueSoon('Due soon'),
  overdue('Overdue'),
  suspended('Suspended'),
  deactivated('Deactivated'),
  pendingActivation('Pending activation'),
  unknown('Unknown');

  const ConnectionStatus(this.label);
  final String label;

  String labelFor(ConnectionKind kind) =>
      this == deactivated && kind.hasLineDetails ? 'Disconnected' : label;

  bool get isInactive =>
      this == suspended || this == deactivated || this == pendingActivation;

  /// Counted as "active" in dashboard totals.
  bool get isWorking =>
      this == active || this == expiringSoon || this == dueSoon;

  bool get needsAttention =>
      this == expiringSoon ||
      this == dueSoon ||
      this == overdue ||
      this == expired;
}
