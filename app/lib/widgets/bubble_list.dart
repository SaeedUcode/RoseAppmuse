import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../design/spacing.dart';

// Phrase-book chrome. Single-language builds translate this in place;
// multi-locale builds rewrite it to a catalog getter.
const String _chromeNoMessagesYet = 'No messages yet';

/// Reverse-scrolled message list for chat/messaging archetype.
///
/// - Newest message at the bottom (ListView `reverse: true`).
/// - Auto-scrolls to latest on new incoming message.
/// - Day-header separators between messages on different calendar days
///   (crosses midnight correctly per local time).
/// - Optional typing-indicator row at the bottom.
/// - Pointer + screen-reader friendly.
///
/// The widget is generic over the message type so callers can pass their
/// own model (local Dart class or generated Prisma model).
///
/// ```dart
/// BubbleList<Message>(
///   messages: ref.watch(messagesProvider).value ?? [],
///   isOwn: (m) => m.authorId == currentUser.id,
///   timestampOf: (m) => m.createdAt,
///   bubbleBuilder: (m) => MessageBubble(text: m.body, isOwn: m.authorId == me),
///   isTyping: typingNow,
///   typingIndicator: TypingDots(),
/// )
/// ```
class BubbleList<T> extends StatefulWidget {
  const BubbleList({
    super.key,
    required this.messages,
    required this.isOwn,
    required this.timestampOf,
    required this.bubbleBuilder,
    this.isTyping = false,
    this.typingIndicator,
    this.emptyPlaceholder,
    this.dayHeaderBuilder,
  });

  /// Message list in CHRONOLOGICAL order (oldest first). BubbleList
  /// reverses internally for display.
  final List<T> messages;
  final bool Function(T) isOwn;
  final DateTime Function(T) timestampOf;
  final Widget Function(T) bubbleBuilder;

  final bool isTyping;
  final Widget? typingIndicator;
  final Widget? emptyPlaceholder;

  /// Optional custom day-header. Default renders a centered muted pill
  /// with locale-aware date via `formatDate`.
  final Widget Function(DateTime day)? dayHeaderBuilder;

  @override
  State<BubbleList<T>> createState() => _BubbleListState<T>();
}

class _BubbleListState<T> extends State<BubbleList<T>> {
  final _scrollController = ScrollController();
  int _lastCount = 0;

  @override
  void didUpdateWidget(covariant BubbleList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.messages.length > _lastCount) {
      // New messages arrived — scroll to latest (offset 0 in reverse mode).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
          );
        }
      });
    }
    _lastCount = widget.messages.length;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    if (widget.messages.isEmpty && !widget.isTyping) {
      return Center(
        child: widget.emptyPlaceholder ??
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                _chromeNoMessagesYet,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ),
      );
    }

    // Build the reverse-ordered item list. We flatten messages + day
    // headers into a single list, then reverse for ListView.
    final items = <Widget>[];
    DateTime? previousDay;
    for (final message in widget.messages) {
      final ts = widget.timestampOf(message);
      final day = DateTime(ts.year, ts.month, ts.day);
      if (previousDay == null || !_isSameDay(previousDay, day)) {
        items.add(
          widget.dayHeaderBuilder?.call(day) ?? _DefaultDayHeader(day: day),
        );
      }
      items.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
          child: Align(
            alignment: widget.isOwn(message) ? Alignment.centerRight : Alignment.centerLeft,
            child: widget.bubbleBuilder(message),
          ),
        ),
      );
      previousDay = day;
    }
    if (widget.isTyping && widget.typingIndicator != null) {
      items.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          child: Align(alignment: Alignment.centerLeft, child: widget.typingIndicator!),
        ),
      );
    }

    // Reverse so the latest item lands at the bottom-visible slot of the
    // reverse ListView.
    final reversed = items.reversed.toList(growable: false);
    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      itemCount: reversed.length,
      itemBuilder: (_, i) => reversed[i],
    );
  }
}

class _DefaultDayHeader extends StatelessWidget {
  const _DefaultDayHeader({required this.day});
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: AppColors.onSurface.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            formatDate(day),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ),
    );
  }
}
