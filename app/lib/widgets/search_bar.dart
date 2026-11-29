import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../design/spacing.dart';

/// Reusable search bar with debounced input.
///
/// ```dart
/// AppSearchBar(
///   hintText: 'Search items...',
///   onSearch: (query) => doSearch(query),
/// )
/// ```
class AppSearchBar extends StatefulWidget {
  const AppSearchBar({
    super.key,
    required this.onSearch,
    this.hintText = 'Search...',
    this.debounceMs = 300,
  });

  /// Called with the current text after the debounce period.
  final ValueChanged<String> onSearch;

  /// Placeholder text shown when the field is empty.
  final String hintText;

  /// Debounce duration in milliseconds (default 300ms).
  final int debounceMs;

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      Duration(milliseconds: widget.debounceMs),
      () => widget.onSearch(value.trim()),
    );
  }

  void _clear() {
    _controller.clear();
    _debounce?.cancel();
    widget.onSearch('');
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: _onChanged,
      style: const TextStyle(color: AppColors.onSurface),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.surface,
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textSecondary,
        ),
        suffixIcon: ListenableBuilder(
          listenable: _controller,
          builder: (_, __) {
            if (_controller.text.isEmpty) return const SizedBox.shrink();
            return IconButton(
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
              ),
              onPressed: _clear,
            );
          },
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: AppSpacing.base, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.onSurface.withValues(alpha: 0.1),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }
}
