import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'optimized_image.dart';
import '../design/spacing.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds rewrite them to catalog getters.
const String _chromeRemoveBookmark = 'Remove bookmark';
const String _chromeBookmark = 'Bookmark';

/// Typography-first article page. Renders [article] inside
/// reading-optimized padding (24px horizontal, max 640px width on
/// tablets) with a scroll-progress indicator at the top and an
/// optional bookmark toggle in the app bar.
///
/// Use for content-reader archetype: news articles, blog posts, daily
/// digests, documentation pages.
///
/// ```dart
/// ReaderView(
///   title: post.title,
///   article: Text(post.body, style: ...),
///   isBookmarked: bookmarked,
///   onBookmarkToggled: () => ref.read(bookmarksProvider.notifier).toggle(post.id),
///   heroImageUrl: post.cover,
/// )
/// ```
class ReaderView extends StatefulWidget {
  const ReaderView({
    super.key,
    required this.title,
    required this.article,
    this.isBookmarked,
    this.onBookmarkToggled,
    this.heroImageUrl,
    this.actions = const <Widget>[],
  });

  final String title;

  /// The body of the article. Typography-primitive widgets (Text,
  /// RichText, Image) work best; wrapping in a single SingleChildScrollView
  /// is NOT needed — ReaderView provides its own scroll.
  final Widget article;

  /// When non-null, a bookmark icon appears in the app bar. True = filled,
  /// false = outlined. Omit the entire param to hide the affordance.
  final bool? isBookmarked;
  final VoidCallback? onBookmarkToggled;

  /// Optional hero image at the top of the article. Handled by
  /// `OptimizedImage` so fallbacks + shimmer work out of the box.
  final String? heroImageUrl;

  /// Extra app-bar actions (share, report, font-size sheet).
  final List<Widget> actions;

  @override
  State<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends State<ReaderView> {
  final _scrollController = ScrollController();
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateProgress);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateProgress);
    _scrollController.dispose();
    super.dispose();
  }

  void _updateProgress() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    if (max <= 0) return;
    final value = (_scrollController.offset / max).clamp(0.0, 1.0);
    if ((value - _progress).abs() > 0.005) {
      setState(() => _progress = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.title, overflow: TextOverflow.ellipsis),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        elevation: 0,
        bottom: _progress > 0
            ? PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: LinearProgressIndicator(
                  value: _progress,
                  minHeight: 2,
                  backgroundColor: Colors.transparent,
                  color: theme.colorScheme.primary,
                ),
              )
            : null,
        actions: [
          ...widget.actions,
          if (widget.isBookmarked != null)
            Semantics(
              button: true,
              label: widget.isBookmarked! ? _chromeRemoveBookmark : _chromeBookmark,
              child: IconButton(
                icon: Icon(
                  widget.isBookmarked! ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                ),
                onPressed: widget.onBookmarkToggled,
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.base),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: DefaultTextStyle.merge(
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.heroImageUrl != null) ...[
                    OptimizedImage(
                      url: widget.heroImageUrl,
                      aspectRatio: 16 / 9,
                      radius: 12,
                    ),
                    const SizedBox(height: 20),
                  ],
                  Text(
                    widget.title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.onBackground,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  widget.article,
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
