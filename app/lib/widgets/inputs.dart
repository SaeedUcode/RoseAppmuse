import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_locale.dart';
import '../theme/app_theme.dart';

/// Debounced text field with a clear-button suffix and an empty-state
/// callback. Wraps `TextField` with the plumbing every search/filter UI
/// needs.
///
/// ```dart
/// SearchField(
///   hint: 'Search products',
///   onChangedDebounced: (q) => ref.read(searchProvider.notifier).query(q),
/// )
/// ```
class SearchField extends StatefulWidget {
  final String? hint;
  final ValueChanged<String> onChangedDebounced;

  /// Milliseconds to wait after the last keystroke before firing
  /// [onChangedDebounced]. Default 300ms — fast enough to feel live,
  /// slow enough to avoid hammering the backend on every keystroke.
  final Duration debounce;
  final TextEditingController? controller;
  final bool autofocus;

  const SearchField({
    super.key,
    this.hint,
    required this.onChangedDebounced,
    this.debounce = const Duration(milliseconds: 300),
    this.controller,
    this.autofocus = false,
  });

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late final TextEditingController _controller;
  Timer? _debounceTimer;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    if (widget.controller == null) _controller.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onChanged() {
    final hasText = _controller.text.isNotEmpty;
    if (hasText != _hasText) setState(() => _hasText = hasText);
    _debounceTimer?.cancel();
    _debounceTimer = Timer(widget.debounce, () {
      widget.onChangedDebounced(_controller.text);
    });
  }

  void _clear() {
    _controller.clear();
    widget.onChangedDebounced('');
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _hasText
            ? IconButton(
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: _clear,
                tooltip: 'Clear',
              )
            : null,
        hintText: widget.hint ?? 'Search',
      ),
    );
  }
}

/// Material 3 segmented control with a value-notifier API. Works well for
/// 2-4 options; for more use a `DropdownButton` instead.
///
/// ```dart
/// SegmentedControl<String>(
///   value: _filter,
///   segments: const {
///     'all': 'All',
///     'mine': 'Mine',
///     'shared': 'Shared',
///   },
///   onChanged: (v) => setState(() => _filter = v),
/// )
/// ```
class SegmentedControl<T> extends StatelessWidget {
  final T value;
  final Map<T, String> segments;
  final ValueChanged<T> onChanged;

  const SegmentedControl({
    super.key,
    required this.value,
    required this.segments,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<T>(
      segments: [
        for (final entry in segments.entries)
          ButtonSegment<T>(value: entry.key, label: Text(entry.value)),
      ],
      selected: {value},
      onSelectionChanged: (set) => onChanged(set.first),
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: AppColors.primary,
        selectedForegroundColor: AppColors.onPrimary,
      ),
    );
  }
}

/// Locale-aware date picker that reads `appLocale` from `theme/app_locale.
/// dart` so the header, weekday labels, and button copy all render in the
/// app's language. Localised button text comes from Flutter's built-in
/// Material localisations — no need to pass `confirmText`/`cancelText`.
///
/// ```dart
/// final date = await pickDate(
///   context,
///   initial: DateTime.now(),
///   earliest: DateTime(2020),
/// );
/// ```
Future<DateTime?> pickDate(
  BuildContext context, {
  DateTime? initial,
  DateTime? earliest,
  DateTime? latest,
  String? helpText,
}) {
  final now = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: initial ?? now,
    firstDate: earliest ?? DateTime(now.year - 5),
    lastDate: latest ?? DateTime(now.year + 5),
    locale: activeLocale,
    helpText: helpText,
  );
}
