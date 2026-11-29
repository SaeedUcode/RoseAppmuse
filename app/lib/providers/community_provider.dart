import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/community_repository.dart';
import '../widgets/paginated_list.dart';

final communityRepositoryProvider = Provider((ref) => CommunityRepository());
final communityRevisionProvider = StateProvider((ref) => 0);
final communityMeProvider = FutureProvider.autoDispose<Json>((ref) {
  ref.watch(communityRevisionProvider);
  return ref.watch(communityRepositoryProvider).get('me');
});
final communitySettingsProvider = FutureProvider.autoDispose<Json>((ref) {
  ref.watch(communityRevisionProvider);
  return ref.watch(communityRepositoryProvider).get('settings');
});
final communityProfileProvider = FutureProvider.autoDispose.family<Json, String>((ref, id) {
  ref.watch(communityRevisionProvider);
  return ref.watch(communityRepositoryProvider).get('users/$id');
});
final communityPostProvider = FutureProvider.autoDispose.family<CommunityPostView, String>((ref, id) async {
  ref.watch(communityRevisionProvider);
  return CommunityPostView(await ref.watch(communityRepositoryProvider).get('posts/$id'));
});
final communityAdminSettingsProvider = FutureProvider.autoDispose<Json>((ref) {
  return ref.watch(communityRepositoryProvider).action('administer_app', {'operation': 'settings'});
});
final communityProvider = StateNotifierProvider<CommunityController, AsyncValue<void>>((ref) => CommunityController(ref));
class CommunityController extends StateNotifier<AsyncValue<void>> {
  CommunityController(this.ref) : super(const AsyncData(null));
  final Ref ref;
  CommunityRepository get repo => ref.read(communityRepositoryProvider);
  void refresh() => ref.read(communityRevisionProvider.notifier).state++;
  Future<Json> _mutate(Future<Json> Function() operation) async {
    try {
      final result = await operation();
      refresh();
      return result;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
  Future<PaginatedData<CommunityPostView>> browseContent({required int page, required String mode, required String query, String? authorId}) => repo.browseContent(page: page, mode: mode, query: query, authorId: authorId);
  Future<PaginatedData<Json>> collection(String path, int page, {Json? query}) => repo.collection(path, page, query: query);
  Future<PaginatedData<Json>> adminCollection(String operation, int page, String query) => repo.adminCollection(operation, page, query);
  Future<Json> manageOwnPosts(Json data) => _mutate(() => repo.action('manage_own_posts', data));
  Future<Json> manageFollowing(String userId, bool following) => _mutate(() => repo.action('manage_following', {'userId': userId, 'following': following}));
  Future<Json> interact(Json data) => _mutate(() => repo.action('interact', data));
  Future<Json> reportContent(Json data) => _mutate(() => repo.action('report_content', data));
  Future<Json> administerApp(Json data) => _mutate(() => repo.action('administer_app', data));
  Future<Json> sharePost(String id) => repo.get('posts/$id/share');
  Future<Json> updateProfile(Json data) => _mutate(() => repo.updateProfile(data));
  Future<Json?> uploadMedia(bool video) => repo.uploadMedia(video: video);
}
