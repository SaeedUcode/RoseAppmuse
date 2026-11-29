// APPBUILDER-NATIVE-CAPABILITY:community.browse_content
// APPBUILDER-NATIVE-CAPABILITY:community.manage_own_posts
// APPBUILDER-NATIVE-CAPABILITY:community.manage_following
// APPBUILDER-NATIVE-CAPABILITY:community.interact
// APPBUILDER-NATIVE-CAPABILITY:community.share_post
// APPBUILDER-NATIVE-CAPABILITY:community.report_content
// APPBUILDER-NATIVE-CAPABILITY:community.administer_app
// APPBUILDER-NATIVE-CAPABILITY:navigation.home
// APPBUILDER-NATIVE-CAPABILITY:navigation.community
// APPBUILDER-NATIVE-CAPABILITY:navigation.profile
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import '../data/community_repository.dart';
import '../design/design.dart';
import '../design/design_profile.dart';
import '../l10n/appmuse_product_strings.dart';
import '../providers/community_provider.dart';
import '../providers/toast_provider.dart';
import '../services/api_error.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';
import '../widgets/inputs.dart';
import '../widgets/optimized_image.dart';
import '../widgets/paginated_list.dart';
import '../widgets/success_overlay.dart';

String _message(Object e) => e is ApiError ? e.userMessage : 'عملیات انجام نشد؛ دوباره تلاش کنید.';
String _name(Json user) => user['name'] as String? ?? 'کاربر رزآپ';
int _level(Json user) => switch (user['role'] ?? user['communityRole']) {
  'super_admin' => 3, 'senior_admin' => 2, 'admin' => 1, _ => 0,
};
String _roleLabel(dynamic role) => switch (role) {
  'super_admin' => 'مدیر کل', 'senior_admin' => 'ادمین کل', 'admin' => 'ادمین', _ => 'کاربر',
};
void _open(BuildContext context, Widget child) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => child));
}
Future<void> _confirmDelete(BuildContext context, Future<void> Function() remove) async {
  final yes = await showConfirmDialog(context, title: 'حذف دائمی محتوا؟',
    message: 'این محتوا و اطلاعات وابسته به آن برای همیشه حذف می‌شود.',
    confirmLabel: 'حذف دائمی', isDestructive: true);
  if (yes == true) await remove();
}

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});
  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  String _mode = 'all';
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final revision = ref.watch(communityRevisionProvider);
    final me = ref.watch(communityMeProvider);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppmuseProductStrings.text('feature.community.title')),
        actions: [
          if (_level(me.valueOrNull ?? {}) > 0)
            IconButton(tooltip: 'مدیریت رزآپ', icon: const Icon(Icons.admin_panel_settings_outlined),
              onPressed: () => _open(context, const _AdminPage())),
          PopupMenuButton<String>(tooltip: 'رفتن به', onSelected: (path) => context.go(path), itemBuilder: (_) => const [
            PopupMenuItem(value: '/', child: Text('خانه')),
            PopupMenuItem(value: '/community', child: Text('کاوش')),
            PopupMenuItem(value: '/profile', child: Text('پروفایل من')),
          ]),
        ],
      ),
      body: SafeArea(child: DecoratedBox(
        decoration: BoxDecoration(gradient: LinearGradient(begin: AlignmentDirectional.topStart, end: AlignmentDirectional.bottomEnd,
          colors: [scheme.primaryContainer, scheme.surface, scheme.secondaryContainer])),
        child: Column(children: [
          Padding(padding: const EdgeInsets.all(AppSpacing.base), child: ProfileSurface(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: AppRadii.mdAll),
                  child: Icon(Icons.forum_outlined, color: scheme.onSecondaryContainer)),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Semantics(header: true, child: Text('با هم، نزدیک‌تر', style: Theme.of(context).textTheme.headlineSmall)),
                  const SizedBox(height: AppSpacing.xs),
                  Text('داستانت را بگو؛ آدم‌های تازه پیدا کن.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                ])),
              ]),
              const SizedBox(height: AppSpacing.base),
              SizedBox(width: double.infinity, child: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, AppSpacing.minTapTarget)),
                onPressed: () => _open(context, const _ComposePage()),
                icon: const Icon(Icons.edit_outlined), label: const Text('پست جدید'))),
              ExpansionTile(tilePadding: EdgeInsets.zero, title: const Text('راهنمای جامعه'), children: [
                Text(AppmuseProductStrings.text('community.browse_content')),
                ref.watch(communitySettingsProvider).when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => ErrorCard(message: _message(e), onRetry: () => ref.invalidate(communitySettingsProvider)),
                  data: (data) => Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(data['introduction'] as String? ?? ''),
                      const SizedBox(height: AppSpacing.sm), Text(data['rules'] as String? ?? ''),
                    ])),
                ),
              ]),
            ]))),
          Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base), child: SearchField(
            hint: 'جست‌وجوی متن پست یا نام کاربر',
            onChangedDebounced: (q) { if (mounted) setState(() => _query = q.trim()); })),
          SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.all(AppSpacing.base), child: Row(children: [
            _filter('following', const Text('خانه · دنبال‌شده‌ها')),
            _filter('all', Text(AppmuseProductStrings.text('feature.community.nav'))),
            _filter('users', const Text('کاربران')),
            _filter('saved', const Text('ذخیره‌ها')),
            _filter('mine', const Text('پست‌های من')),
          ])),
          if (me.hasError) Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
            child: ErrorCard(message: _message(me.error!), onRetry: () => ref.invalidate(communityMeProvider))),
          Expanded(child: _mode == 'users'
            ? Column(children: [
                Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
                  child: Text(AppmuseProductStrings.text('community.manage_following'), style: Theme.of(context).textTheme.bodySmall)),
                Expanded(child: PaginatedListView<Json>(key: ValueKey('users-$_query-$revision'),
                  fetchPage: (page) => ref.read(communityProvider.notifier).collection('users', page, query: {'q': _query}),
                  itemKey: (u) => u['id'] ?? '', padding: const EdgeInsets.all(AppSpacing.base),
                  emptyWidget: _empty('کاربری پیدا نشد', 'نام دیگری را جست‌وجو کنید.'),
                  itemBuilder: (user) => _UserCard(user: user))),
              ])
            : PaginatedListView<CommunityPostView>(key: ValueKey('$_mode-$_query-$revision'),
                fetchPage: (page) => ref.read(communityProvider.notifier).browseContent(page: page, mode: _mode, query: _query),
                itemKey: (v) => v.post.id,
                padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.base, AppSpacing.sm, AppSpacing.base, AppSpacing.xxl * 2).resolve(Directionality.of(context)),
                emptyWidget: _empty(_mode == 'following' ? 'خانه منتظر دوستان توست' : 'هنوز پستی اینجا نیست',
                  _mode == 'following' ? 'در بخش کاربران، افراد دلخواهت را دنبال کن.' : 'جست‌وجو را تغییر بده یا اولین پستت را بنویس.'),
                itemBuilder: (view) => _PostCard(view: view))),
        ]),
      )),
    );
  }
  Widget _filter(String value, Widget label) => Padding(
    padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
    child: ChoiceChip(label: label, selected: _mode == value,
      avatar: Icon(switch (value) {
        'following' => Icons.people_outline,
        'users' => Icons.person_search_outlined,
        'saved' => Icons.bookmark_outline,
        'mine' => Icons.person_outline,
        _ => Icons.explore_outlined,
      }),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      onSelected: (_) => setState(() => _mode = value)));
  Widget _empty(String title, String description) => _RefreshEmpty(
    onRefresh: () async => ref.read(communityProvider.notifier).refresh(),
    child: EmptyStateCard(icon: Icons.forum_outlined, title: title, description: description,
      action: TextButton(onPressed: () => setState(() => _mode = _mode == 'following' ? 'users' : 'all'), child: const Text('کاوش در جامعه'))));
}

