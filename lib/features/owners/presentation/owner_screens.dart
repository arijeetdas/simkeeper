import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/file_storage/file_storage.dart';
import '../../../core/utilities/formatters.dart';
import '../../../core/utilities/local_date.dart';
import '../../../core/utilities/phone_utils.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/photo_crop.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/visuals.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../../countries/data/country_catalogue.dart';
import '../data/owner_repository.dart';
import '../domain/relationship_rules.dart';
import '../../analytics/domain/expense_ledger.dart';
import '../../connections/domain/connection_view.dart';
import '../../connections/presentation/widgets/connection_tile.dart';

/// Avatar that resolves the locally stored photo.
class OwnerPhoto extends ConsumerWidget {
  const OwnerPhoto(this.owner, {super.key, this.size = 44});
  final Owner? owner;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = owner?.photoPath;
    final file = path == null
        ? null
        : ref.read(fileStorageProvider).resolve(path);
    return OwnerAvatar(
      owner: owner,
      size: size,
      photoFile: file != null && file.existsSync() ? file : null,
    );
  }
}

String relationshipLabel(Owner o) => o.relationship == Relationship.self
    ? 'You'
    : (o.customRelationship?.trim().isNotEmpty ?? false)
    ? o.customRelationship!.trim()
    : o.relationship.label;

/// Makes sure "you" (the Self person) exist before adding something that
/// needs an owner. Offers to add your details when missing; returns true
/// once Self exists.
Future<bool> ensureSelf(BuildContext context, WidgetRef ref) async {
  final repo = ref.read(ownerRepositoryProvider);
  if (await repo.self() != null) return true;
  if (!context.mounted) return false;
  final add = await showAppDialog<bool>(
    context,
    title: 'Add your details first',
    message:
        'Every connection needs an owner. Add yourself first: you will be '
        'the default owner of new connections.',
    actions: [
      DialogAction('Not now', (pop) => pop(false)),
      DialogAction('Add my details', (pop) => pop(true), primary: true),
    ],
  );
  if (add != true || !context.mounted) return false;
  await context.push('/owner/new?self=1');
  return await repo.self() != null;
}

// ---------------------------------------------------------------- list

class PeopleScreen extends ConsumerStatefulWidget {
  const PeopleScreen({super.key});

  @override
  ConsumerState<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends ConsumerState<PeopleScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final owners = ref.watch(ownersProvider);
    final views =
        ref.watch(connectionViewsProvider).value ?? const <ConnectionView>[];
    final today = ref.watch(todayProvider);

    return AppPage(
      title: 'People',
      actions: [
        HeaderIconButton(
          icon: Icons.person_add_alt_1_rounded,
          tooltip: 'Add person',
          prominent: true,
          onPressed: () => context.push('/owner/new'),
        ),
      ],
      slivers: owners.when(
        loading: () => [const SliverToBoxAdapter(child: LoadingView())],
        error: (e, _) => [SliverToBoxAdapter(child: ErrorView(e))],
        data: (list) {
          if (list.isEmpty) {
            return [
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.people_outline,
                  title: 'Add the people you manage',
                  message:
                      'Start with yourself, then add family and friends whose SIMs and '
                      'broadband you keep track of.',
                  action: FilledButton.icon(
                    onPressed: () => context.push('/owner/new?self=1'),
                    icon: const Icon(Icons.person),
                    label: const Text('Add your details'),
                  ),
                ),
              ),
            ];
          }
          final q = _query.trim().toLowerCase();
          final shown = q.isEmpty
              ? list
              : list.where((o) {
                  final text = [
                    o.name,
                    relationshipLabel(o),
                    o.contactNumber ?? '',
                    o.notes ?? '',
                  ].join(' ').toLowerCase();
                  return text.contains(q);
                }).toList();
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: AppSearchField(
                  hint: 'Search people',
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
            ),
            if (q.isEmpty)
              SliverToBoxAdapter(
                child: _HouseholdSummary(
                  owners: list,
                  views: views,
                  today: today,
                ),
              ),
            if (shown.isEmpty)
              const SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.search_off,
                  title: 'No one matches',
                  message: 'Try a different name or relationship.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverLayoutBuilder(
                  builder: (context, c) {
                    // Cards flow into two columns on wide screens.
                    final columns = c.crossAxisExtent >= 700 ? 2 : 1;
                    return SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        mainAxisExtent:
                            MediaQuery.textScalerOf(context).scale(128) + 22,
                      ),
                      itemCount: shown.length,
                      itemBuilder: (context, i) => _PersonCard(
                        owner: shown[i],
                        views: views,
                        today: today,
                      ),
                    );
                  },
                ),
              ),
          ];
        },
      ),
    );
  }
}

