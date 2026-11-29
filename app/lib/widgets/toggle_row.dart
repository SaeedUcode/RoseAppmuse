import 'package:flutter/material.dart';

import '../design/design.dart';

/// Settings-style switch row with leading icon, label + optional
/// description, and a trailing Switch. Tap-target spans the whole row,
/// not just the switch — matches platform-conventions for Settings UIs.
///
/// Usage:
/// ```dart
/// ToggleRow(
///   icon: Icons.notifications_outlined,
///   label: 'Push notifications',
///   description: 'Receive alerts when something needs your attention.',
///   value: _pushEnabled,
///   onChanged: (v) => setState(() => _pushEnabled = v),
/// )
/// ```
class ToggleRow extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String? description;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  const ToggleRow({
    super.key,
    this.icon,
    required this.label,
    this.description,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disabledOpacity = enabled ? 1.0 : 0.5;
    return InkWell(
      onTap: enabled ? () => onChanged(!value) : null,
      borderRadius: AppRadii.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 22,
                color: colors.onSurface.withValues(alpha: 0.7 * disabledOpacity),
              ),
              const SizedBox(width: AppSpacing.base),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: textTheme.titleMedium?.copyWith(
                      color: colors.onSurface.withValues(alpha: disabledOpacity),
                    ),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: AppSpacing.xs / 2),
                    Text(
                      description!,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurface
                            .withValues(alpha: 0.6 * disabledOpacity),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Switch(
              value: value,
              onChanged: enabled ? onChanged : null,
            ),
          ],
        ),
      ),
    );
  }
}