class _RefreshEmpty extends StatelessWidget {
  const _RefreshEmpty({required this.child, required this.onRefresh});
  final Widget child;
  final Future<void> Function() onRefresh;
  @override
  Widget build(BuildContext context) => RefreshIndicator(onRefresh: onRefresh,
    child: ListView(physics: const AlwaysScrollableScrollPhysics(), children: [child]));
}

class _InlineError extends StatelessWidget {
  const _InlineError(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Semantics(liveRegion: true, child: Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: Text(message, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error))));
}

class _Action extends ConsumerStatefulWidget {
  const _Action({required this.label, required this.run, this.icon, this.primary = false});
  final String label;
  final IconData? icon;
  final Future<void> Function() run;
  final bool primary;
  @override
  ConsumerState<_Action> createState() => _ActionState();
}
class _ActionState extends ConsumerState<_Action> {
  bool _busy = false;
  String? _error;
  Future<void> _run() async {
    if (_busy) return;
    setState(() { _busy = true; _error = null; });
    try { await widget.run(); }
    catch (e) {
      if (mounted) {
        setState(() => _error = _message(e));
        ref.read(toastProvider.notifier).error(_message(e));
      }
    } finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) {
    const style = ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget)));
    final contents = Row(mainAxisSize: MainAxisSize.min, children: [
      if (_busy) const SizedBox.square(dimension: AppSpacing.base, child: CircularProgressIndicator(strokeWidth: 2))
      else if (widget.icon != null) Icon(widget.icon),
      if (_busy || widget.icon != null) const SizedBox(width: AppSpacing.sm),
      Flexible(child: Text(widget.label)),
    ]);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (_error != null) ConstrainedBox(constraints: const BoxConstraints(maxWidth: 280), child: _InlineError(_error!)),
      Semantics(button: true, label: widget.label, child: widget.primary
        ? FilledButton(style: style, onPressed: _busy ? null : _run, child: contents)
        : TextButton(style: style, onPressed: _busy ? null : _run, child: contents)),
    ]);
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, this.url});
  final String name;
  final String? url;
  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: AppSpacing.xxl, child: url == null || url!.isEmpty
    ? CircleAvatar(backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
        child: Text(name.isEmpty ? 'ر' : name.characters.first))
    : OptimizedImage(url: mediaUrl(url), width: AppSpacing.xxl, height: AppSpacing.xxl, radius: AppRadii.full));
}

class _UserCard extends ConsumerWidget {
  const _UserCard({required this.user});
  final Json user;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(communityMeProvider).valueOrNull;
    final id = user['id'] as String? ?? '';
    final following = user['following'] == true;
    return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: ProfileSurface(child: Column(children: [
      ListTile(contentPadding: EdgeInsets.zero,
        leading: _Avatar(name: _name(user), url: user['avatar'] as String?),
        title: Text(_name(user)), subtitle: Text(user['bio'] as String? ?? ''),
        onTap: () => _open(context, _AuthorPage(id: id))),
      if (me != null && me['id'] != id) Align(alignment: AlignmentDirectional.centerEnd,
        child: _Action(label: following ? 'لغو دنبال‌کردن' : 'دنبال‌کردن', icon: following ? Icons.person_remove_outlined : Icons.person_add_outlined,
          run: () async { await ref.read(communityProvider.notifier).manageFollowing(id, !following); })),
    ])));
  }
}

