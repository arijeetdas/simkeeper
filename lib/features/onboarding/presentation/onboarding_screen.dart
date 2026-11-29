import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utilities/phone_utils.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/pickers.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../../countries/data/country_catalogue.dart';
import '../../owners/domain/relationship_rules.dart';
import 'onboarding_art.dart';

class _Feature {
  const _Feature(this.title, this.body, this.art);
  final String title;
  final String body;
  final Widget Function(double t) art;
}

final _features = <_Feature>[
  _Feature(
    'Every SIM and connection in one place',
    'Mobile SIMs, broadband, fibre and data plans for you and your family, '
        'with the devices they live in.',
    (t) => ConnectionsArt(t: t),
  ),
  _Feature(
    'Never miss a recharge',
    'See exactly how many days are left and get reminded before a plan or '
        'bill runs out.',
    (t) => RemindersArt(t: t),
  ),
  _Feature(
    'Know where the money goes',
    'Recharges, bills and payments add up to clear monthly totals, including '
        'who pays for what.',
    (t) => SpendingArt(t: t),
  ),
  _Feature(
    'Private by design',
    'Everything stays on this phone. No account, no internet, and SMS are '
        'only read when you paste or share them.',
    (t) => PrivacyArt(t: t),
  ),
];

/// One-time introduction shown on the very first launch. It ends with
/// "About you", which creates the Self person (the app's owner) before
/// the home screen opens.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final _pages = PageController();
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _contact = TextEditingController();
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );
  late String _country;
  int _page = 0;
  bool _saving = false;
  Owner? _existingSelf;

  int get _last => _features.length;

  @override
  void initState() {
    super.initState();
    _country = ref.read(settingsProvider).defaultCountryIso;
    // Someone updating from an older version may already have added
    // themselves; pre-fill from that.
    ref.read(ownerRepositoryProvider).self().then((o) {
      if (o == null || !mounted) return;
      setState(() {
        _existingSelf = o;
        if (_name.text.isEmpty) _name.text = o.name;
        if (_contact.text.isEmpty) _contact.text = o.contactNumber ?? '';
        _country = o.countryIso ?? _country;
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.of(context).disableAnimations;
    if (still) {
      _float.stop();
    } else if (!_float.isAnimating) {
      _float.repeat();
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    _name.dispose();
    _contact.dispose();
    _float.dispose();
    super.dispose();
  }

  void _go(int page) {
    FocusScope.of(context).unfocus();
    if (MediaQuery.of(context).disableAnimations) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _finish() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final contact = _contact.text.trim();
      final owners = ref.read(ownersProvider).value ?? const <Owner>[];
      await ref
          .read(ownerRepositoryProvider)
          .save(
            OwnersCompanion(
              id: Value(_existingSelf?.id ?? ''),
              name: Value(_name.text.trim()),
              relationship: const Value(Relationship.self),
              contactNumber: Value(contact.isEmpty ? null : contact),
              countryIso: Value(_country),
              colorValue: Value(
                _existingSelf?.colorValue ??
                    AppTheme.accentChoices[owners.length %
                        AppTheme.accentChoices.length],
              ),
              createdAt: Value(DateTime.now()),
              updatedAt: Value(DateTime.now()),
            ),
          );
      final currency = CountryCatalogue.byIso(_country)?.currency;
      await ref
          .read(settingsProvider.notifier)
          .update(
            (s) => s.copyWith(
              onboardingComplete: true,
              defaultCountryIso: _country,
              defaultCurrency: currency ?? s.defaultCurrency,
            ),
          );
      if (mounted) context.go('/home');
    } on OwnerRuleException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } catch (e) {
      if (mounted) showSnack(context, 'Could not save: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onLast = _page == _last;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              scheme.primaryContainer.withValues(alpha: 0.55),
              theme.scaffoldBackgroundColor,
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/icons/app/app_icon.png',
                        width: 28,
                        height: 28,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'SIMKeeper',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),

                    AnimatedOpacity(
                      opacity: onLast ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: TextButton(
                        onPressed: onLast ? null : () => _go(_last),
                        child: const Text('Skip'),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (p) => setState(() => _page = p),
                  children: [
                    for (final f in _features) _FeaturePage(f, _float),
                    _YouPage(
                      formKey: _form,
                      name: _name,
                      contact: _contact,
                      country: _country,
                      float: _float,
                      onCountry: (iso) => setState(() {
                        _country = iso;
                        _contact.text = PhoneUtils.cleanNational(
                          _contact.text,
                          iso,
                        );
                      }),
                      onSubmit: _finish,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                // Back at the left edge, page dots in the centre, Next at
                // the right edge. Both sides get the same width, so the dots
                // stay centred; buttons shrink rather than overflow.
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AnimatedOpacity(
                          opacity: _page > 0 ? 1 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: IgnorePointer(
                            ignoring: _page == 0,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: TextButton.icon(
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(0, 52),
                                  shape: const StadiumBorder(),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                ),
                                onPressed: () => _go(_page - 1),
                                icon: const Icon(Icons.arrow_back_rounded),
                                label: const Text('Back'),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Semantics(
                      label: 'Page ${_page + 1} of ${_last + 1}',
                      excludeSemantics: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i <= _last; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == _page ? 22 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: i == _page
                                    ? scheme.primary
                                    : scheme.outlineVariant,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 52),
                              shape: const StadiumBorder(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                            ),
                            onPressed: _saving
                                ? null
                                : onLast
                                ? _finish
                                : () => _go(_page + 1),
                            // Arrow after the label, pointing onward.
                            iconAlignment: IconAlignment.end,
                            icon: _saving
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(
                                    onLast
                                        ? Icons.check_rounded
                                        : Icons.arrow_forward_rounded,
                                  ),
                            label: Text(
                              onLast
                                  ? 'Get started'
                                  : _page == 0
                                  ? 'Show me'
                                  : 'Next',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Illustration above (or beside, on wide screens) a title and text.
class _Layout extends StatelessWidget {
  const _Layout({required this.art, required this.text});

  final Widget art;
  final Widget text;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth > 700 && c.maxWidth > c.maxHeight;
        if (wide) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Row(
              children: [
                Expanded(child: art),
                const SizedBox(width: 32),
                Expanded(
                  child: Center(child: SingleChildScrollView(child: text)),
                ),
              ],
            ),
          );
        }
        // The text never takes more than half the height and scrolls if it
        // still doesn't fit (small phones, large text); the illustration
        // scales down into whatever is left.
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 420,
                      maxHeight: 380,
                    ),
                    child: art,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: c.maxHeight * 0.5),
                child: SingleChildScrollView(
                  child: SizedBox(width: double.infinity, child: text),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

class _FeaturePage extends StatelessWidget {
  const _FeaturePage(this.feature, this.float);

  final _Feature feature;
  final Animation<double> float;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _Layout(
      art: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: float,
          builder: (context, _) => feature.art(float.value),
        ),
      ),
      text: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                feature.title,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              feature.body,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _YouPage extends ConsumerWidget {
  const _YouPage({
    required this.formKey,
    required this.name,
    required this.contact,
    required this.country,
    required this.float,
    required this.onCountry,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController name;
  final TextEditingController contact;
  final String country;
  final Animation<double> float;
  final ValueChanged<String> onCountry;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final c = CountryCatalogue.byIso(country);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 120,
                  child: ExcludeSemantics(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([float, name]),
                      builder: (context, _) =>
                          YouArt(t: float.value, name: name.text),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Semantics(
                  header: true,
                  child: Text(
                    'First, tell us about you',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "You'll be the owner of new connections by default. You "
                  'can add family and friends later.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  decoration: const InputDecoration(
                    labelText: 'Your name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (s) => (s ?? '').trim().isEmpty
                      ? 'Enter your name to continue'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: contact,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  textInputAction: TextInputAction.done,
                  inputFormatters: [PhoneInputFormatter(country)],
                  onFieldSubmitted: (_) => onSubmit(),
                  decoration: InputDecoration(
                    labelText: 'Your mobile number (optional)',
                    prefixIcon: DialCodePrefix(countryIso: country),
                  ),
                ),
                const SizedBox(height: 12),
                PickerField(
                  label: 'Country',
                  icon: Icons.public,
                  value: c == null ? country : '${c.flag}  ${c.name}',
                  helper: 'Sets the default country and currency',
                  onTap: () async {
                    final picked = await pickCountry(context, ref);
                    if (picked != null) onCountry(picked.iso);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
