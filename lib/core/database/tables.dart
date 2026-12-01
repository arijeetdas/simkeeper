// Drift's `check()` constraints reference the column getter itself, which is
// the documented pattern but trips this lint.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../../shared/models/enums.dart';
import 'converters.dart';

// ======================================================================
// People and devices
// ======================================================================

/// People who own connections: the user, family, friends, others.
@DataClassName('Owner')
class Owners extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get relationship => textEnum<Relationship>()();

  /// Free-text label used instead of [relationship] when set
  /// (e.g. "Grandmother", "Office").
  TextColumn get customRelationship => text().nullable()();

  /// Path to a photo copied into the app's private documents folder.
  TextColumn get photoPath => text().nullable()();
  TextColumn get contactNumber => text().nullable()();
  TextColumn get countryIso => text().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get colorValue => integer().nullable()();
  BoolColumn get isPrimary => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Phones, tablets, routers, hotspots — anything a connection can live in.
@DataClassName('Device')
class Devices extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get manufacturer => text().withDefault(const Constant(''))();
  TextColumn get model => text().nullable()();
  TextColumn get platform => textEnum<DevicePlatform>()();
  TextColumn get deviceType => textEnum<DeviceType>()();

  /// Free-text OS, e.g. "Android 16" or "iOS 26".
  TextColumn get osVersion => text().nullable()();
  TextColumn get description => text().nullable()();
  IntColumn get simSlotCount => integer()
      .withDefault(const Constant(2))
      .check(simSlotCount.isBetweenValues(0, 8))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Telecom providers. Bundled rows are re-seeded on every launch so catalogue
/// updates ship with app updates; rows with [isCustom] belong to the user.
@DataClassName('TelecomProvider')
class Providers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get countryIso => text().withLength(min: 2, max: 2)();
  TextColumn get logoAsset => text().nullable()();
  IntColumn get brandColor => integer().nullable()();

  /// Comma-separated [ConnectionKind] names this provider offers.
  TextColumn get serviceKinds =>
      text().withDefault(const Constant('mobileSim'))();

  /// User-supplied logo image (path relative to the app documents dir).
  /// Shown instead of the bundled badge. Added in schema 2.
  TextColumn get customLogoPath => text().nullable()();

  /// Hidden from pickers but kept for existing connections.
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ======================================================================
// Connections
// ======================================================================