class _PostCard extends ConsumerWidget {
  const _PostCard({required this.view, this.detail = false});
  final CommunityPostView view;
  final bool detail;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final post = view.post;
    final me = ref.watch(communityMeProvider).valueOrNull ?? {};
    final author = post.user?.toJson() ?? <String, dynamic>{};
    final own = me['id'] == post.userId;
    final modifiable = _level(me) > _level(author) && !own;
    final controller = ref.read(communityProvider.notifier);
    return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.base), child: ProfileSurface(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        ListTile(contentPadding: EdgeInsets.zero,
          leading: _Avatar(name: _name(author), url: post.user?.avatar),
          title: Text(_name(author), style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(formatDateTime(post.createdAt)),
          onTap: () => _open(context, _AuthorPage(id: post.userId))),
        Semantics(button: !detail, label: 'متن پست از ${_name(author)}', child: InkWell(
          borderRadius: AppRadii.mdAll,
          onTap: detail ? null : () => _open(context, _PostPage(id: post.id)),
          child: Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Text(post.text, style: Theme.of(context).textTheme.bodyLarge)))),
        if (post.media != null) Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: _Media(path: post.media!.path, video: post.media!.kind == 'video')),
        Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: [
          _Action(label: '${formatNumber(view.likes)} پسند', icon: view.liked ? Icons.favorite : Icons.favorite_border,
            run: () async { await controller.interact({'operation': 'like', 'postId': post.id, 'active': !view.liked}); }),
          TextButton.icon(onPressed: () => _open(context, _PostPage(id: post.id)), icon: const Icon(Icons.chat_bubble_outline),
            label: Text('${formatNumber(view.comments)} نظر')),
          _Action(label: view.saved ? 'ذخیره‌شده' : 'ذخیره', icon: view.saved ? Icons.bookmark : Icons.bookmark_border,
            run: () async { await controller.interact({'operation': 'save', 'postId': post.id, 'active': !view.saved}); }),
          Tooltip(message: AppmuseProductStrings.text('community.share_post'), child: _Action(label: 'اشتراک‌گذاری', icon: Icons.share_outlined,
            run: () async {
              final box = context.findRenderObject() as RenderBox?;
              final origin = box != null && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null;
              final share = await controller.sharePost(post.id);
              final text = share['text'] as String? ?? post.text;
              final url = share['url'] as String?;
              await Share.share(url == null ? text : '$text\n$url', sharePositionOrigin: origin);
            })),
          TextButton.icon(onPressed: () => _open(context, _ReportPage(postId: post.id)),
            icon: const Icon(Icons.flag_outlined), label: const Text('گزارش')),
          if (own || (modifiable && _level(me) >= 2)) TextButton.icon(
            onPressed: () => _open(context, own ? _ComposePage(existing: view) : _TextEditPage(
              title: 'ویرایش پست', initial: post.text, submit: (text) async {
                await controller.administerApp({'operation': 'edit_post', 'targetId': post.id, 'text': text});
              })), icon: const Icon(Icons.edit_outlined), label: const Text('ویرایش')),
          if (own || modifiable) _Action(label: 'حذف', icon: Icons.delete_outline,
            run: () => _confirmDelete(context, () async {
              if (own) { await controller.manageOwnPosts({'operation': 'delete', 'postId': post.id}); }
              else { await controller.administerApp({'operation': 'delete_post', 'targetId': post.id}); }
            })),
        ]),
      ])));
  }
}

class _Media extends StatefulWidget {
  const _Media({super.key, required this.path, required this.video});
  final String path;
  final bool video;
  @override
  State<_Media> createState() => _MediaState();
}
class _MediaState extends State<_Media> with WidgetsBindingObserver {
  VideoPlayerController? _video;
  String? _error;
  @override
  void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); if (widget.video) _initialize(); }
  Future<void> _initialize() async {
    final old = _video;
    final controller = VideoPlayerController.networkUrl(Uri.parse(mediaUrl(widget.path)));
    _video = controller;
    if (mounted) setState(() => _error = null);
    await old?.dispose();
    try { await controller.initialize(); }
    catch (_) { if (mounted && _video == controller) setState(() => _error = 'ویدئو پخش نشد؛ دوباره تلاش کنید.'); }
    if (mounted && _video == controller) setState(() {});
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) { if (state != AppLifecycleState.resumed) _video?.pause(); }
  @override
  void dispose() { WidgetsBinding.instance.removeObserver(this); _video?.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    if (!widget.video) return OptimizedImage(url: mediaUrl(widget.path), aspectRatio: 4 / 3, radius: AppRadii.md);
    if (_error != null) return ErrorCard(message: _error!, onRetry: _initialize);
    final controller = _video;
    if (controller == null || !controller.value.isInitialized) return const LoadingCard(message: 'آماده‌سازی ویدئو');
    return Column(children: [
      ClipRRect(borderRadius: AppRadii.mdAll, child: AspectRatio(aspectRatio: controller.value.aspectRatio > 0 ? controller.value.aspectRatio : 16 / 9,
        child: VideoPlayer(controller))),
      ValueListenableBuilder<VideoPlayerValue>(valueListenable: controller, builder: (_, value, __) => Column(children: [
        if (value.hasError) const _InlineError('پخش ویدئو متوقف شد؛ اتصال اینترنت را بررسی کنید.'),
        VideoProgressIndicator(controller, allowScrubbing: true, padding: const EdgeInsets.symmetric(vertical: AppSpacing.md)),
        _Action(label: value.isPlaying ? 'توقف ویدئو' : 'پخش ویدئو', icon: value.isPlaying ? Icons.pause : Icons.play_arrow,
          run: () async { if (value.isPlaying) { await controller.pause(); } else { await controller.play(); } }),
      ])),
    ]);
  }
}