class _HouseholdSummary extends ConsumerWidget {
  const _HouseholdSummary({
    required this.owners,
    required this.views,
    required this.today,
  });

  final List<Owner> owners;
  final List<ConnectionView> views;
  final LocalDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ledger = ExpenseLedger.fromViews(views);
    final month = ledger.total(DateRange.thisMonth(today));
    final estimate = estimatedMonthly(views);
    Widget stat(String value, String label) => Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Row(
            children: [
              stat('${owners.length}', 'People'),
              stat('${views.length}', 'Connections'),
              stat(Fmt.totals(month, empty: '—'), 'Spent this month'),
              stat(
                estimate.isEmpty ? '—' : '≈ ${Fmt.totals(estimate)}',
                'Per month',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({
    required this.owner,
    required this.views,
    required this.today,
  });

  final Owner owner;
  final List<ConnectionView> views;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final o = owner;
    final owned = views.where((v) => v.connection.ownerId == o.id).toList();
    final paidFor = views
        .where(
          (v) => v.connection.payerId == o.id && v.connection.ownerId != o.id,
        )
        .length;
    final attention = owned.where((v) => v.status.needsAttention).length;
    final est = estimatedMonthly(owned);
    final next = upcomingItems(
      owned,
      today: today,
      withinDays: 60,
      includeOverdue: false,
    ).firstOrNull;
    final accent = o.colorValue == null ? scheme.primary : Color(o.colorValue!);

    Widget pill(IconData icon, String text, {Color? color}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (color ?? scheme.onSurfaceVariant).withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color ?? scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            text,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color ?? scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/owner/${o.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: accent, width: 2),
                ),
                child: OwnerPhoto(o, size: 52),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            o.name,
                            style: theme.textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (o.isPrimary) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.verified_rounded,
                            size: 17,
                            color: scheme.primary,
                            semanticLabel: 'You',
                          ),
                        ],
                      ],
                    ),
                    Text(
                      relationshipLabel(o),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        pill(Icons.sim_card_outlined, '${owned.length}'),
                        if (paidFor > 0)
                          pill(
                            Icons.account_balance_wallet_outlined,
                            'pays $paidFor',
                          ),
                        if (attention > 0)
                          pill(
                            Icons.schedule_rounded,
                            '$attention due',
                            color: AppTheme.warning(scheme),
                          ),
                        if (!est.isEmpty)
                          pill(
                            Icons.trending_flat_rounded,
                            '≈ ${Fmt.totals(est)}/mo',
                          ),
                      ],
                    ),
                    if (next != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Next: ${next.view!.title} · ${Fmt.relative(next.date, today).toLowerCase()}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- detail

class OwnerDetailScreen extends ConsumerWidget {
  const OwnerDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owners = ref.watch(ownersProvider);
    final o = owners.value?.where((x) => x.id == id).firstOrNull;
    if (o == null) {
      return Scaffold(
        appBar: GAppBar(),
        body: owners.isLoading
            ? const LoadingView()
            : const EmptyState(
                icon: Icons.person_off,
                title: 'Person not found',
                message: 'They may have been removed.',
              ),
      );
    }
    final views =
        ref.watch(connectionViewsProvider).value ?? const <ConnectionView>[];
    final today = ref.watch(todayProvider);
    final owned = views.where((v) => v.connection.ownerId == id).toList();
    final paidFor = views
        .where((v) => v.connection.payerId == id && v.connection.ownerId != id)
        .toList();
    final ledger = ExpenseLedger.fromViews(views);
    final year = DateRange.thisYear(today);
    final ownedSpend =
        ledger.groupBy(ExpenseGroup.owner, year)[id] ?? MoneyTotals();
    final paidSpend =
        ledger.groupBy(ExpenseGroup.payer, year)[id] ?? MoneyTotals();
    final upcoming = upcomingItems(
      [...owned, ...paidFor],
      today: today,
      withinDays: 45,
    );
    final theme = Theme.of(context);

    return Scaffold(
      appBar: GAppBar(
        actions: [
          HeaderIconButton(
            icon: Icons.edit_outlined,
            tooltip: 'Edit',
            onPressed: () => context.push('/owner/$id/edit'),
          ),
          if (o.relationship != Relationship.self)
            HeaderIconButton(
              icon: Icons.delete_outline,
              tooltip: 'Delete',
              onPressed: () => deleteOwnerFlow(context, ref, o),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          Center(child: OwnerPhoto(o, size: 88)),
          const SizedBox(height: 12),
          Center(child: Text(o.name, style: theme.textTheme.headlineSmall)),
          Center(
            child: Text(
              o.relationship == Relationship.self
                  ? 'You · Owner'
                  : relationshipLabel(o),
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 8),
          SectionCard(
            title: 'This year',
            children: [
              InfoRow(
                'Spent on their connections',
                Fmt.totals(ownedSpend),
                icon: Icons.person_outline,
              ),
              InfoRow(
                'Paid by ${o.name}',
                Fmt.totals(paidSpend),
                icon: Icons.account_balance_wallet_outlined,
              ),
              InfoRow(
                'Estimated per month',
                Fmt.totals(estimatedMonthly(owned)),
                icon: Icons.trending_flat,
              ),
            ],
          ),
          if (o.contactNumber != null || o.notes != null)
            SectionCard(
              children: [
                if (o.contactNumber != null)
                  InfoRow('Contact', o.contactNumber!, icon: Icons.phone),
                if (o.notes != null)
                  InfoRow('Notes', o.notes!, icon: Icons.notes),
              ],
            ),
          if (upcoming.isNotEmpty)
            SectionCard(
              title: 'Coming up',
              children: [
                for (final u in upcoming.take(6))
                  ListTile(
                    dense: true,
                    title: Text('${u.view!.title} · ${u.kind!.verb}'),
                    subtitle: Text(
                      '${Fmt.date(u.date)} (${Fmt.relative(u.date, today).toLowerCase()})',
                    ),
                    trailing: u.amount == null
                        ? null
                        : Text(
                            '${u.isEstimate ? '≈ ' : ''}${Fmt.money(u.amount!, u.currency!)}',
                          ),
                    onTap: () => context.push('/connection/${u.view!.id}'),
                  ),
              ],
            ),
          SectionHeader(
            'Owns ${owned.length}',
            trailing: TextButton.icon(
              onPressed: () => context.push('/connection/new?owner=$id'),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
            ),
          ),
          if (owned.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('No connections registered to this person.'),
            ),
          for (final v in owned) ConnectionTile(v, showOwner: false),
          if (paidFor.isNotEmpty) ...[
            SectionHeader('Pays for ${paidFor.length} more'),
            for (final v in paidFor) ConnectionTile(v),
          ],
        ],
      ),
    );
  }
}

/// Deleting someone never deletes their connections: the user chooses to
/// move them to another person or leave them without an owner.
Future<void> deleteOwnerFlow(
  BuildContext context,
  WidgetRef ref,
  Owner o,
) async {
  final repo = ref.read(ownerRepositoryProvider);
  final usage = await repo.usage(o.id);
  if (!context.mounted) return;
  String? reassignTo;
  if (usage.owned + usage.paid > 0) {
    final choice = await showAppSheet<String>(
      context,
      ref,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SectionHeader('Remove ${o.name}?'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '${o.name} owns ${usage.owned} and pays for ${usage.paid} connection(s). '
              'Those connections and their history are kept. What should happen to them?',
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: const Text('Move them to another person'),
            onTap: () => Navigator.pop(ctx, 'move'),
          ),
          ListTile(
            leading: const Icon(Icons.person_off_outlined),
            title: const Text('Leave them without an owner'),
            onTap: () => Navigator.pop(ctx, 'unassign'),
          ),
          ListTile(
            leading: const Icon(Icons.close),
            title: const Text('Cancel'),
            onTap: () => Navigator.pop(ctx),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;
    if (choice == 'move') {
      final p = await pickOwner(
        context,
        ref,
        title: 'Move to',
        noneLabel: null,
      );
      if (p?.value == null || p!.value!.id == o.id) return;
      reassignTo = p.value!.id;
    }
  } else if (!await confirm(
    context,
    ref,
    title: 'Remove ${o.name}?',
    message: 'They have no connections.',
    confirmLabel: 'Remove',
    destructive: true,
  )) {
    return;
  }
  await repo.delete(o.id, reassignTo: reassignTo);
  if (o.photoPath != null) {
    await ref.read(fileStorageProvider).delete(o.photoPath);
  }
  if (context.mounted) {
    showSnack(context, '${o.name} removed. Connections were kept.');
    context.go('/people');
  }
}

// ---------------------------------------------------------------- form

/// Adds or edits a person. The Self person (you) is created during
/// onboarding: their relationship is fixed, and nobody else can be Self.
/// Father, Mother and Spouse can each be used once.
class OwnerFormScreen extends ConsumerStatefulWidget {
  const OwnerFormScreen({super.key, this.editId, this.asSelf = false});
  final String? editId;

  /// Opens "Your details": edits Self, or creates it when missing.
  final bool asSelf;

  @override
  ConsumerState<OwnerFormScreen> createState() => _OwnerFormScreenState();
}

class _OwnerFormScreenState extends ConsumerState<OwnerFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _custom = TextEditingController();
  final _contact = TextEditingController();
  final _notes = TextEditingController();
  Relationship? _rel;
  int? _color;
  String? _photo;
  String? _country;
  String? _editId;
  bool _isSelf = false;
  bool _loaded = false;
  bool _saving = false;
  String? _relError;
  final _newFiles = <String>[];

  static const _chooseMessage = 'Choose how this person is related to you.';

  @override
  void initState() {
    super.initState();
    final owners = ref.read(ownersProvider).value ?? const <Owner>[];
    final self = owners
        .where((o) => o.relationship == Relationship.self)
        .firstOrNull;
    _editId = widget.editId ?? (widget.asSelf ? self?.id : null);
    if (_editId == null) {
      // Creating Self is only possible while nobody is Self yet.
      _isSelf = self == null;
      _rel = _isSelf ? Relationship.self : null;
      _country = ref.read(settingsProvider).defaultCountryIso;
      _color =
          AppTheme.accentChoices[owners.length % AppTheme.accentChoices.length];
      _loaded = true;
    } else {
      final o = owners.where((x) => x.id == _editId).firstOrNull;
      if (o != null) {
        _name.text = o.name;
        _custom.text = o.customRelationship ?? '';
        _contact.text = o.contactNumber ?? '';
        _notes.text = o.notes ?? '';
        _rel = o.relationship;
        _isSelf = o.relationship == Relationship.self;
        _color = o.colorValue;
        _photo = o.photoPath;
        _country = o.countryIso;
        _loaded = true;
      }
    }
  }

  Map<Relationship, String> get _taken => OwnerRepository.takenFrom(
    ref.read(ownersProvider).value ?? const <Owner>[],
    exceptId: _editId,
  );

  String? _problem() => _rel == null
      ? _chooseMessage
      : RelationshipRules.problem(
          relationship: _rel!,
          custom: _custom.text,
          taken: _taken,
          isSelf: _isSelf,
        );

  /// Picks an image and lets the user crop it before it is used.
  Future<void> _pickPhoto() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty || !mounted) return;
    await _cropAndUse(await files.first.readAsBytes());
  }

  /// Re-frames the current photo.
  Future<void> _adjustPhoto() async {
    final path = _photo;
    if (path == null) return;
    final bytes = await ref.read(fileStorageProvider).readBytes(path);
    if (bytes == null || !mounted) return;
    await _cropAndUse(Uint8List.fromList(bytes));
  }

  Future<void> _cropAndUse(Uint8List bytes) async {
    final cropped = await cropPhoto(context, bytes);
    if (cropped == null || !mounted) return;
    final rel = await ref
        .read(fileStorageProvider)
        .writeBytes(
          cropped,
          folder: FileStorage.photosFolder,
          extension: '.png',
        );
    _newFiles.add(rel);
    setState(() => _photo = rel);
  }

  String? _t(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  String get _phoneCountry =>
      _country ?? ref.read(settingsProvider).defaultCountryIso;

  Future<void> _changeCountry() async {
    final c = await pickCountry(context, ref);
    if (c == null) return;
    setState(() {
      _country = c.iso;
      _contact.text = PhoneUtils.cleanNational(_contact.text, c.iso);
    });
  }

  Future<void> _save() async {
    final problem = _problem();
    setState(() => _relError = problem);
    if (!_form.currentState!.validate() || problem != null) return;
    setState(() => _saving = true);
    final storage = ref.read(fileStorageProvider);
    final previous = _editId == null
        ? null
        : (ref.read(ownersProvider).value ?? const <Owner>[])
              .where((o) => o.id == _editId)
              .firstOrNull;
    try {
      final id = await ref
          .read(ownerRepositoryProvider)
          .save(
            OwnersCompanion(
              id: Value(_editId ?? ''),
              name: Value(_name.text.trim()),
              relationship: Value(_rel!),
              customRelationship: Value(_isSelf ? null : _t(_custom)),
              contactNumber: Value(_t(_contact)),
              notes: Value(_t(_notes)),
              colorValue: Value(_color),
              photoPath: Value(_photo),
              countryIso: Value(_country),
              createdAt: Value(DateTime.now()),
              updatedAt: Value(DateTime.now()),
            ),
          );
      // Clean up replaced / discarded photos.
      if (previous?.photoPath != null && previous!.photoPath != _photo) {
        await storage.delete(previous.photoPath);
      }
      for (final f in _newFiles) {
        if (f != _photo) await storage.delete(f);
      }
      if (!mounted) return;
      if (_editId == null && !_isSelf) {
        context.pushReplacement('/owner/$id');
      } else {
        context.pop();
      }
    } on OwnerRuleException catch (e) {
      if (mounted) setState(() => _relError = e.message);
    } catch (e) {
      if (mounted) showSnack(context, 'Could not save: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _custom, _contact, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storage = ref.read(fileStorageProvider);
    final photoFile = _photo == null ? null : storage.resolve(_photo!);
    final country = _country == null ? null : CountryCatalogue.byIso(_country!);
    final taken = _taken;
    final title = _isSelf
        ? 'Your details'
        : _editId == null
        ? 'Add person'
        : 'Edit person';

    return FormPage(
      title: title,
      formKey: _form,
      loaded: _loaded,
      saving: _saving,
      onSave: _save,
      children: [
        FormSection(
          children: [
            Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    OwnerAvatar(
                      owner: Owner(
                        id: '',
                        name: _name.text.isEmpty ? '?' : _name.text,
                        relationship: _rel ?? Relationship.other,
                        colorValue: _color,
                        isPrimary: _isSelf,
                        createdAt: DateTime(2000),
                        updatedAt: DateTime(2000),
                      ),
                      size: 72,
                      photoFile: photoFile != null && photoFile.existsSync()
                          ? photoFile
                          : null,
                    ),
                    Positioned(
                      right: -6,
                      bottom: -6,
                      child: IconButton.filledTonal(
                        visualDensity: VisualDensity.compact,
                        tooltip: _photo == null ? 'Add photo' : 'Change photo',
                        onPressed: _pickPhoto,
                        icon: const Icon(Icons.photo_camera_outlined, size: 18),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _name,
                    autofocus: _editId == null,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: _isSelf ? 'Your name' : 'Name',
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (s) =>
                        (s ?? '').trim().isEmpty ? 'Enter a name' : null,
                  ),
                ),
              ],
            ),
            if (_photo != null)
              Wrap(
                spacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: _adjustPhoto,
                    icon: const Icon(Icons.crop_rounded, size: 16),
                    label: const Text('Adjust'),
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() => _photo = null),
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text('Remove photo'),
                  ),
                ],
              ),
          ],
        ),
        if (_isSelf)
          const Padding(
            padding: EdgeInsets.fromLTRB(6, 12, 6, 0),
            child: FormNote(
              'This is you: the owner, and the default owner of new '
              'connections.',
              icon: Icons.verified_user_outlined,
            ),
          )
        else
          FormSection(
            title: 'Relationship',
            hint: 'How is this person related to you?',
            children: [
              ChipChoice<Relationship>(
                label: 'Relationship',
                options: RelationshipRules.choosable,
                value: _rel,
                optionLabel: (r) => r.label,
                disabledReason: (r) =>
                    RelationshipRules.single.contains(r) && taken[r] != null
                    ? '${r.label} is already set for ${taken[r]}.'
                    : null,
                onChanged: (r) => setState(() {
                  _rel = r;
                  _relError = null;
                }),
              ),
              TextFormField(
                controller: _custom,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Describe it (optional)',
                  hintText: 'Grandmother, Office, Tenant…',
                  errorText: _relError,
                  errorMaxLines: 3,
                ),
                onChanged: (_) {
                  final p = _problem();
                  setState(() => _relError = p == _chooseMessage ? null : p);
                },
              ),
            ],
          ),
        if (_isSelf && _relError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
            child: Text(
              _relError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        FormSection(
          title: 'Contact',
          children: [
            TextFormField(
              controller: _contact,
              keyboardType: TextInputType.number,
              inputFormatters: [PhoneInputFormatter(_phoneCountry)],
              decoration: InputDecoration(
                labelText: 'Contact number (optional)',
                prefixIcon: DialCodePrefix(
                  countryIso: _phoneCountry,
                  onTap: _changeCountry,
                ),
              ),
            ),
            PickerField(
              label: 'Country',
              icon: Icons.public,
              value: country == null
                  ? 'Not set'
                  : '${country.flag}  ${country.name}',
              onClear: _country == null
                  ? null
                  : () => setState(() => _country = null),
              onTap: _changeCountry,
            ),
          ],
        ),
        MoreDetails(
          summary: 'Colour and notes',
          children: [
            ColorChoice(
              colors: AppTheme.accentChoices,
              value: _color,
              onChanged: (c) => setState(() => _color = c),
            ),
            TextFormField(
              controller: _notes,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes',
                prefixIcon: Icon(Icons.notes),
              ),
            ),
          ],
        ),
        if (photoFile != null && !File(photoFile.path).existsSync())
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: FormNote('The photo file is missing; choose it again.'),
          ),
      ],
    );
  }
}
