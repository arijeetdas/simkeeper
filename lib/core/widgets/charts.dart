import 'package:material_ui/material_ui.dart';

/// Chart widgets drawn with CustomPaint (no chart dependency).
///
/// Following the data-viz method used for this app:
/// * one series per chart → no legend box; the title names it;
/// * thin bars, 4px rounded data-ends anchored to the baseline, 2px gaps;
/// * recessive grid; text in text colours, never the series colour;
/// * tap / hover to inspect a value, and a table view is always available.

/// Single-series vertical bar chart (e.g. monthly spending in one currency).
class TrendBarChart extends StatefulWidget {
  const TrendBarChart({
    super.key,
    required this.labels,
    required this.values,
    required this.formatValue,
    this.height = 180,
    this.semanticTitle = 'Chart',
  });

  final List<String> labels;
  final List<int> values;
  final String Function(int) formatValue;
  final double height;
  final String semanticTitle;

  @override
  State<TrendBarChart> createState() => _TrendBarChartState();
}

class _TrendBarChartState extends State<TrendBarChart> {
  int? _selected;
  bool _table = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final values = widget.values;
    final max = values.fold<int>(0, (m, v) => v > m ? v : m);
    final selected = _selected;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                selected == null
                    ? 'Tap a bar to see its value'
                    : '${widget.labels[selected]}: ${widget.formatValue(values[selected])}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: selected == null
                      ? scheme.onSurfaceVariant
                      : scheme.onSurface,
                  fontWeight: selected == null ? null : FontWeight.w600,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _table = !_table),
              icon: Icon(
                _table ? Icons.bar_chart : Icons.table_rows_outlined,
                size: 18,
              ),
              label: Text(_table ? 'Chart' : 'Table'),
            ),
          ],
        ),
        if (_table)
          Table(
            columnWidths: const {1: IntrinsicColumnWidth()},
            children: [
              for (var i = 0; i < values.length; i++)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(widget.labels[i]),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        widget.formatValue(values[i]),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
            ],
          )
        else
          Semantics(
            label:
                '${widget.semanticTitle}. '
                '${[for (var i = 0; i < values.length; i++) '${widget.labels[i]} ${widget.formatValue(values[i])}'].join(', ')}',
            child: SizedBox(
              height: widget.height,
              child: LayoutBuilder(
                builder: (context, c) {
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) {
                      if (values.isEmpty) return;
                      final slot = c.maxWidth / values.length;
                      final i = (d.localPosition.dx / slot).floor().clamp(
                        0,
                        values.length - 1,
                      );
                      setState(() => _selected = _selected == i ? null : i);
                    },
                    child: CustomPaint(
                      size: Size(c.maxWidth, widget.height),
                      painter: _BarsPainter(
                        values: values,
                        labels: widget.labels,
                        max: max,
                        selected: selected,
                        bar: scheme.primary,
                        barMuted: scheme.primary.withValues(alpha: 0.35),
                        grid: scheme.outlineVariant.withValues(alpha: 0.5),
                        text: scheme.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.values,
    required this.labels,
    required this.max,
    required this.selected,
    required this.bar,
    required this.barMuted,
    required this.grid,
    required this.text,
  });

  final List<int> values;
  final List<String> labels;
  final int max;
  final int? selected;
  final Color bar;
  final Color barMuted;
  final Color grid;
  final Color text;

  @override
  void paint(Canvas canvas, Size size) {
    const labelH = 20.0;
    final chartH = size.height - labelH;
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final f in [0.0, 0.5, 1.0]) {
      final y = chartH - chartH * f;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    if (values.isEmpty) return;
    final slot = size.width / values.length;
    final barW = (slot * 0.56).clamp(4.0, 28.0);
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      final h = max == 0 ? 0.0 : (v / max) * (chartH - 6);
      final x = slot * i + (slot - barW) / 2;
      if (h > 0) {
        final r = RRect.fromRectAndCorners(
          Rect.fromLTWH(x, chartH - h, barW, h),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        );
        canvas.drawRRect(
          r,
          Paint()..color = selected == null || selected == i ? bar : barMuted,
        );
      }
      // Label every bar when few, otherwise every other one.
      if (values.length <= 7 || i % 2 == 0 || i == values.length - 1) {
        final tp = TextPainter(
          text: TextSpan(
            text: labels[i],
            style: TextStyle(fontSize: 10.5, color: text),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: slot + 8);
        tp.paint(canvas, Offset(slot * i + (slot - tp.width) / 2, chartH + 5));
      }
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.values != values ||
      old.selected != selected ||
      old.bar != bar ||
      old.max != max;
}

/// One row of a ranked distribution.
class RankedItem {
  const RankedItem({
    required this.label,
    required this.value,
    required this.valueText,
    this.leading,
  });

  final String label;
  final num value;
  final String valueText;
  final Widget? leading;
}

/// Horizontal ranked bars with direct labels and values: readable as a
/// table and as a chart at once.
class RankedBars extends StatelessWidget {
  const RankedBars({super.key, required this.items, this.maxItems = 6});

  final List<RankedItem> items;
  final int maxItems;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sorted = [...items]..sort((a, b) => b.value.compareTo(a.value));
    var shown = sorted;
    if (sorted.length > maxItems) {
      final rest = sorted.skip(maxItems - 1);
      shown = [
        ...sorted.take(maxItems - 1),
        RankedItem(
          label: 'Other (${rest.length})',
          value: rest.fold<num>(0, (s, i) => s + i.value),
          valueText: '${rest.length} more',
        ),
      ];
    }
    final max = shown.fold<num>(0, (m, i) => i.value > m ? i.value : m);
    return Column(
      children: [
        for (final item in shown)
          Semantics(
            label: '${item.label}: ${item.valueText}',
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  if (item.leading != null) ...[
                    item.leading!,
                    const SizedBox(width: 8),
                  ],
                  SizedBox(
                    width: 104,
                    child: Text(
                      item.label,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final w = max == 0
                            ? 0.0
                            : c.maxWidth * (item.value / max);
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            height: 10,
                            width: w < 4 && item.value > 0 ? 4 : w,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(4),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(item.valueText, style: theme.textTheme.labelLarge),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Segment of a status split; status colours always ship with icon + label.
class StatusSegment {
  const StatusSegment(this.label, this.count, this.color, this.icon);
  final String label;
  final int count;
  final Color color;
  final IconData icon;
}

/// Horizontal 100% bar for a few states, with a labelled legend.
class StatusSplitBar extends StatelessWidget {
  const StatusSplitBar({super.key, required this.segments});

  final List<StatusSegment> segments;

  @override
  Widget build(BuildContext context) {
    final total = segments.fold<int>(0, (s, x) => s + x.count);
    final visible = segments.where((s) => s.count > 0).toList();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 12,
            child: total == 0
                ? Container(color: theme.colorScheme.surfaceContainerHighest)
                : Row(
                    children: [
                      for (var i = 0; i < visible.length; i++) ...[
                        if (i > 0) const SizedBox(width: 2),
                        Expanded(
                          flex: visible[i].count,
                          child: Container(color: visible[i].color),
                        ),
                      ],
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            for (final s in segments)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(s.icon, size: 15, color: s.color),
                  const SizedBox(width: 4),
                  Text(
                    '${s.label} ${s.count}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