class _ComposePage extends ConsumerStatefulWidget {
  const _ComposePage({this.existing});
  final CommunityPostView? existing;
  @override
  ConsumerState<_ComposePage> createState() => _ComposePageState();
}
class _ComposePageState extends ConsumerState<_ComposePage> {
  final _form = GlobalKey<FormState>();
  late final _text = TextEditingController(text: widget.existing?.post.text ?? '');
  late Json? _media = widget.existing?.post.media?.toJson();
  bool _busy = false;
  String? _error;
  @override
  void dispose() { _text.dispose(); super.dispose(); }
  Future<void> _upload(bool video) async {
    if (_busy) return;
    setState(() { _busy = true; _error = null; });
    try {
      final media = await ref.read(communityProvider.notifier).uploadMedia(video);
      if (mounted && media != null) setState(() => _media = media);
    } catch (e) { if (mounted) setState(() => _error = _message(e)); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() { _busy = true; _error = null; });
    try {
      await ref.read(communityProvider.notifier).manageOwnPosts({
        'operation': widget.existing == null ? 'create' : 'update',
        if (widget.existing != null) 'postId': widget.existing!.post.id,
        'text': _text.text.trim(), 'mediaId': _media?['id'],
      });
      if (!mounted) return;
      await showSuccessOverlay(context, message: 'پست ذخیره شد');
      if (mounted) Navigator.of(context).pop();
    } catch (e) { if (mounted) setState(() => _error = _message(e)); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) => KeyboardAwareScaffold(
    appBar: AppBar(title: Text(widget.existing == null ? 'پست جدید' : 'ویرایش پست')),
    body: SafeArea(child: Form(key: _form, child: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
      ProfileDetailSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(header: true, child: Text('داستان امروزت چیست؟', style: Theme.of(context).textTheme.headlineSmall)),
        const SizedBox(height: AppSpacing.md), Text(AppmuseProductStrings.text('community.manage_own_posts')),
      ])),
      const SizedBox(height: AppSpacing.xl),
      ValidatedTextField(controller: _text, label: 'متن پست', maxLines: 6, maxLength: 5000, enabled: !_busy,
        validator: (v) => v == null || v.trim().isEmpty ? 'متن پست را وارد کنید' : null),
      const SizedBox(height: AppSpacing.base),
      if (_media != null) ...[
        _Media(key: ValueKey(_media!['id']), path: _media!['path'] as String? ?? '', video: _media!['kind'] == 'video'),
        TextButton.icon(onPressed: _busy ? null : () => setState(() => _media = null), icon: const Icon(Icons.close), label: const Text('حذف پیوست')),
      ],
      Wrap(spacing: AppSpacing.md, children: [
        TextButton.icon(onPressed: _busy ? null : () => _upload(false), icon: const Icon(Icons.photo_outlined), label: const Text('انتخاب عکس')),
        TextButton.icon(onPressed: _busy ? null : () => _upload(true), icon: const Icon(Icons.videocam_outlined), label: const Text('انتخاب ویدئو')),
      ]),
      Text('عکس یا ویدئوی MP4 تا ۳۰ مگابایت', style: Theme.of(context).textTheme.bodySmall),
      if (_error != null) _InlineError(_error!),
      const SizedBox(height: AppSpacing.xl),
      FilledButton.icon(onPressed: _busy ? null : _save, icon: _busy
        ? const SizedBox.square(dimension: AppSpacing.lg, child: CircularProgressIndicator(strokeWidth: 2))
        : const Icon(Icons.send_outlined), label: Text(_busy ? 'در حال انجام…' : 'ذخیرهٔ پست')),
    ]))));
}

