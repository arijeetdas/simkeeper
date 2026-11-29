import 'package:material_ui/material_ui.dart';

import 'common.dart';
import 'glass_ui.dart';

/// Shared building blocks for every add / edit form, so all forms look and
/// behave the same: a glass header with Save, a centred column of grouped
/// sections, and optional details folded away under "More details".

ShapeBorder _cardShape(ColorScheme scheme) => RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(22),
  side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
);

/// A whole form screen.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
    required this.onSave,
    this.saving = false,
    this.loaded = true,
    this.canSave = true,
    this.saveLabel = 'Save',
    this.actions = const [],
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final VoidCallback onSave;
  final bool saving;
  final bool loaded;
  final bool canSave;
  final String saveLabel;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GAppBar(
        title: Text(title),
        actions: [
          ...actions,
          HeaderTextButton(
            label: saveLabel,
            onPressed: loaded && !saving && canSave ? onSave : null,
            busy: saving,
          ),
        ],
      ),
      body: !loaded
          ? const LoadingView()
          : Form(
              key: formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 48),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// A titled group of fields on a soft card.
class FormSection extends StatelessWidget {
  const FormSection({
    super.key,
    this.title,
    this.hint,
    required this.children,
    this.trailing,
  });

  final String? title;
  final String? hint;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title!,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (hint != null)
                          Text(
                            hint!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          // A Material (not a plain box) so switch and checkbox rows keep
          // their ink ripples.
          Material(
            color: scheme.surfaceContainerLow,
            shape: _cardShape(scheme),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A row of choice chips for a small set of options. Options for which
/// [disabledReason] returns text are shown greyed out with that reason.
class ChipChoice<T> extends StatelessWidget {
  const ChipChoice({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.optionLabel,
    required this.onChanged,
    this.optionIcon,
    this.disabledReason,
    this.helper,
  });

  final String label;
  final List<T> options;
  final T? value;
  final String Function(T) optionLabel;
  final ValueChanged<T> onChanged;
  final IconData Function(T)? optionIcon;
  final String? Function(T)? disabledReason;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reasons = <String>{for (final o in options) ?disabledReason?.call(o)};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final o in options)
              ChoiceChip(
                showCheckmark: false,
                avatar: optionIcon == null
                    ? null
                    : Icon(optionIcon!(o), size: 18),
                label: Text(optionLabel(o)),
                selected: o == value,
                onSelected: disabledReason?.call(o) != null
                    ? null
                    : (_) => onChanged(o),
              ),
          ],
        ),
        for (final r in [?helper, ...reasons])
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 6),
            child: Text(
              r,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

/// A compact on/off row.
class ToggleRow extends StatelessWidget {
  const ToggleRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: const EdgeInsets.only(left: 4),
    dense: true,
    visualDensity: VisualDensity.compact,
    secondary: icon == null ? null : Icon(icon),
    title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
    subtitle: subtitle == null ? null : Text(subtitle!),
    value: value,
    onChanged: onChanged,
  );
}

/// Optional fields folded away until needed.
class MoreDetails extends StatefulWidget {
  const MoreDetails({
    super.key,
    required this.children,
    this.title = 'More details',
    this.summary,
    this.initiallyOpen = false,
  });

  final String title;
  final String? summary;
  final bool initiallyOpen;
  final List<Widget> children;

  @override
  State<MoreDetails> createState() => _MoreDetailsState();
}

class _MoreDetailsState extends State<MoreDetails> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: _cardShape(scheme),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: _open,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => setState(() => _open = !_open),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
                  child: Row(
                    children: [
                      Icon(Icons.tune_rounded, color: scheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (widget.summary != null)
                              Text(
                                widget.summary!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                      AnimatedRotation(
                        turns: _open ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(Icons.expand_more),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: !_open
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < widget.children.length; i++) ...[
                            if (i > 0) const SizedBox(height: 12),
                            widget.children[i],
                          ],
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A short, friendly note under a form section.
class FormNote extends StatelessWidget {
  const FormNote(this.text, {super.key, this.icon = Icons.info_outline});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

/// A highlighted result line, e.g. "Valid till 12 Jan 2027".
class ResultBanner extends StatelessWidget {
  const ResultBanner({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.error = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = error ? scheme.errorContainer : scheme.primaryContainer;
    final fg = error ? scheme.onErrorContainer : scheme.onPrimaryContainer;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bg.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: fg),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(color: fg),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A colour swatch row; null = no colour.
class ColorChoice extends StatelessWidget {
  const ColorChoice({
    super.key,
    required this.colors,
    required this.value,
    required this.onChanged,
    this.allowNone = false,
  });

  final List<int> colors;
  final int? value;
  final ValueChanged<int?> onChanged;
  final bool allowNone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget dot(int? c) {
      final selected = value == c;
      return Semantics(
        button: true,
        selected: selected,
        label: c == null ? 'No colour' : 'Colour',
        child: InkResponse(
          onTap: () => onChanged(c),
          radius: 22,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: c == null ? scheme.surfaceContainerHighest : Color(c),
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.onSurface : Colors.transparent,
                width: 2.5,
              ),
            ),
            child: c == null
                ? Icon(Icons.block, size: 16, color: scheme.onSurfaceVariant)
                : selected
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : null,
          ),
        ),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [if (allowNone) dot(null), for (final c in colors) dot(c)],
    );
  }
}
