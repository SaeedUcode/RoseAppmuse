// DESIGN ENGINE V2 GENERATED — recipe-owned glass home.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../data/community_repository.dart';
import '../design/design.dart';
import '../design/design_profile.dart';
import '../providers/community_provider.dart';
import '../services/api_error.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/optimized_image.dart';
import '../widgets/paginated_list.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final revision = ref.watch(communityRevisionProvider);
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [scheme.primaryContainer, scheme.surface, scheme.secondaryContainer],
          ),
        ),
        child: SafeArea(
          child: _HomeReveal(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.base),
                child: ProfileSurface(child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: AppRadii.mdAll,
                    ),
                    child: Icon(Icons.people_outline, color: scheme.onSecondaryContainer),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Semantics(header: true, child: Text('خانهٔ رزآپ',
                      style: Theme.of(context).textTheme.headlineSmall)),
                    Text('تازه‌ترین پست‌های کسانی که دنبال می‌کنی',
                      style: Theme.of(context).textTheme.bodyMedium),
                  ])),
                  IconButton(tooltip: 'کاوش در جامعه',
                    onPressed: () => context.go('/community'),
                    icon: Icon(Icons.explore_outlined, color: scheme.primary)),
                ])),
              ),
              Expanded(child: PaginatedListView<CommunityPostView>(
                key: ValueKey('home-following-$revision'),
                fetchPage: (page) => ref.read(communityProvider.notifier)
                    .browseContent(page: page, mode: 'following', query: ''),
                itemKey: (view) => view.post.id,
                padding: const EdgeInsets.all(AppSpacing.base),
                emptyWidget: RefreshIndicator(
                  onRefresh: () async => ref.read(communityProvider.notifier).refresh(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.base),
                    children: [EmptyStateCard(
                      icon: Icons.people_outline,
                      title: 'خانه منتظر دوستان توست',
                      description: 'در کاوش، افراد دلخواهت را دنبال کن تا پست‌هایشان اینجا نمایش داده شود.',
                      action: FilledButton.icon(
                        onPressed: () => context.go('/community'),
                        icon: const Icon(Icons.person_search_outlined),
                        label: const Text('پیداکردن دوستان'),
                      ),
                    )],
                  ),
                ),
                itemBuilder: (view) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.base),
                  child: _HomePostCard(view: view),
                ),
              )),
            ]),
          ),
        ),
      ),
    );
  }
}

String _feedError(Object error) => error is ApiError
    ? error.userMessage
    : 'بارگذاری انجام نشد؛ دوباره تلاش کنید.';

class _HomePostCard extends ConsumerStatefulWidget {
  const _HomePostCard({required this.view, this.detail = false});
  final CommunityPostView view;
  final bool detail;

  @override
  ConsumerState<_HomePostCard> createState() => _HomePostCardState();
}

class _HomePostCardState extends ConsumerState<_HomePostCard> {
  bool _busy = false;
  String? _error;

  Future<void> _interact(String operation, bool active) async {
    if (_busy) return;
    setState(() { _busy = true; _error = null; });
    try {
      await ref.read(communityProvider.notifier).interact({
        'operation': operation, 'postId': widget.view.post.id, 'active': active,
      });
    } catch (error) {
      if (mounted) setState(() => _error = _feedError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openPost() => Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => _HomePostDetail(id: widget.view.post.id),
  ));

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final post = view.post;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final author = post.user?.name ?? 'کاربر رزآپ';
    return ProfileSurface(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          AvatarCircle(name: author, imageUrl: post.user?.avatar),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(author, style: theme.textTheme.titleMedium),
            Text(formatDateTime(post.createdAt),
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          ])),
        ]),
        const SizedBox(height: AppSpacing.base),
        Semantics(label: 'پست از $author', button: !widget.detail,
          child: InkWell(
            borderRadius: AppRadii.mdAll,
            onTap: widget.detail ? null : _openPost,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Text(post.text, style: theme.textTheme.bodyLarge),
            ),
          )),
        if (post.media != null) ...[
          _HomeMedia(key: ValueKey(post.media!.id),
            path: post.media!.path, video: post.media!.kind == 'video'),
          const SizedBox(height: AppSpacing.md),
        ],
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
          TextButton.icon(
            onPressed: _busy ? null : () => _interact('like', !view.liked),
            icon: Icon(view.liked ? Icons.favorite : Icons.favorite_border),
            label: Text('${formatNumber(view.likes)} پسند'),
          ),
          TextButton.icon(onPressed: widget.detail ? null : _openPost,
            icon: const Icon(Icons.chat_bubble_outline),
            label: Text('${formatNumber(view.comments)} نظر')),
          TextButton.icon(
            onPressed: _busy ? null : () => _interact('save', !view.saved),
            icon: Icon(view.saved ? Icons.bookmark : Icons.bookmark_border),
            label: Text(view.saved ? 'ذخیره‌شده' : 'ذخیره'),
          ),
        ]),
        if (_error != null) Semantics(liveRegion: true,
          child: Text(_error!, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error))),
      ],
    ));
  }
}