class _PostPage extends ConsumerStatefulWidget {
  const _PostPage({required this.id});
  final String id;
  @override
  ConsumerState<_PostPage> createState() => _PostPageState();
}
class _PostPageState extends ConsumerState<_PostPage> {
  final _comment = TextEditingController();
  bool _busy = false;
  String? _error;
  @override
  void dispose() { _comment.dispose(); super.dispose(); }
  Future<void> _send() async {
    if (_busy) return;
    if (_comment.text.trim().isEmpty) { setState(() => _error = 'متن نظر را وارد کنید'); return; }
    setState(() { _busy = true; _error = null; });
    try {
      await ref.read(communityProvider.notifier).interact({'operation': 'comment', 'postId': widget.id, 'text': _comment.text.trim()});
      _comment.clear();
    } catch (e) { if (mounted) setState(() => _error = _message(e)); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) {
    final data = ref.watch(communityPostProvider(widget.id));
    final revision = ref.watch(communityRevisionProvider);
    return Scaffold(appBar: AppBar(title: const Text('پست و گفت‌وگو')), body: SafeArea(child: data.when(
      loading: () => const SkeletonList(count: 3),
      error: (e, _) => ErrorCard(message: _message(e), onRetry: () => ref.invalidate(communityPostProvider(widget.id))),
      data: (view) => Column(children: [
        Expanded(child: PaginatedListView<Json>(key: ValueKey('${widget.id}-$revision'),
          fetchPage: (page) => ref.read(communityProvider.notifier).collection('posts/${widget.id}/comments', page),
          itemKey: (item) => item['id'] ?? '',
          collectionBuilder: (children) => ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(AppSpacing.base),
            children: [_PostCard(view: view, detail: true), Text(AppmuseProductStrings.text('community.interact')),
              const SizedBox(height: AppSpacing.xl), ...children]),
          emptyWidget: _RefreshEmpty(onRefresh: () async => ref.read(communityProvider.notifier).refresh(),
            child: Padding(padding: const EdgeInsets.all(AppSpacing.base), child: Column(children: [
              _PostCard(view: view, detail: true), Text(AppmuseProductStrings.text('community.interact')),
              const EmptyStateCard(icon: Icons.chat_bubble_outline, title: 'اولین نظر را بنویس', description: 'گفت‌وگو با یک جمله شروع می‌شود.'),
            ]))),
          itemBuilder: (comment) => _CommentCard(comment: comment, postId: widget.id))),
        Padding(padding: const EdgeInsets.all(AppSpacing.base), child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (_error != null) _InlineError(_error!),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: Semantics(label: 'متن نظر', child: TextField(controller: _comment, enabled: !_busy,
              maxLength: 5000, minLines: 1, maxLines: 4, decoration: const InputDecoration(labelText: 'نظر شما')))),
            IconButton(tooltip: 'ثبت نظر', onPressed: _busy ? null : _send,
              icon: _busy ? const SizedBox.square(dimension: AppSpacing.lg, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send_outlined)),
          ]),
        ])),
      ]),
    )));
  }
}

class _CommentCard extends ConsumerWidget {
  const _CommentCard({required this.comment, required this.postId});
  final Json comment;
  final String postId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = jsonObject(comment['user']);
    final me = ref.watch(communityMeProvider).valueOrNull ?? {};
    final own = me['id'] == comment['userId'];
    final canModerate = _level(me) > _level(user) && !own;
    final controller = ref.read(communityProvider.notifier);
    return Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm), child: ProfileSurface(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        ListTile(contentPadding: EdgeInsets.zero, leading: _Avatar(name: _name(user), url: user['avatar'] as String?),
          title: Text(_name(user)), subtitle: Text(comment['text'] as String? ?? ''),
          onTap: () => _open(context, _AuthorPage(id: comment['userId'] as String? ?? ''))),
        Wrap(children: [
          TextButton(onPressed: () => _open(context, _ReportPage(commentId: comment['id'] as String?)), child: const Text('گزارش نظر')),
          if (canModerate && _level(me) >= 2) TextButton(onPressed: () => _open(context, _TextEditPage(
            title: 'ویرایش نظر', initial: comment['text'] as String? ?? '', submit: (text) async {
              await controller.administerApp({'operation': 'edit_comment', 'targetId': comment['id'], 'text': text});
            })), child: const Text('ویرایش نظر')),
          if (own || canModerate) _Action(label: 'حذف نظر', icon: Icons.delete_outline,
            run: () => _confirmDelete(context, () async {
              if (own) { await controller.interact({'operation': 'delete_comment', 'postId': postId, 'commentId': comment['id']}); }
              else { await controller.administerApp({'operation': 'delete_comment', 'targetId': comment['id']}); }
            })),
        ]),
      ])));
  }
}

class _AuthorPage extends ConsumerWidget {
  const _AuthorPage({required this.id});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(communityProfileProvider(id));
    final revision = ref.watch(communityRevisionProvider);
    return Scaffold(appBar: AppBar(title: const Text('پروفایل نویسنده')), body: SafeArea(child: user.when(
      loading: () => const SkeletonList(count: 4),
      error: (e, _) => ErrorCard(message: _message(e), onRetry: () => ref.invalidate(communityProfileProvider(id))),
      data: (profile) {
        Widget header() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(header: true, child: _UserCard(user: profile)),
          Text(AppmuseProductStrings.text('community.manage_following'), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.md),
          Wrap(spacing: AppSpacing.base, children: [
            for (final field in const {'followers': 'دنبال‌کننده', 'following': 'دنبال‌شونده', 'posts': 'پست'}.entries)
              Chip(label: Text('${formatNumber(jsonObject(profile['_count'])[field.key] as num? ?? 0)} ${field.value}')),
          ]),
          const SizedBox(height: AppSpacing.xl),
        ]);
        return PaginatedListView<CommunityPostView>(key: ValueKey('$id-$revision'),
          fetchPage: (page) => ref.read(communityProvider.notifier).browseContent(page: page, mode: 'all', query: '', authorId: id),
          itemKey: (v) => v.post.id,
          collectionBuilder: (children) => ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(AppSpacing.base),
            children: [header(), ...children]),
          emptyWidget: _RefreshEmpty(onRefresh: () async => ref.read(communityProvider.notifier).refresh(),
            child: Padding(padding: const EdgeInsets.all(AppSpacing.base), child: Column(children: [header(),
              const EmptyStateCard(icon: Icons.article_outlined, title: 'هنوز پستی منتشر نشده', description: 'پست‌های این نویسنده اینجا نمایش داده می‌شود.'),
            ]))), itemBuilder: (view) => _PostCard(view: view));
      },
    )));
  }
}

