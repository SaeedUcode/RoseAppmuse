import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'common.dart' show SkeletonList;
import '../design/spacing.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds regenerate them as catalog lookups.
const String _chromeNothingHereYet = 'هنوز چیزی اینجا نیست.';
const String _chromeLoadMore = 'بارگذاری بیشتر';
const String _chromeSomethingWentWrong = 'مشکلی پیش آمد';
const String _chromeRetry = 'تلاش دوباره';
const String _chromeFailedToLoadMore = 'بارگذاری موارد بیشتر انجام نشد';
const String _chromeTapToRetry = 'برای تلاش دوباره بزنید';

/// Stable semantic hooks for tests and accessibility tooling. They deliberately
/// identify behavior rather than copy, so changing the app language cannot
/// make the template's verification suite fail.
abstract final class PaginatedListKeys {
  static const initialError = Key('paginated-list.initial-error');
  static const initialRetry = Key('paginated-list.initial-retry');
  static const loadMore = Key('paginated-list.load-more');
  static const pageError = Key('paginated-list.page-error');
  static const pageRetry = Key('paginated-list.page-retry');
}

/// Data wrapper returned by each page-fetch call.
class PaginatedData<T> {
  /// The items for this page.
  final List<T> items;

  /// Whether more pages exist after this one.
  final bool hasMore;

  const PaginatedData({required this.items, required this.hasMore});
}

/// A generic infinite-scroll list with pull-to-refresh, loading, empty, and
/// error states.
///
/// ```dart
/// PaginatedListView<Post>(
///   fetchPage: (page) => postService.getPosts(page: page),
///   itemBuilder: (post) => PostCard(post: post),
/// )
/// ```
class PaginatedListView<T> extends StatefulWidget {
  const PaginatedListView({
    super.key,
    required this.fetchPage,
    required this.itemBuilder,
    this.itemKey,
    this.collectionBuilder,
    this.emptyWidget,
    this.padding = const EdgeInsets.all(0),
  });

  /// Fetches one page of data. [page] starts at 1.
  final Future<PaginatedData<T>> Function(int page) fetchPage;

  /// Builds a widget for a single item.
  final Widget Function(T item) itemBuilder;

  /// Stable identity used to suppress rows repeated across adjacent pages.
  final Object Function(T item)? itemKey;

  /// Optional profile-owned collection composition. It receives the rendered
  /// rows plus any pagination footer, while this widget retains loading,
  /// refresh, retry, deduplication and near-end behavior.
  final Widget Function(List<Widget> children)? collectionBuilder;

  /// Shown when the first page returns zero items.
  final Widget? emptyWidget;

  /// Padding around the list.
  final EdgeInsets padding;

  @override
  State<PaginatedListView<T>> createState() => _PaginatedListViewState<T>();
}

class _PaginatedListViewState<T> extends State<PaginatedListView<T>> {
  final List<T> _items = [];
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoading = false;
  bool _isInitialLoad = true;
  String? _error;

  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchNextPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // -- Scroll detection -------------------------------------------------------

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _fetchNextPage();
    }
  }

  // -- Data fetching ----------------------------------------------------------

  Future<void> _fetchNextPage() async {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await widget.fetchPage(_currentPage);
      if (!mounted) return;
      setState(() {
        final previousLength = _items.length;
        final keyOf = widget.itemKey;
        if (keyOf == null) {
          _items.addAll(data.items);
        } else {
          final known = _items.map(keyOf).toSet();
          _items.addAll(data.items.where((item) => known.add(keyOf(item))));
        }
        // A malformed endpoint that says `hasMore` while returning no new rows
        // must not trigger an unbounded under-filled viewport request loop.
        _hasMore = data.hasMore && _items.length > previousLength;
        _currentPage++;
        _isLoading = false;
        _isInitialLoad = false;
      });
      _fetchAgainWhenViewportIsUnderfilled();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
        _isInitialLoad = false;
      });
    }
  }

  void _fetchAgainWhenViewportIsUnderfilled() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          _isLoading ||
          !_hasMore ||
          !_scrollController.hasClients) {
        return;
      }
      if (_scrollController.position.maxScrollExtent <= 0) {
        _fetchNextPage();
      }
    });
  }

  Future<void> _refresh() async {
    setState(() {
      _items.clear();
      _currentPage = 1;
      _hasMore = true;
      _error = null;
    });
    await _fetchNextPage();
  }

  // -- Build ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    // Initial loading — render a shimmer skeleton list instead of a bare
    // spinner. Feels more "shipped" because the layout doesn't jump when the
    // real data arrives; the skeleton's row shape already hints at the
    // final card size (see ShimmerLoadingCard).
    if (_isInitialLoad && _isLoading) {
      return SkeletonList(count: 6, padding: widget.padding);
    }

    // Error on initial load
    if (_items.isEmpty && _error != null) {
      return _buildError();
    }

    // Empty state
    if (_items.isEmpty && !_isLoading) {
      return widget.emptyWidget ??
          Center(
            child: Text(
              _chromeNothingHereYet,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
          );
    }

    final footer = _error != null
        ? _buildErrorFooter()
        : _hasMore
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.base),
            child: Center(
              child: _isLoading
                  ? const SizedBox(
                      width: AppSpacing.lg,
                      height: AppSpacing.lg,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    )
                  : OutlinedButton.icon(
                      key: PaginatedListKeys.loadMore,
                      onPressed: _fetchNextPage,
                      icon: const Icon(Icons.expand_more_rounded),
                      label: Text(_chromeLoadMore),
                    ),
            ),
          )
        : null;
    final children = <Widget>[
      ..._items.map(widget.itemBuilder),
      if (footer != null) footer,
    ];
    final collection =
        widget.collectionBuilder?.call(children) ??
        ListView.builder(
          controller: _scrollController,
          padding: widget.padding,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: children.length,
          itemBuilder: (_, index) => children[index],
        );

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 200) _fetchNextPage();
        return false;
      },
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refresh,
        child: collection,
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          key: PaginatedListKeys.initialError,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.error,
              size: 48,
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              _chromeSomethingWentWrong,
              style: TextStyle(
                color: AppColors.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              key: PaginatedListKeys.initialRetry,
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(_chromeRetry),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.base, horizontal: AppSpacing.lg),
      child: Column(
        key: PaginatedListKeys.pageError,
        children: [
          Text(
            _chromeFailedToLoadMore,
            style: TextStyle(color: AppColors.error, fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            key: PaginatedListKeys.pageRetry,
            onPressed: () {
              setState(() => _error = null);
              _fetchNextPage();
            },
            child: Text(_chromeTapToRetry),
          ),
        ],
      ),
    );
  }
}