class _HomePostDetail extends ConsumerWidget {
  const _HomePostDetail({required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final post = ref.watch(communityPostProvider(id));
    final revision = ref.watch(communityRevisionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('پست و گفت‌وگو')),
      body: SafeArea(child: post.when(
        loading: () => const SkeletonList(count: 3),
        error: (error, _) => ErrorCard(message: _feedError(error),
          onRetry: () => ref.invalidate(communityPostProvider(id))),
        data: (view) {
          Widget collection(List<Widget> comments) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.base),
            children: [
              _HomePostCard(view: view, detail: true),
              const SizedBox(height: AppSpacing.xl),
              Semantics(header: true, child: Text('نظرها',
                style: Theme.of(context).textTheme.titleLarge)),
              const SizedBox(height: AppSpacing.md),
              ...comments,
            ],
          );
          return PaginatedListView<Json>(
            key: ValueKey('home-comments-$id-$revision'),
            fetchPage: (page) => ref.read(communityProvider.notifier)
                .collection('posts/$id/comments', page),
            itemKey: (comment) => comment['id'] ?? '',
            collectionBuilder: collection,
            emptyWidget: RefreshIndicator(
              onRefresh: () async => ref.read(communityProvider.notifier).refresh(),
              child: collection([const EmptyStateCard(
                icon: Icons.chat_bubble_outline,
                title: 'هنوز نظری ثبت نشده',
                description: 'نظرهای این پست اینجا نمایش داده می‌شود.',
              )]),
            ),
            itemBuilder: (comment) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ProfileSurface(child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(jsonObject(comment['user'])['name'] as String? ?? 'کاربر رزآپ'),
                subtitle: Text(comment['text'] as String? ?? ''),
              )),
            ),
          );
        },
      )),
    );
  }
}

class _HomeMedia extends StatefulWidget {
  const _HomeMedia({super.key, required this.path, required this.video});
  final String path;
  final bool video;

  @override
  State<_HomeMedia> createState() => _HomeMediaState();
}

class _HomeMediaState extends State<_HomeMedia> with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.video) _initialize();
  }

  Future<void> _initialize() async {
    final previous = _controller;
    final controller = VideoPlayerController.networkUrl(Uri.parse(mediaUrl(widget.path)));
    _controller = controller;
    setState(() => _error = null);
    await previous?.dispose();
    try {
      await controller.initialize();
    } catch (_) {
      if (mounted && _controller == controller) {
        setState(() => _error = 'ویدئو پخش نشد؛ دوباره تلاش کنید.');
      }
    }
    if (mounted && _controller == controller) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _controller?.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.video) return OptimizedImage(
      url: mediaUrl(widget.path), aspectRatio: 4 / 3, radius: AppRadii.md);
    if (_error != null) return ErrorCard(message: _error!, onRetry: _initialize);
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const LoadingCard(message: 'آماده‌سازی ویدئو');
    }
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        if (value.hasError) return ErrorCard(
          message: 'پخش ویدئو متوقف شد؛ دوباره تلاش کنید.', onRetry: _initialize);
        return Column(children: [
          ClipRRect(borderRadius: AppRadii.mdAll,
            child: AspectRatio(
              aspectRatio: value.aspectRatio > 0 ? value.aspectRatio : 16 / 9,
              child: VideoPlayer(controller),
            )),
          TextButton.icon(
            onPressed: () async {
              try {
                if (value.isPlaying) { await controller.pause(); }
                else { await controller.play(); }
              } catch (_) {
                if (mounted) setState(() => _error = 'پخش ویدئو انجام نشد؛ دوباره تلاش کنید.');
              }
            },
            icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
            label: Text(value.isPlaying ? 'توقف ویدئو' : 'پخش ویدئو'),
          ),
        ]);
      },
    );
  }
}

class _HomeReveal extends StatelessWidget {
  const _HomeReveal({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: DesignProfileTokens.motionDuration,
      curve: DesignProfileTokens.motionCurve,
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value.clamp(0.0, 1.0).toDouble(),
        child: Transform.translate(
          offset: Offset(0, AppSpacing.base * (1 - value)), child: child),
      ),
    );
  }
}