class _ReportPage extends ConsumerStatefulWidget {
  const _ReportPage({this.postId, this.commentId});
  final String? postId;
  final String? commentId;
  @override
  ConsumerState<_ReportPage> createState() => _ReportPageState();
}
class _ReportPageState extends ConsumerState<_ReportPage> {
  final _reason = TextEditingController();
  final _form = GlobalKey<FormState>();
  @override
  void dispose() { _reason.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => KeyboardAwareScaffold(appBar: AppBar(title: const Text('گزارش تخلف')),
    body: SafeArea(child: Form(key: _form, child: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
      Semantics(header: true, child: ProfileStateView(title: 'کمک به امنیت جامعه', message: AppmuseProductStrings.text('community.report_content'))),
      const SizedBox(height: AppSpacing.xl),
      ValidatedTextField(controller: _reason, label: 'دلیل گزارش', maxLines: 5, maxLength: 1000,
        validator: (v) => (v?.trim().length ?? 0) < 3 ? 'دلیل گزارش را با حداقل سه حرف بنویسید' : null),
      const SizedBox(height: AppSpacing.xl),
      _Action(label: 'ثبت گزارش', icon: Icons.flag_outlined, primary: true, run: () async {
        if (!_form.currentState!.validate()) return;
        await ref.read(communityProvider.notifier).reportContent({
          if (widget.postId != null) 'postId': widget.postId,
          if (widget.commentId != null) 'commentId': widget.commentId,
          'reason': _reason.text.trim(),
        });
        if (!context.mounted) return;
        await showSuccessOverlay(context, message: 'گزارش برای بررسی ثبت شد');
        if (context.mounted) Navigator.of(context).pop();
      }),
    ]))));
}

class _TextEditPage extends StatefulWidget {
  const _TextEditPage({required this.title, required this.initial, required this.submit});
  final String title;
  final String initial;
  final Future<void> Function(String text) submit;
  @override
  State<_TextEditPage> createState() => _TextEditPageState();
}
class _TextEditPageState extends State<_TextEditPage> {
  late final _text = TextEditingController(text: widget.initial);
  final _form = GlobalKey<FormState>();
  @override
  void dispose() { _text.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => KeyboardAwareScaffold(appBar: AppBar(title: Text(widget.title)),
    body: SafeArea(child: Form(key: _form, child: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
      Semantics(header: true, child: ProfileStateView(title: widget.title, message: 'تغییرات مدیریتی همراه هویت شما ثبت می‌شود.')),
      const SizedBox(height: AppSpacing.xl),
      ValidatedTextField(controller: _text, label: 'متن', maxLines: 8, maxLength: 5000,
        validator: (v) => v == null || v.trim().isEmpty ? 'متن را وارد کنید' : null),
      const SizedBox(height: AppSpacing.xl),
      _Action(primary: true, label: 'ذخیرهٔ تغییرات', icon: Icons.check, run: () async {
        if (!_form.currentState!.validate()) return;
        await widget.submit(_text.text.trim());
        if (!context.mounted) return;
        await showSuccessOverlay(context, message: 'تغییرات ذخیره شد');
        if (context.mounted) Navigator.of(context).pop();
      }),
    ]))));
}

class _AdminPage extends ConsumerStatefulWidget {
  const _AdminPage();
  @override
  ConsumerState<_AdminPage> createState() => _AdminPageState();
}
class _AdminPageState extends ConsumerState<_AdminPage> {
  String _tab = 'reports';
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final me = ref.watch(communityMeProvider);
    final revision = ref.watch(communityRevisionProvider);
    return Scaffold(appBar: AppBar(title: const Text('مدیریت رزآپ')), body: SafeArea(child: me.when(
      loading: () => const SkeletonList(count: 3),
      error: (e, _) => ErrorCard(message: _message(e), onRetry: () => ref.invalidate(communityMeProvider)),
      data: (actor) {
        final level = _level(actor);
        if (level == 0) return const ErrorCard(message: 'به بخش مدیریت دسترسی ندارید.');
        return Column(children: [
          Padding(padding: const EdgeInsets.all(AppSpacing.base), child: Semantics(header: true, child: ProfileSurface(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_roleLabel(actor['role']), style: Theme.of(context).textTheme.titleLarge),
              ExpansionTile(tilePadding: EdgeInsets.zero, title: const Text('اختیارات و محدودیت‌ها'), children: [
                Text(AppmuseProductStrings.text('community.administer_app')),
                Text(AppmuseProductStrings.text('admin.hierarchy')),
                Text(AppmuseProductStrings.text(level == 3 ? 'admin.superuser' : level == 2 ? 'admin.senior' : 'admin.junior')),
                Text(AppmuseProductStrings.text('admin.protection')),
                Text(AppmuseProductStrings.text('admin.secrets')),
              ]),
            ])))),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base), child: Row(children: [
            for (final tab in {'reports': 'گزارش‌ها', if (level >= 2) 'users': 'کاربران', if (level == 3) ...{'audit': 'سوابق', 'settings': 'معرفی و قوانین'}}.entries)
              Padding(padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm), child: ChoiceChip(label: Text(tab.value), selected: _tab == tab.key,
                onSelected: (_) => setState(() => _tab = tab.key))),
          ]))),
          if (_tab == 'users') Padding(padding: const EdgeInsets.all(AppSpacing.base), child: SearchField(hint: 'جست‌وجوی نام کاربر',
            onChangedDebounced: (q) { if (mounted) setState(() => _query = q.trim()); })),
          Expanded(child: _tab == 'settings' ? const _AdminSettings() : PaginatedListView<Json>(
            key: ValueKey('admin-$_tab-$_query-$revision'),
            fetchPage: (page) => ref.read(communityProvider.notifier).adminCollection(_tab, page, _query),
            itemKey: (item) => item['id'] ?? '', padding: const EdgeInsets.all(AppSpacing.base),
            emptyWidget: _RefreshEmpty(onRefresh: () async => ref.read(communityProvider.notifier).refresh(),
              child: const EmptyStateCard(icon: Icons.fact_check_outlined, title: 'موردی برای نمایش نیست', description: 'با دریافت اطلاعات جدید، این بخش به‌روز می‌شود.')),
            itemBuilder: (item) => _tab == 'reports' ? _ReportCard(report: item, actor: actor)
              : _tab == 'users' ? _AdminUserCard(user: item, actor: actor) : _AuditCard(audit: item))),
        ]);
      },
    )));
  }
}

