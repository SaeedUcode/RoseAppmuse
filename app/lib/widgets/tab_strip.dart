import 'package:flutter/material.dart';

import '../design/design.dart';

/// Material 3 TabBar wrapper that snaps to the design-system spacing +
/// radii. Use when a screen has 2-5 sibling sections.
///
/// Usage:
/// ```dart
/// DefaultTabController(
///   length: 3,
///   child: Column(children: [
///     TabStrip(tabs: ['Today', 'Week', 'All']),
///     Expanded(child: TabBarView(children: [...])),
///   ]),
/// )
/// ```
class TabStrip extends StatelessWidget {
  final List<String> tabs;
  final List<IconData>? icons;
  final EdgeInsetsGeometry? padding;
  final bool isScrollable;

  const TabStrip({
    super.key,
    required this.tabs,
    this.icons,
    this.padding,
    this.isScrollable = false,
  })  : assert(tabs.length >= 2, 'TabStrip needs at least 2 tabs'),
        assert(icons == null || icons.length == tabs.length,
            'icons must be null or match tabs length');

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: AppSpacing.base),
      child: TabBar(
        isScrollable: isScrollable,
        tabAlignment: isScrollable ? TabAlignment.start : TabAlignment.fill,
        labelColor: colors.primary,
        unselectedLabelColor: colors.onSurface.withValues(alpha: 0.6),
        indicatorColor: colors.primary,
        indicatorSize: TabBarIndicatorSize.label,
        indicatorWeight: 3,
        dividerColor: Colors.transparent, // allow-color-literal: hide TabBar's underline divider; use Container border above instead
        tabs: List.generate(tabs.length, (i) {
          final label = tabs[i];
          final icon = icons?[i];
          return Tab(
            icon: icon != null ? Icon(icon, size: 18) : null,
            iconMargin: icon != null
                ? const EdgeInsets.only(bottom: AppSpacing.xs)
                : EdgeInsets.zero,
            text: label,
          );
        }),
      ),
    );
  }
}

/// Pill-style segmented control alternative for ≤4 mutually-exclusive
/// options where TabBar feels too heavy. Selection state is controlled
/// by the parent.
///
/// Usage:
/// ```dart
/// SegmentedStrip<String>(
///   segments: [('day', 'Day'), ('week', 'Week'), ('month', 'Month')],
///   selected: 'day',
///   onChanged: (v) => setState(() => _filter = v),
/// )
/// ```
class SegmentedStrip<T> extends StatelessWidget {
  final List<(T value, String label)> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  const SegmentedStrip({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  }) : assert(segments.length >= 2 && segments.length <= 5,
            'SegmentedStrip works best with 2-5 segments');

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: AppRadii.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: segments.map((seg) {
          final isSelected = seg.$1 == selected;
          return AnimatedContainer(
            duration: AppMotion.quick,
            curve: AppMotion.standardCurve,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs / 2),
            decoration: BoxDecoration(
              color: isSelected ? colors.primary : Colors.transparent, // allow-color-literal: transparent fill is intentional non-selected state
              borderRadius: AppRadii.pill,
            ),
            child: Material(
              color: Colors.transparent, // allow-color-literal: paint comes from AnimatedContainer above
              child: InkWell(
                onTap: () => onChanged(seg.$1),
                borderRadius: AppRadii.pill,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.base,
                    vertical: AppSpacing.sm,
                  ),
                  child: Text(
                    seg.$2,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? colors.onPrimary : colors.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
