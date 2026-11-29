import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import 'api_client.dart';

/// Utility for picking images and uploading them to the backend.
class ImageService {
  ImageService._();

  static final _picker = ImagePicker();

  /// Pick an image from [source] (defaults to gallery) and upload it to the
  /// backend `/upload` endpoint via multipart form data.
  ///
  /// Returns the uploaded image URL on success, or `null` if the user
  /// cancelled or the upload failed.
  static Future<String?> pickAndUpload({
    ImageSource source = ImageSource.gallery,
  }) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    final fileName = picked.name;

    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: fileName,
      ),
    });

    try {
      final response = await dio.post(
        'upload',
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
        ),
      );

      final data = response.data as Map<String, dynamic>;
      return data['url'] as String?;
    } catch (_) {
      return null;
    }
  }
}