class _ReportCard extends ConsumerWidget {
  const _ReportCard({required this.report, required this.actor});
  final Json report;
  final Json actor;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final post = jsonObject(report['post']);
    final comment = jsonObject(report['comment']);
    final content = comment.isNotEmpty ? comment : post;
    final target = jsonObject(content['user']);
    final allowed = content.isNotEmpty && _level(actor) > _level(target) && actor['id'] != content['userId'];
    final pending = report['status'] == 'pending';
    final controller = ref.read(communityProvider.notifier);
    return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.base), child: ProfileSurface(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(report['reason'] as String? ?? '', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Text(content['text'] as String? ?? 'محتوا قبلاً حذف شده است.'),
        Text('نویسنده: ${_name(target)}', style: Theme.of(context).textTheme.bodySmall),
        Chip(label: Text(switch (report['status']) { 'resolved' => 'رسیدگی‌شده', 'dismissed' => 'ردشده', _ => 'در انتظار بررسی' })),
        if (post.isNotEmpty) TextButton(onPressed: () => _open(context, _PostPage(id: post['id'] as String? ?? '')), child: const Text('مشاهدهٔ پست')),
        if (pending) Wrap(spacing: AppSpacing.sm, children: [
          if (allowed) _Action(label: 'حذف محتوای متخلف', icon: Icons.delete_outline, run: () => _confirmDelete(context, () async {
            await controller.administerApp({'operation': 'resolve_report', 'targetId': report['id']});
          })),
          if (allowed && _level(actor) >= 2) TextButton(onPressed: () => _open(context, _TextEditPage(
            title: comment.isNotEmpty ? 'ویرایش نظر' : 'ویرایش پست', initial: content['text'] as String? ?? '', submit: (text) async {
              await controller.administerApp({'operation': comment.isNotEmpty ? 'edit_comment' : 'edit_post', 'targetId': content['id'], 'text': text});
            })), child: const Text('ویرایش محتوا')),
          _Action(label: 'رد گزارش', icon: Icons.close, run: () async {
            await controller.administerApp({'operation': 'dismiss_report', 'targetId': report['id']});
          }),
        ]),
      ])));
  }
}

class _AdminUserCard extends ConsumerWidget {
  const _AdminUserCard({required this.user, required this.actor});
  final Json user;
  final Json actor;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(communityProvider.notifier);
    return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.base), child: ProfileSurface(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        ListTile(contentPadding: EdgeInsets.zero, leading: _Avatar(name: _name(user), url: user['avatar'] as String?),
          title: Text(_name(user)), subtitle: Text('${_roleLabel(user['role'])} · ${user['isBanned'] == true ? 'مسدود' : 'فعال'}'),
          onTap: () => _open(context, _AuthorPage(id: user['id'] as String? ?? ''))),
        if (user['manageable'] == true) ...[
          Wrap(spacing: AppSpacing.sm, children: [
            TextButton.icon(onPressed: () => _open(context, _AdminProfileEdit(user: user)), icon: const Icon(Icons.edit_outlined), label: const Text('ویرایش پروفایل')),
            _Action(label: user['isBanned'] == true ? 'رفع مسدودی' : 'مسدودکردن', icon: Icons.block_outlined, run: () async {
              await controller.administerApp({'operation': 'ban', 'targetId': user['id'], 'banned': user['isBanned'] != true});
            }),
          ]),
          if (_level(actor) == 3) Wrap(spacing: AppSpacing.sm, children: [
            for (final role in const ['user', 'admin', 'senior_admin'])
              if (role != user['role']) _Action(label: 'تعیین نقش ${_roleLabel(role)}', icon: Icons.manage_accounts_outlined, run: () async {
                await controller.administerApp({'operation': 'role', 'targetId': user['id'], 'role': role});
              }),
          ]),
        ] else const Text('مدیریت حساب هم‌سطح، بالاتر یا حساب خود مجاز نیست.'),
      ])));
  }
}