/// One telecom service: a SIM, a broadband line, a wireless router plan…
/// Owner ([ownerId]), payer ([payerId]) and placement ([deviceId]) are
/// independent: a SIM can belong to one person, sit in another's phone and
/// be paid for by a third. For broadband the device is the router / ONT.
@DataClassName('Connection')
@TableIndex(name: 'idx_conn_owner', columns: {#ownerId})
@TableIndex(name: 'idx_conn_payer', columns: {#payerId})
@TableIndex(name: 'idx_conn_device', columns: {#deviceId})
@TableIndex(name: 'idx_conn_provider', columns: {#providerId})
@TableIndex(name: 'idx_conn_kind', columns: {#kind})
class Connections extends Table {
  TextColumn get id => text()();
  TextColumn get kind => textEnum<ConnectionKind>()();
  TextColumn get serviceModel => textEnum<ServiceModel>()();

  /// User label, e.g. "Dad's work SIM" or "Home fibre".
  TextColumn get label => text().nullable()();
  TextColumn get ownerId =>
      text().nullable().references(Owners, #id, onDelete: KeyAction.setNull)();

  /// Who pays, when different from the owner.
  TextColumn get payerId =>
      text().nullable().references(Owners, #id, onDelete: KeyAction.setNull)();
  TextColumn get deviceId =>
      text().nullable().references(Devices, #id, onDelete: KeyAction.setNull)();
  TextColumn get providerId => text().nullable().references(
    Providers,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get countryIso => text().withLength(min: 2, max: 2)();

  /// Real-world service state set by the user (default active).
  TextColumn get serviceStatus => textEnum<ServiceStatus>().withDefault(
    Constant(ServiceStatus.active.name),
  )();
  TextColumn get description => text().nullable()();
  TextColumn get category => textEnum<ConnectionCategory>().withDefault(
    Constant(ConnectionCategory.personal.name),
  )();
  BoolColumn get isImportant => boolean().withDefault(const Constant(false))();
  BoolColumn get isFavourite => boolean().withDefault(const Constant(false))();
  IntColumn get colorValue => integer().nullable()();
  TextColumn get notes => text().nullable()();

  /// Free-text record of number ports / operator changes.
  TextColumn get portabilityNotes => text().nullable()();

  /// Leave out of shared expense summaries (records are kept).
  BoolColumn get excludeFromExpenses =>
      boolean().withDefault(const Constant(false))();

  /// Soft delete: hidden from lists; history and money records are kept.
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get archivedAt => dateTime().nullable()();

  BoolColumn get remindersEnabled =>
      boolean().withDefault(const Constant(true))();

  /// After expiry / due date, remind once a day for this many days.
  IntColumn get repeatAfterDays => integer()
      .withDefault(const Constant(0))
      .check(repeatAfterDays.isBetweenValues(0, 14))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// SIM-specific details for mobile and data connections (1:1).
@DataClassName('SimDetail')
class SimDetails extends Table {
  TextColumn get connectionId =>
      text().references(Connections, #id, onDelete: KeyAction.cascade)();

  /// Normalised E.164 (`+919876543210`). Unique: duplicate numbers are
  /// rejected at the database level as well as in the form.
  TextColumn get phoneNumber => text().unique()();
  TextColumn get callingCode => text()();
  TextColumn get simSlot =>
      textEnum<SimSlot>().withDefault(Constant(SimSlot.unassigned.name))();
  TextColumn get simForm =>
      textEnum<SimForm>().withDefault(Constant(SimForm.nano.name))();
  TextColumn get usage =>
      textEnum<SimUsage>().withDefault(Constant(SimUsage.voiceData.name))();

  /// Optional last digits of the ICCID printed on the SIM card.
  TextColumn get iccidSuffix => text().nullable()();

  /// Registration / activation date, if known.
  TextColumn get registrationDate =>
      text().map(const LocalDateConverter()).nullable()();

  /// False when the user saved a number the bundled metadata couldn't
  /// validate (new number ranges, special services).
  BoolColumn get isVerified => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {connectionId};
}

/// Broadband / fixed-wireless details (1:1).
@DataClassName('LineDetail')
class LineDetails extends Table {
  TextColumn get connectionId =>
      text().references(Connections, #id, onDelete: KeyAction.cascade)();
  TextColumn get technology => textEnum<LineTechnology>().withDefault(
    Constant(LineTechnology.fiber.name),
  )();
  TextColumn get accountNumber => text().nullable()();

  /// Registered mobile number (E.164 when it parses, otherwise as typed).
  TextColumn get registeredMobile => text().nullable()();
  TextColumn get serviceAddress => text().nullable()();
  TextColumn get planName => text().nullable()();

  /// Free text such as "300 Mbps" so units stay as the provider states them.
  TextColumn get downloadSpeed => text().nullable()();
  TextColumn get uploadSpeed => text().nullable()();
  TextColumn get dataAllowance => text().nullable()();
  BoolColumn get unlimitedData => boolean().withDefault(const Constant(true))();

  /// Router / ONT description when it isn't registered as a device.
  /// Wi-Fi passwords are deliberately not stored anywhere.
  TextColumn get routerDetails => text().nullable()();
  TextColumn get installationDate =>
      text().map(const LocalDateConverter()).nullable()();

  @override
  Set<Column> get primaryKey => {connectionId};
}

/// Recurring billing plan for billed connections (1:1).
@DataClassName('BillingPlan')
class BillingPlans extends Table {
  TextColumn get connectionId =>
      text().references(Connections, #id, onDelete: KeyAction.cascade)();

  /// Expected bill amount per cycle in minor units (an estimate).
  IntColumn get amount => integer().check(amount.isBiggerOrEqualValue(0))();
  TextColumn get currency => text().withDefault(const Constant('INR'))();
  TextColumn get cycle => textEnum<BillingCycle>()();

  /// Cycle length when [cycle] is custom.
  IntColumn get cycleDays => integer().nullable()();

  /// Next payment due date; advanced by one cycle when a bill is paid.
  TextColumn get nextDueDate => text().map(const LocalDateConverter())();

  /// Bill is generated this many days before it is due.
  IntColumn get billLeadDays => integer()
      .withDefault(const Constant(7))
      .check(billLeadDays.isBetweenValues(0, 60))();

  /// End of a prepaid term (e.g. a 12-month broadband plan), if any.
  TextColumn get renewalDate =>
      text().map(const LocalDateConverter()).nullable()();
  BoolColumn get autoPay => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {connectionId};
}

// ======================================================================
// Money
// ======================================================================

/// Prepaid recharges. Never overwritten: each recharge is its own row.
/// The recharge itself is the expenditure record (no separate payment row),
/// so totals never double-count.
@DataClassName('Recharge')
@TableIndex(name: 'idx_recharge_conn', columns: {#connectionId})
@TableIndex(name: 'idx_recharge_expiry', columns: {#expiryDate})
@TableIndex(name: 'idx_recharge_date', columns: {#rechargeDate})
class Recharges extends Table {
  TextColumn get id => text()();

  /// `restrict`: financial records are never removed by a cascade.
  TextColumn get connectionId =>
      text().references(Connections, #id, onDelete: KeyAction.restrict)();
  TextColumn get payerId =>
      text().nullable().references(Owners, #id, onDelete: KeyAction.setNull)();

  /// Minor currency units (paise / cents).
  IntColumn get amount => integer().check(amount.isBiggerOrEqualValue(0))();
  TextColumn get currency => text().withDefault(const Constant('INR'))();
  TextColumn get rechargeDate => text().map(const LocalDateConverter())();
  TextColumn get validityKind => textEnum<ValidityKind>()();

  /// Number of days or months, depending on [validityKind].
  IntColumn get validityValue => integer().nullable()();

  /// Last valid day (inclusive). Null when the plan does not expire.
  TextColumn get expiryDate =>
      text().map(const LocalDateConverter()).nullable()();
  BoolColumn get expiryOverridden =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isUnlimited => boolean().withDefault(const Constant(false))();

  /// Voice + data, voice-only, data-only or top-up. Added in schema 2.
  TextColumn get planType => textEnum<RechargePlanType>().withDefault(
    Constant(RechargePlanType.combo.name),
  )();
  TextColumn get planName => text().nullable()();
  TextColumn get planDescription => text().nullable()();

  /// The same plan starts again automatically when this one expires.
  /// Added in schema 3.
  BoolColumn get autoRenew => boolean().withDefault(const Constant(false))();

  /// Exact expiry time on the expiry date, in minutes after midnight, when
  /// the operator states one (e.g. 23:59). Added in schema 3.
  IntColumn get expiryMinutes => integer().nullable()();
  TextColumn get dataAllowance => text().nullable()();
  TextColumn get callingBenefits => text().nullable()();
  TextColumn get smsBenefits => text().nullable()();
  TextColumn get transactionRef => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get source => textEnum<RecordSource>().withDefault(
    Constant(RecordSource.manual.name),
  )();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Bills for billed connections (broadband, postpaid). Each bill is its own
/// row; recording next month's bill never overwrites this one.
@DataClassName('Bill')
@TableIndex(name: 'idx_bill_conn', columns: {#connectionId})
@TableIndex(name: 'idx_bill_due', columns: {#dueDate})
class Bills extends Table {
  TextColumn get id => text()();
  TextColumn get connectionId =>
      text().references(Connections, #id, onDelete: KeyAction.restrict)();
  IntColumn get amount => integer().check(amount.isBiggerOrEqualValue(0))();
  TextColumn get currency => text().withDefault(const Constant('INR'))();
  TextColumn get periodStart =>
      text().map(const LocalDateConverter()).nullable()();
  TextColumn get periodEnd =>
      text().map(const LocalDateConverter()).nullable()();
  TextColumn get billDate =>
      text().map(const LocalDateConverter()).nullable()();
  TextColumn get dueDate => text().map(const LocalDateConverter())();

  /// The only stored status. Paid / partial / pending / overdue are derived
  /// from payments and the due date.
  BoolColumn get isWaived => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
  TextColumn get source => textEnum<RecordSource>().withDefault(
    Constant(RecordSource.manual.name),
  )();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Money paid (or refunded) for a connection, optionally against a bill.
/// Several payments against one bill = partial payments.
@DataClassName('Payment')
@TableIndex(name: 'idx_payment_conn', columns: {#connectionId})
@TableIndex(name: 'idx_payment_bill', columns: {#billId})
@TableIndex(name: 'idx_payment_date', columns: {#paymentDate})
class Payments extends Table {
  TextColumn get id => text()();
  TextColumn get connectionId =>
      text().references(Connections, #id, onDelete: KeyAction.restrict)();
  TextColumn get billId =>
      text().nullable().references(Bills, #id, onDelete: KeyAction.restrict)();
  TextColumn get payerId =>
      text().nullable().references(Owners, #id, onDelete: KeyAction.setNull)();
  TextColumn get kind =>
      textEnum<PaymentKind>().withDefault(Constant(PaymentKind.payment.name))();

  /// Always positive; [kind] says whether it adds or subtracts.
  IntColumn get amount => integer().check(amount.isBiggerThanValue(0))();
  TextColumn get currency => text().withDefault(const Constant('INR'))();
  TextColumn get paymentDate => text().map(const LocalDateConverter())();
  TextColumn get method => text().nullable()();
  TextColumn get reference => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get source => textEnum<RecordSource>().withDefault(
    Constant(RecordSource.manual.name),
  )();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// ======================================================================
// Reminders
// ======================================================================

/// Offsets before a connection's expiry / due date, e.g. 7, 3, 1, 0 days.
@DataClassName('Reminder')
@TableIndex(name: 'idx_reminder_conn', columns: {#connectionId})
class Reminders extends Table {
  TextColumn get id => text()();
  TextColumn get connectionId =>
      text().references(Connections, #id, onDelete: KeyAction.cascade)();
  IntColumn get daysBefore =>
      integer().check(daysBefore.isBetweenValues(0, 365))();

  /// Minutes after local midnight (540 = 09:00).
  IntColumn get notificationTime => integer()
      .withDefault(const Constant(540))
      .check(notificationTime.isBetweenValues(0, 1439))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {connectionId, daysBefore},
  ];
}

/// One-off or repeating reminders the user defines for non-standard plans.
@DataClassName('CustomReminder')
class CustomReminders extends Table {
  TextColumn get id => text()();
  TextColumn get connectionId => text().nullable().references(
    Connections,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  TextColumn get notes => text().nullable()();
  TextColumn get date => text().map(const LocalDateConverter())();
  IntColumn get notificationTime => integer()
      .withDefault(const Constant(540))
      .check(notificationTime.isBetweenValues(0, 1439))();
  TextColumn get repeat => textEnum<CustomReminderRepeat>().withDefault(
    Constant(CustomReminderRepeat.none.name),
  )();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// ======================================================================
// History, documents, imports
// ======================================================================

/// Append-only connection timeline. Rows keep a text snapshot so history
/// survives if the connection is later deleted.
@DataClassName('TimelineEvent')
@TableIndex(name: 'idx_timeline_conn', columns: {#connectionId})
@TableIndex(name: 'idx_timeline_time', columns: {#occurredAt})
class TimelineEvents extends Table {
  TextColumn get id => text()();
  TextColumn get connectionId => text().nullable().references(
    Connections,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get type => textEnum<TimelineEventType>()();
  TextColumn get title => text()();
  TextColumn get detail => text().nullable()();
  IntColumn get amount => integer().nullable()();
  TextColumn get currency => text().nullable()();

  /// Recharge / bill / payment / attachment this event refers to.
  TextColumn get relatedId => text().nullable()();

  /// Human-readable before / after values, e.g. owner names.
  TextColumn get previousValue => text().nullable()();
  TextColumn get newValue => text().nullable()();

  /// "Jio · +91 ••••••3210" at the time of the event.
  TextColumn get connectionSnapshot => text().withDefault(const Constant(''))();
  DateTimeColumn get occurredAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Receipts, invoices, plan screenshots… copied into app-private storage.
/// Metadata lives here; the file lives under the app documents directory.
@DataClassName('Attachment')
@TableIndex(name: 'idx_attachment_conn', columns: {#connectionId})
@TableIndex(name: 'idx_attachment_target', columns: {#targetType, #targetId})
class Attachments extends Table {
  TextColumn get id => text()();
  TextColumn get connectionId =>
      text().references(Connections, #id, onDelete: KeyAction.restrict)();
  TextColumn get targetType => textEnum<AttachmentTarget>()();

  /// Recharge / bill / payment id, or the connection id itself.
  TextColumn get targetId => text()();

  /// Display name; can be renamed without touching the file.
  TextColumn get displayName => text()();
  TextColumn get originalFileName => text()();

  /// Path relative to the app documents directory.
  TextColumn get relativePath => text()();
  TextColumn get mimeType => text().nullable()();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// SMS texts the user chose to import. The text is kept only while pending;
/// afterwards only the hash (for duplicate detection) and parsed values stay.
@DataClassName('SmsImport')
class SmsImports extends Table {
  TextColumn get id => text()();
  TextColumn get messageHash => text().unique()();
  TextColumn get messageContent => text().nullable()();
  IntColumn get parsedAmount => integer().nullable()();
  TextColumn get parsedDate =>
      text().map(const LocalDateConverter()).nullable()();
  IntColumn get parsedValidity => integer().nullable()();
  TextColumn get parsedExpiry =>
      text().map(const LocalDateConverter()).nullable()();
  TextColumn get matchedProvider => text().nullable()();
  TextColumn get matchedConnectionId => text().nullable().references(
    Connections,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get rechargeId => text().nullable().references(
    Recharges,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get confirmationStatus => textEnum<SmsImportStatus>()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Plans the user buys often, saved to fill the recharge and bill forms in
/// one tap. Added in schema 4.
@DataClassName('PlanPreset')
class PlanPresets extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 80)();

  /// prepaid (recharges) or billing (postpaid bills).
  TextColumn get serviceModel => textEnum<ServiceModel>()();

  /// Operator the plan belongs to; null = any operator.
  TextColumn get providerId => text().nullable().references(
    Providers,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Price before tax, in minor units.
  IntColumn get basePrice =>
      integer().check(basePrice.isBiggerOrEqualValue(0))();
  TextColumn get currency => text().withDefault(const Constant('INR'))();

  /// Add GST on top of [basePrice].
  BoolColumn get addGst => boolean().withDefault(const Constant(false))();
  IntColumn get gstPercent => integer().withDefault(const Constant(18))();

  TextColumn get planType => textEnum<RechargePlanType>().withDefault(
    Constant(RechargePlanType.combo.name),
  )();

  /// Prepaid validity.
  TextColumn get validityKind =>
      textEnum<ValidityKind>().withDefault(Constant(ValidityKind.days.name))();
  IntColumn get validityValue => integer().nullable()();

  /// Postpaid billing cycle.
  TextColumn get billingCycle => textEnum<BillingCycle>().withDefault(
    Constant(BillingCycle.monthly.name),
  )();

  TextColumn get dataAllowance => text().nullable()();
  TextColumn get callingBenefits => text().nullable()();
  TextColumn get smsBenefits => text().nullable()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
