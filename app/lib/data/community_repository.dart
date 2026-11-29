import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../config.dart';
import '../models/community_post.dart';
import '../services/api_client.dart';
import '../services/api_error.dart';
import '../widgets/paginated_list.dart';

typedef Json = Map<String, dynamic>;
Json jsonObject(dynamic data) => data is Json ? data : <String, dynamic>{};
List<Json> jsonItems(dynamic data) => (jsonObject(data)['items'] as List? ?? []).whereType<Json>().toList();
String mediaUrl(String? value) {
  if (value == null || value.isEmpty) return '';
  if (Uri.tryParse(value)?.hasScheme ?? false) return value;
  return Uri.parse(AppConfig.apiUrl).resolve(value.replaceFirst(RegExp(r'^/'), '')).toString();
}

class CommunityPostView {
  CommunityPostView(Json json)
      : post = CommunityPost.fromJson(json),
        likes = (jsonObject(json['_count'])['reactions'] as num? ?? 0).toInt(),
        comments = (jsonObject(json['_count'])['comments'] as num? ?? 0).toInt();
  final CommunityPost post;
  final int likes;
  final int comments;
  bool get liked => post.reactions.isNotEmpty;
  bool get saved => post.bookmarks.isNotEmpty;
}

class CommunityRepository {
  Future<T> _call<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } catch (e) {
      final error = ApiError.fromException(e);
      String message = 'ارتباط برقرار نشد؛ اتصال اینترنت را بررسی و دوباره تلاش کنید.';
      if (e is DioException && e.response != null) {
        message = jsonObject(e.response?.data)['error'] as String? ?? 'درخواست انجام نشد؛ دوباره تلاش کنید.';
        if (e.response?.statusCode == 403) message = 'اجازهٔ انجام این عملیات را ندارید.';
        if (e.response?.statusCode == 401) message = 'برای ادامه دوباره وارد شوید.';
        if ((e.response?.statusCode ?? 0) >= 500) message = 'سرور موقتاً پاسخ نمی‌دهد؛ دوباره تلاش کنید.';
      }
      throw ApiError(kind: error.kind, userMessage: message, statusCode: error.statusCode);
    }
  }

  Future<Json> get(String path, [Json? query]) => _call(() async {
    final response = await dio.get<dynamic>('community/$path', queryParameters: query);
    return jsonObject(response.data);
  });
  Future<Json> action(String name, Json data) => _call(() async {
    final response = await dio.post<dynamic>('community/actions/$name', data: data);
    return jsonObject(response.data);
  });
  Future<PaginatedData<CommunityPostView>> browseContent({required int page, required String mode, required String query, String? authorId}) async {
    final response = await get('', {'page': page, 'mode': mode, 'q': query, if (authorId != null) 'authorId': authorId});
    return PaginatedData(items: jsonItems(response).map(CommunityPostView.new).toList(), hasMore: response['hasMore'] == true);
  }
  Future<PaginatedData<Json>> collection(String path, int page, {Json? query}) async {
    final response = await get(path, {'page': page, ...?query});
    return PaginatedData(items: jsonItems(response), hasMore: response['hasMore'] == true);
  }
  Future<PaginatedData<Json>> adminCollection(String operation, int page, String query) async {
    final response = await action('administer_app', {'operation': operation, 'page': page, 'q': query});
    return PaginatedData(items: jsonItems(response), hasMore: response['hasMore'] == true);
  }
  Future<Json> updateProfile(Json data) => _call(() async {
    final response = await dio.patch<dynamic>('community/profile', data: data);
    return jsonObject(response.data);
  });
  Future<Json?> uploadMedia({required bool video}) => _call(() async {
    final picker = ImagePicker();
    final file = video
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(source: ImageSource.gallery, maxWidth: 1920, imageQuality: 85);
    if (file == null) return null;
    if (await file.length() > 30 * 1024 * 1024) {
      throw const ApiError(kind: ApiErrorKind.validation, userMessage: 'حجم فایل نباید بیشتر از ۳۰ مگابایت باشد.');
    }
    final data = FormData.fromMap({'file': MultipartFile.fromBytes(await file.readAsBytes(), filename: file.name)});
    final response = await dio.post<dynamic>('community/media', data: data);
    return jsonObject(response.data);
  });
}