class _AdminProfileEdit extends ConsumerStatefulWidget {
  const _AdminProfileEdit({required this.user});
  final Json user;
  @override
  ConsumerState<_AdminProfileEdit> createState() => _AdminProfileEditState();
}
class _AdminProfileEditState extends ConsumerState<_AdminProfileEdit> {
  late final _nameField = TextEditingController(text: _name(widget.user));
  late final _bio = TextEditingController(text: widget.user['bio'] as String? ?? '');
  final _form = GlobalKey<FormState>();
  late String? _avatar = widget.user['avatar'] as String?;
  bool _uploading = false;
  String? _error;
  @override
  void dispose() { _nameField.dispose(); _bio.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => KeyboardAwareScaffold(appBar: AppBar(title: const Text('ویرایش پروفایل کاربر')),
    body: SafeArea(child: Form(key: _form, child: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
      Semantics(header: true, child: ProfileStateView(title: _name(widget.user), message: 'فقط اطلاعات عمومی پروفایل قابل تغییر است.')),
      const SizedBox(height: AppSpacing.xl),
      ValidatedTextField(controller: _nameField, label: 'نام نمایشی', maxLength: 80,
        validator: (v) => v == null || v.trim().isEmpty ? 'نام را وارد کنید' : null),
      const SizedBox(height: AppSpacing.base),
      ValidatedTextField(controller: _bio, label: 'معرفی کوتاه', maxLines: 3, maxLength: 500),
      const SizedBox(height: AppSpacing.base),
      _Avatar(name: _nameField.text, url: _avatar),
      _Action(label: 'انتخاب تصویر', icon: Icons.photo_outlined, run: () async {
        setState(() { _uploading = true; _error = null; });
        try {
          final media = await ref.read(communityProvider.notifier).uploadMedia(false);
          if (mounted && media != null) setState(() => _avatar = media['path'] as String?);
        } finally { if (mounted) setState(() => _uploading = false); }
      }),
      TextButton(onPressed: _uploading ? null : () => setState(() => _avatar = null), child: const Text('حذف تصویر')),
      if (_error != null) _InlineError(_error!),
      if (!_uploading) _Action(label: 'ذخیرهٔ پروفایل', icon: Icons.check, primary: true, run: () async {
        if (!_form.currentState!.validate()) return;
        await ref.read(communityProvider.notifier).administerApp({'operation': 'update_profile', 'targetId': widget.user['id'],
          'name': _nameField.text.trim(), 'bio': _bio.text.trim(), 'avatar': _avatar});
        if (!context.mounted) return;
        await showSuccessOverlay(context, message: 'پروفایل ذخیره شد');
        if (context.mounted) Navigator.of(context).pop();
      }),
    ]))));
}

class _AuditCard extends StatelessWidget {
  const _AuditCard({required this.audit});
  final Json audit;
  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(audit['createdAt'] as String? ?? '');
    final labels = {'update_profile': 'ویرایش پروفایل', 'ban': 'تغییر مسدودی', 'role': 'تغییر نقش',
      'edit_post': 'ویرایش پست', 'delete_post': 'حذف پست', 'edit_comment': 'ویرایش نظر', 'delete_comment': 'حذف نظر',
      'resolve_report': 'رسیدگی به گزارش', 'dismiss_report': 'رد گزارش', 'update_settings': 'تغییر قوانین و معرفی'};
    return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: ProfileSurface(child: ListTile(
      leading: Icon(Icons.history, color: Theme.of(context).colorScheme.secondary),
      title: Text(labels[audit['action']] ?? 'اقدام مدیریتی'),
      subtitle: Text('${_name(jsonObject(audit['user']))}${date == null ? '' : '\n${formatDateTime(date)}'}'),
    )));
  }
}

class _AdminSettings extends ConsumerWidget {
  const _AdminSettings();
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(communityAdminSettingsProvider).when(
    loading: () => const SkeletonList(count: 2),
    error: (e, _) => ErrorCard(message: _message(e), onRetry: () => ref.invalidate(communityAdminSettingsProvider)),
    data: (settings) => _SettingsEditor(initial: settings),
  );
}
class _SettingsEditor extends ConsumerStatefulWidget {
  const _SettingsEditor({required this.initial});
  final Json initial;
  @override
  ConsumerState<_SettingsEditor> createState() => _SettingsEditorState();
}
class _SettingsEditorState extends ConsumerState<_SettingsEditor> {
  late final _introduction = TextEditingController(text: widget.initial['introduction'] as String? ?? '');
  late final _rules = TextEditingController(text: widget.initial['rules'] as String? ?? '');
  final _form = GlobalKey<FormState>();
  @override
  void dispose() { _introduction.dispose(); _rules.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Form(key: _form, child: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
    ValidatedTextField(controller: _introduction, label: 'معرفی عمومی رزآپ', maxLines: 3, maxLength: 1000,
      validator: (v) => v == null || v.trim().isEmpty ? 'معرفی را وارد کنید' : null),
    const SizedBox(height: AppSpacing.xl),
    ValidatedTextField(controller: _rules, label: 'قوانین جامعه', maxLines: 6, maxLength: 5000,
      validator: (v) => v == null || v.trim().isEmpty ? 'قوانین را وارد کنید' : null),
    const SizedBox(height: AppSpacing.xl),
    _Action(label: 'ذخیرهٔ معرفی و قوانین', icon: Icons.check, primary: true, run: () async {
      if (!_form.currentState!.validate()) return;
      await ref.read(communityProvider.notifier).administerApp({'operation': 'update_settings', 'introduction': _introduction.text.trim(), 'rules': _rules.text.trim()});
      if (context.mounted) ref.read(toastProvider.notifier).success('معرفی و قوانین ذخیره شد');
    }),
  ]));
}
