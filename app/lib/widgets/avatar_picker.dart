import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/image_service.dart';
import '../theme/app_theme.dart';
import 'dialogs.dart';
import 'optimized_image.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds rewrite them to catalog getters. Label parameters
// default to null so callers omit them and the declarations decide —
// a default parameter must be const and can never carry the getter form.
const String _chromeTakePhoto = 'Take photo';
const String _chromeChooseFromLibrary = 'Choose from library';
const String _chromeRemovePhoto = 'Remove photo';
const String _chromeCouldntUploadPhoto = 'Couldn\'t upload photo';
const String _chromeProfilePhoto = 'Profile photo';

/// Tappable circular avatar with an action-sheet picker (camera / gallery /
/// remove). Handles the standard profile-photo flow so feature screens
/// don't reimplement it.
///
/// The upload is delegated to `ImageService.pickAndUpload()` which hits the
/// backend `/upload` endpoint by default. When the upload succeeds, the
/// returned URL is passed to [onUploaded] — persist it on the user's
/// profile via your auth/user provider.
///
/// ```dart
/// AvatarPicker(
///   url: user.avatar,
///   name: user.name,
///   size: 88,
///   onUploaded: (url) => ref.read(authProvider.notifier).updateProfile(avatar: url),
///   onRemoved: () => ref.read(authProvider.notifier).updateProfile(avatar: null),
/// )
/// ```
class AvatarPicker extends StatefulWidget {
  const AvatarPicker({
    super.key,
    required this.url,
    required this.name,
    this.size = 88,
    this.onUploaded,
    this.onRemoved,
    this.cameraLabel,
    this.galleryLabel,
    this.removeLabel,
    this.uploadErrorLabel,
  });

  final String? url;
  final String name;
  final double size;

  /// Called with the uploaded image URL after successful upload. Pass a
  /// callback that persists it on the user (auth provider update, API call,
  /// etc.). If null, the picker still picks but the caller must read the
  /// result separately.
  final void Function(String url)? onUploaded;

  /// Called when the user picks "Remove photo". Null hides the option.
  final VoidCallback? onRemoved;

  final String? cameraLabel;
  final String? galleryLabel;
  final String? removeLabel;
  final String? uploadErrorLabel;

  @override
  State<AvatarPicker> createState() => _AvatarPickerState();
}

class _AvatarPickerState extends State<AvatarPicker> {
  bool _uploading = false;

  Future<void> _pick(ImageSource source) async {
    setState(() => _uploading = true);
    try {
      final url = await ImageService.pickAndUpload(source: source);
      if (url != null && widget.onUploaded != null) widget.onUploaded!(url);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.uploadErrorLabel ?? _chromeCouldntUploadPhoto)),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  String get _initial => widget.name.trim().isEmpty ? '?' : widget.name.trim()[0].toUpperCase();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: _chromeProfilePhoto,
      button: true,
      child: GestureDetector(
        onTap: _uploading ? null : () => _showPicker(context),
        child: Stack(
          children: [
            Container(
              width: widget.size,
              height: widget.size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.primary.withValues(alpha: 0.15),
                border: Border.all(color: scheme.primary.withValues(alpha: 0.25), width: 2),
              ),
              child: widget.url == null || widget.url!.isEmpty
                  ? Text(
                      _initial,
                      style: TextStyle(
                        color: scheme.primary,
                        fontSize: widget.size * 0.38,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : ClipOval(
                      child: OptimizedImage(
                        url: widget.url,
                        width: widget.size,
                        height: widget.size,
                        fit: BoxFit.cover,
                      ),
                    ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: widget.size * 0.32,
                height: widget.size * 0.32,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2),
                ),
                child: _uploading
                    ? const Padding(
                        padding: EdgeInsets.all(6),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Icon(Icons.camera_alt_rounded, color: Colors.white, size: widget.size * 0.18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPicker(BuildContext context) {
    showActionSheet(context, actions: [
      ActionSheetItem(
        icon: Icons.camera_alt_rounded,
        label: widget.cameraLabel ?? _chromeTakePhoto,
        onTap: () => _pick(ImageSource.camera),
      ),
      ActionSheetItem(
        icon: Icons.photo_library_outlined,
        label: widget.galleryLabel ?? _chromeChooseFromLibrary,
        onTap: () => _pick(ImageSource.gallery),
      ),
      if (widget.onRemoved != null)
        ActionSheetItem(
          icon: Icons.delete_outline_rounded,
          label: widget.removeLabel ?? _chromeRemovePhoto,
          onTap: widget.onRemoved!,
          isDestructive: true,
        ),
    ]);
  }
}
