import '../../../shared/models/enums.dart';
import 'connection_view.dart';

/// Category tabs on the Connections screen.
enum CategoryTab {
  all('All', null),
  sims('SIMs', ConnectionKind.mobileSim),
  broadband('Broadband', ConnectionKind.broadband),
  wireless('Fixed wireless', ConnectionKind.fixedWireless),
  data('Data', ConnectionKind.dataConnection),
  other('Other', ConnectionKind.other);

  const CategoryTab(this.label, this.kind);
  final String label;
  final ConnectionKind? kind;
}

/// Status sub-tabs; which ones appear depends on the category.
enum StatusTab {
  all('All'),
  active('Active'),
  expiring('Expiring'),
  expired('Expired recharge'),
  dueSoon('Due soon'),
  overdue('Overdue'),
  attention('Needs attention'),
  suspended('Suspended'),
  deactivated('Deactivated'),
  inactive('Inactive'),
  unknown('Unknown');

  const StatusTab(this.label);
  final String label;

  static List<StatusTab> forCategory(CategoryTab c) => switch (c) {
    CategoryTab.sims => const [
      all,
      active,
      expiring,
      expired,
      suspended,
      deactivated,
      unknown,
    ],
    CategoryTab.broadband ||
    CategoryTab.wireless => const [all, active, dueSoon, overdue, inactive],
    _ => const [all, attention, active, inactive],
  };

  bool matches(ConnectionView v) => switch (this) {
    all => true,
    active => v.status == ConnectionStatus.active,
    expiring => v.status == ConnectionStatus.expiringSoon,
    expired => v.status == ConnectionStatus.expired,
    dueSoon => v.status == ConnectionStatus.dueSoon,
    overdue => v.status == ConnectionStatus.overdue,
    attention => v.status.needsAttention,
    suspended => v.serviceStatus == ServiceStatus.suspended,
    deactivated => v.serviceStatus == ServiceStatus.deactivated,
    inactive => v.status.isInactive,
    unknown => v.status == ConnectionStatus.unknown,
  };
}

enum SortBy {
  deadline('Next deadline'),
  name('Name'),
  provider('Provider'),
  recent('Recently added');

  const SortBy(this.label);
  final String label;
}

enum GroupBy {
  none('No grouping'),
  owner('Owner'),
  device('Device'),
  country('Country'),
  provider('Provider');

  const GroupBy(this.label);
  final String label;
}

/// All filter state for the Connections screen.
class ConnectionFilter {
  const ConnectionFilter({
    this.category = CategoryTab.all,
    this.status = StatusTab.all,
    this.query = '',
    this.countryIso,
    this.ownerId,
    this.deviceId,
    this.providerId,
    this.simForm,
    this.simSlot,
    this.favouritesOnly = false,
    this.serviceStatus,
    this.validityStatus,
    this.sortBy = SortBy.deadline,
    this.groupBy = GroupBy.none,
  });

  final CategoryTab category;
  final StatusTab status;
  final String query;
  final String? countryIso;
  final String? ownerId;
  final String? deviceId;
  final String? providerId;
  final SimForm? simForm;
  final SimSlot? simSlot;
  final bool favouritesOnly;
  final ServiceStatus? serviceStatus;

  /// Recharge status filter (prepaid only).
  final ValidityStatus? validityStatus;
  final SortBy sortBy;
  final GroupBy groupBy;

  /// Number of filters set in the filter sheet (for the badge).
  int get activeFilterCount => [
    countryIso,
    ownerId,
    deviceId,
    providerId,
    simForm,
    simSlot,
    serviceStatus,
    validityStatus,
    if (favouritesOnly) true,
  ].whereType<Object>().length;

