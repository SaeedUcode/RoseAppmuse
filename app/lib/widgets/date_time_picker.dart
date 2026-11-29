import 'package:flutter/material.dart';

import '../design/design.dart';

/// Tap-to-pick date field, themed to match other AppTextFields.
/// `value` may be null (no date selected). `onChanged` is called with
/// the user's selection or null if they cancel.
class AppDatePickerField extends StatelessWidget {
  final String label;
  final String? hint;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final IconData icon;

  const AppDatePickerField({
    super.key,
    required this.label,
    this.hint,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.icon = Icons.calendar_today_outlined,
  });

  String _format(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? now,
      firstDate: firstDate ?? DateTime(now.year - 100),
      lastDate: lastDate ?? DateTime(now.year + 10),
    );
    onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _pick(context),
      borderRadius: AppRadii.lgAll,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, size: 20),
        ),
        child: Text(
          value != null ? _format(value!) : '',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}

/// Tap-to-pick time field, themed to match other AppTextFields.
class AppTimePickerField extends StatelessWidget {
  final String label;
  final String? hint;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?> onChanged;
  final IconData icon;

  const AppTimePickerField({
    super.key,
    required this.label,
    this.hint,
    required this.value,
    required this.onChanged,
    this.icon = Icons.access_time_outlined,
  });

  String _format(BuildContext context, TimeOfDay t) =>
      MaterialLocalizations.of(context).formatTimeOfDay(t);

  Future<void> _pick(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: value ?? TimeOfDay.now(),
    );
    onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _pick(context),
      borderRadius: AppRadii.lgAll,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, size: 20),
        ),
        child: Text(
          value != null ? _format(context, value!) : '',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}

/// Combined date + time row for booking-style flows where both are
/// always entered together.
class AppDateTimeRow extends StatelessWidget {
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String dateLabel;
  final String timeLabel;

  const AppDateTimeRow({
    super.key,
    required this.value,
    required this.onChanged,
    this.dateLabel = 'Date',
    this.timeLabel = 'Time',
  });

  @override
  Widget build(BuildContext context) {
    final date = value;
    final time =
        date != null ? TimeOfDay(hour: date.hour, minute: date.minute) : null;
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: AppDatePickerField(
            label: dateLabel,
            value: date,
            onChanged: (d) {
              if (d == null) return;
              onChanged(DateTime(
                d.year,
                d.month,
                d.day,
                date?.hour ?? 0,
                date?.minute ?? 0,
              ));
            },
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          flex: 2,
          child: AppTimePickerField(
            label: timeLabel,
            value: time,
            onChanged: (t) {
              if (t == null || date == null) return;
              onChanged(DateTime(
                date.year,
                date.month,
                date.day,
                t.hour,
                t.minute,
              ));
            },
          ),
        ),
      ],
    );
  }
}
