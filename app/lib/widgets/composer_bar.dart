import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../design/spacing.dart';

// Phrase-book chrome. Single-language builds translate this in place;
// multi-locale builds rewrite it to a catalog getter.
const String _chromeSendMessage = 'Send message';

/// Chat message composer with text field + optional attachment buttons
/// + send button. Handles the async-send lifecycle so the caller
/// doesn't have to:
///
/// - Field stays editable during send (optimistic-UI friendly).
/// - Send button shows a spinner while the `onSend` future is pending.
/// - On success, the text field is cleared automatically.
/// - On failure, the text stays so the user can retry.
/// - Empty/whitespace-only text disables the send button.
///
/// ```dart
/// ComposerBar(
///   onSend: (text) async {
///     await ref.read(messagesProvider.notifier).send(conversationId, text);
///   },
///   attachments: [
///     IconButton(icon: Icon(Icons.photo), onPressed: _pickImage),
///   ],
///   placeholder: 'Message #general…',
/// )
/// ```
class ComposerBar extends StatefulWidget {
  const ComposerBar({
    super.key,
    required this.onSend,
    this.placeholder,
    this.attachments = const <Widget>[],
    this.maxLines = 6,
    this.minLines = 1,
  });

  /// Called with the trimmed text when the user hits send. Must return
  /// a Future so the UI can show progress; throw to keep the text field
  /// populated for retry.
  final Future<void> Function(String text) onSend;

  final String? placeholder;
  final List<Widget> attachments;
  final int maxLines;
  final int minLines;

  @override
  State<ComposerBar> createState() => _ComposerBarState();
}

class _ComposerBarState extends State<ComposerBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _sending = false;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final has = _controller.text.trim().isNotEmpty;
    if (has != _hasText) setState(() => _hasText = has);
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await widget.onSend(text);
      if (mounted) {
        _controller.clear();
        _focus.requestFocus();
      }
    } catch (_) {
      // Leave text in place so the user can retry. Caller should surface
      // the error via toast/banner separately.
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 0,
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ...widget.attachments,
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  minLines: widget.minLines,
                  maxLines: widget.maxLines,
                  textInputAction: TextInputAction.newline,
                  enabled: !_sending,
                  style: theme.textTheme.bodyMedium,
                  decoration: InputDecoration(
                    hintText: widget.placeholder,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide.none,
                    ),
                    fillColor: AppColors.onSurface.withValues(alpha: 0.05),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.base, vertical: 10),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Semantics(
                button: true,
                label: _chromeSendMessage,
                child: IconButton(
                  onPressed: _hasText && !_sending ? _send : null,
                  icon: _sending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          Icons.send_rounded,
                          color: _hasText ? theme.colorScheme.primary : AppColors.textSecondary,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