  ConnectionFilter copyWith({
    CategoryTab? category,
    StatusTab? status,
    String? query,
    String? Function()? countryIso,
    String? Function()? ownerId,
    String? Function()? deviceId,
    String? Function()? providerId,
    SimForm? Function()? simForm,
    SimSlot? Function()? simSlot,
    bool? favouritesOnly,
    ServiceStatus? Function()? serviceStatus,
    ValidityStatus? Function()? validityStatus,
    SortBy? sortBy,
    GroupBy? groupBy,
  }) => ConnectionFilter(
    category: category ?? this.category,
    status: status ?? this.status,
    query: query ?? this.query,
    countryIso: countryIso == null ? this.countryIso : countryIso(),
    ownerId: ownerId == null ? this.ownerId : ownerId(),
    deviceId: deviceId == null ? this.deviceId : deviceId(),
    providerId: providerId == null ? this.providerId : providerId(),
    simForm: simForm == null ? this.simForm : simForm(),
    simSlot: simSlot == null ? this.simSlot : simSlot(),
    favouritesOnly: favouritesOnly ?? this.favouritesOnly,
    serviceStatus: serviceStatus == null ? this.serviceStatus : serviceStatus(),
    validityStatus: validityStatus == null
        ? this.validityStatus
        : validityStatus(),
    sortBy: sortBy ?? this.sortBy,
    groupBy: groupBy ?? this.groupBy,
  );

  ConnectionFilter clearFilters() => ConnectionFilter(
    category: category,
    status: status,
    query: query,
    sortBy: sortBy,
    groupBy: groupBy,
  );

  bool matchesExceptStatus(ConnectionView v) {
    final kind = category.kind;
    if (kind != null && v.kind != kind) return false;
    if (query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      final digits = q.replaceAll(RegExp(r'\D'), '');
      final text = v.searchText;
      if (!text.contains(q) && !(digits.length >= 3 && text.contains(digits))) {
        return false;
      }
    }
    if (countryIso != null && v.connection.countryIso != countryIso) {
      return false;
    }
    if (ownerId != null && v.connection.ownerId != ownerId) return false;
    if (deviceId != null && v.connection.deviceId != deviceId) return false;
    if (providerId != null && v.connection.providerId != providerId) {
      return false;
    }
    if (simForm != null && v.sim?.simForm != simForm) return false;
    if (simSlot != null && v.sim?.simSlot != simSlot) return false;
    if (favouritesOnly && !v.connection.isFavourite) return false;
    if (serviceStatus != null && v.serviceStatus != serviceStatus) return false;
    if (validityStatus != null &&
        (!v.isPrepaid || v.coverage.status != validityStatus)) {
      return false;
    }
    return true;
  }

  bool matches(ConnectionView v) => matchesExceptStatus(v) && status.matches(v);

  List<ConnectionView> apply(Iterable<ConnectionView> views) {
    final out = views.where(matches).toList();
    int byName(ConnectionView a, ConnectionView b) =>
        a.title.toLowerCase().compareTo(b.title.toLowerCase());
    out.sort(switch (sortBy) {
      SortBy.name => byName,
      SortBy.provider => (a, b) {
        final c = a.providerName.compareTo(b.providerName);
        return c != 0 ? c : byName(a, b);
      },
      SortBy.recent => (a, b) => b.connection.createdAt.compareTo(
        a.connection.createdAt,
      ),
      SortBy.deadline => (a, b) {
        // Favourites/important first only when deadlines tie.
        final da = a.nextDeadline?.date;
        final db = b.nextDeadline?.date;
        if (da == null && db == null) return byName(a, b);
        if (da == null) return 1;
        if (db == null) return -1;
        final c = da.compareTo(db);
        return c != 0 ? c : byName(a, b);
      },
    });
    return out;
  }

  /// Groups for display; `null` key = "None / Unassigned".
  Map<String?, List<ConnectionView>> group(List<ConnectionView> sorted) {
    if (groupBy == GroupBy.none) return {null: sorted};
    final out = <String?, List<ConnectionView>>{};
    for (final v in sorted) {
      final key = switch (groupBy) {
        GroupBy.owner => v.connection.ownerId,
        GroupBy.device => v.connection.deviceId,
        GroupBy.country => v.connection.countryIso,
        GroupBy.provider => v.connection.providerId,
        GroupBy.none => null,
      };
      (out[key] ??= []).add(v);
    }
    return out;
  }
}
