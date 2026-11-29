import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../design/spacing.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds regenerate them as catalog lookups.
const String _chromeEditProfile = 'ویرایش پروفایل';
const String _chromeCancel = 'لغو';
const String _chromeSave = 'ذخیره';
const String _chromeChangePassword = 'تغییر رمز عبور';
const String _chromeCurrentPassword = 'رمز عبور فعلی';
const String _chromeNewPassword = 'رمز عبور جدید';
const String _chromeConfirmNewPassword = 'تأیید رمز عبور جدید';
const String _chromePleaseFillInAllFields = 'لطفاً همهٔ فیلدها را پر کنید';
const String _chromeNewPasswordMustBeAtLeast8Characters = 'رمز عبور جدید باید حداقل ۸ نویسه باشد';
const String _chromePasswordsDoNotMatch = 'رمزهای عبور یکسان نیستند';
const String _chromeCurrentPasswordIsIncorrect = 'رمز عبور فعلی نادرست است';
const String _chromeDisplayName2 = 'نام نمایشی';

/// Shows an edit-profile dialog. Returns the updated name or null if cancelled.
Future<String?> showEditProfileDialog(BuildContext context, {required String currentName}) {
  final controller = TextEditingController(text: currentName);

  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(_chromeEditProfile),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: InputDecoration(labelText: _chromeDisplayName2),
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => Navigator.of(ctx).pop(controller.text.trim()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(_chromeCancel)),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
          child: Text(_chromeSave),
        ),
      ],
    ),
  );
}

/// Shows a change-password dialog. Calls the API and returns true on success.
Future<bool> showChangePasswordDialog(BuildContext context) async {
  final currentCtrl = TextEditingController();
  final newCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();
  String? error;

  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(_chromeChangePassword),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text(error!, style: TextStyle(color: Theme.of(ctx).colorScheme.error, fontSize: 13)),
              ),
            TextField(
              controller: currentCtrl,
              obscureText: true,
              decoration: InputDecoration(labelText: _chromeCurrentPassword),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: newCtrl,
              obscureText: true,
              decoration: InputDecoration(labelText: _chromeNewPassword),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              decoration: InputDecoration(labelText: _chromeConfirmNewPassword),
              onSubmitted: (_) async {
                // Allow Enter to submit
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(_chromeCancel)),
          FilledButton(
            onPressed: () async {
              final current = currentCtrl.text;
              final newPw = newCtrl.text;
              final confirm = confirmCtrl.text;
              if (current.isEmpty || newPw.isEmpty) {
                setState(() => error = _chromePleaseFillInAllFields);
                return;
              }
              if (newPw.length < 8) {
                setState(() => error = _chromeNewPasswordMustBeAtLeast8Characters);
                return;
              }
              if (newPw != confirm) {
                setState(() => error = _chromePasswordsDoNotMatch);
                return;
              }
              try {
                await dio.post('auth/change-password', data: {
                  'currentPassword': current,
                  'newPassword': newPw,
                });
                if (ctx.mounted) Navigator.of(ctx).pop(true);
              } catch (e) {
                setState(() => error = _chromeCurrentPasswordIsIncorrect);
              }
            },
            child: const Text('Change'),
          ),
        ],
      ),
    ),
  );

  return result ?? false;
}
