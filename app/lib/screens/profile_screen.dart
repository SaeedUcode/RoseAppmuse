// DESIGN ENGINE V2 GENERATED — recipe-owned profile presentation
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/app_config.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../services/api_client.dart';
import '../design/spacing.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds regenerate them as catalog lookups.
const String _chromeProfile = 'پروفایل';
const String _chromeManageYourAccount = 'مدیریت حساب کاربری';
const String _chromeEditName = 'ویرایش نام';
const String _chromeDisplayName = 'نام نمایشی';
const String _chromeYourName = 'نام شما';
const String _chromeNameUpdated = 'نام به‌روزرسانی شد';
const String _chromeCouldNotUpdateName = 'به‌روزرسانی نام انجام نشد';
const String _chromeChangePassword = 'تغییر رمز عبور';
const String _chromeCurrentPassword = 'رمز عبور فعلی';
const String _chromeEnterCurrentPassword = 'رمز عبور فعلی را وارد کنید';
const String _chromeNewPassword = 'رمز عبور جدید';
const String _chromeEnterNewPassword = 'رمز عبور جدید را وارد کنید';
const String _chromePasswordMustBeAtLeast8Characters = 'رمز عبور باید حداقل ۸ نویسه باشد';
const String _chromePasswordChangedSuccessfully = 'رمز عبور با موفقیت تغییر کرد';
const String _chromeCurrentPasswordIsIncorrect = 'رمز عبور فعلی نادرست است';
const String _chromeUpdatePassword = 'به‌روزرسانی رمز عبور';
const String _chromeSettings = 'تنظیمات';
const String _chromeLogout = 'خروج';
const String _chromeYourAccount = 'حساب شما';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  bool _isEditingName = false;
  bool _showPasswordSection = false;
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogout() async {
    await ref.read(authProvider.notifier).logout();
    if (mounted) {
      context.go('/auth/login');
    }
  }

  InputDecoration _glassInput({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: AppColors.onGlass.withValues(alpha: 0.7)),
      hintStyle: TextStyle(color: AppColors.onGlass.withValues(alpha: 0.3)),
      prefixIcon: Icon(icon, color: AppColors.onGlass.withValues(alpha: 0.6), size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.onGlass.withValues(alpha: 0.08),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.onGlass.withValues(alpha: 0.12), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.onGlass.withValues(alpha: 0.3), width: 1),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.error.withValues(alpha: 0.6), width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.error, width: 1),
      ),
      errorStyle: TextStyle(color: AppColors.error),
    );
  }

  Widget _glassCard({required Widget child, EdgeInsets? padding}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.onGlass.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.onGlass.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    final user = authState is Authenticated ? authState.user : null;
    final userName = user?.name ?? _chromeYourAccount;
    final userEmail = user?.email ?? '';
    final userAvatar = user?.avatar;

    if (!_isEditingName) {
      _nameController.text = userName;
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            // Darkened stops (not the raw brand pair): ~35 onGlass (white)
            // texts/icons paint on this backdrop — the raw primary→secondary
            // gradient collapses to ~1.7:1 on a light palette (round-2 review).
            colors: [AppColors.glassGradientStart, AppColors.glassGradientEnd],
          ),
        ),
        child: Stack(
          children: [
            // ── Decorative Blurred Orbs ─────────────────────────
            Positioned(
              top: -80,
              right: -50,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.4),
                      AppColors.primary.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 120,
              left: -70,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.secondary.withValues(alpha: 0.3),
                      AppColors.secondary.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 300,
              right: -30,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.onGlass.withValues(alpha: 0.1),
                      AppColors.onGlass.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),

            // ── Main Content ────────────────────────────────────
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  children: [
                    const SizedBox(height: 40),

                    // ── Header ──────────────────────────────────────
                    Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.onGlass.withValues(alpha: 0.9),
                      size: 40,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _chromeProfile,
                      style: TextStyle(
                        color: AppColors.onGlass,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _chromeManageYourAccount,
                      style: TextStyle(
                        color: AppColors.onGlass.withValues(alpha: 0.6),
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // ── Avatar & Info Glass Card ────────────────────
                    _glassCard(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        children: [
                          // Avatar with glass ring
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.xs),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.onGlass.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            child: AvatarCircle(
                              name: userName,
                              radius: 44,
                              imageUrl: userAvatar,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.base),
                          Text(
                            userName,
                            style: const TextStyle(
                              color: AppColors.onGlass,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            userEmail,
                            style: TextStyle(
                              color: AppColors.onGlass.withValues(alpha: 0.6),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),

                    // ── Edit Name Glass Card ────────────────────────
                    _glassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _chromeEditName,
                            style: TextStyle(
                              color: AppColors.onGlass.withValues(alpha: 0.9),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.base),
                          TextFormField(
                            controller: _nameController,
                            style: const TextStyle(color: AppColors.onGlass),
                            onTap: () =>
                                setState(() => _isEditingName = true),
                            onFieldSubmitted: (_) =>
                                setState(() => _isEditingName = false),
                            decoration: _glassInput(
                              label: _chromeDisplayName,
                              hint: _chromeYourName,
                              icon: Icons.badge_outlined,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  Icons.check_rounded,
                                  color: AppColors.onGlass.withValues(alpha: 0.7),
                                  size: 20,
                                ),
                                onPressed: () {
                                  final newName = _nameController.text.trim();
                                  setState(() => _isEditingName = false);
                                  if (newName.isEmpty) return;
                                  ref.read(authProvider.notifier).updateProfile(name: newName).then((_) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(_chromeNameUpdated)),
                                      );
                                    }
                                  }).catchError((_) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(_chromeCouldNotUpdateName)),
                                      );
                                    }
                                  });
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),

                    // ── Change Password Glass Card ──────────────────
                    _glassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          GestureDetector(
                            onTap: () => setState(() =>
                                _showPasswordSection = !_showPasswordSection),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _chromeChangePassword,
                                  style: TextStyle(
                                    color: AppColors.onGlass.withValues(alpha: 0.9),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Icon(
                                  _showPasswordSection
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: AppColors.onGlass.withValues(alpha: 0.6),
                                  size: 22,
                                ),
                              ],
                            ),
                          ),
                          if (_showPasswordSection) ...[
                            const SizedBox(height: 20),
                            TextFormField(
                              controller: _currentPasswordController,
                              obscureText: _obscureCurrentPassword,
                              style: const TextStyle(color: AppColors.onGlass),
                              decoration: _glassInput(
                                label: _chromeCurrentPassword,
                                hint: _chromeEnterCurrentPassword,
                                icon: Icons.lock_outline,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureCurrentPassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: AppColors.onGlass.withValues(alpha: 0.5),
                                    size: 20,
                                  ),
                                  onPressed: () => setState(() =>
                                      _obscureCurrentPassword =
                                          !_obscureCurrentPassword),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.base),
                            TextFormField(
                              controller: _newPasswordController,
                              obscureText: _obscureNewPassword,
                              style: const TextStyle(color: AppColors.onGlass),
                              decoration: _glassInput(
                                label: _chromeNewPassword,
                                hint: _chromeEnterNewPassword,
                                icon: Icons.lock_reset_outlined,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureNewPassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: AppColors.onGlass.withValues(alpha: 0.5),
                                    size: 20,
                                  ),
                                  onPressed: () => setState(() =>
                                      _obscureNewPassword =
                                          !_obscureNewPassword),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: BackdropFilter(
                                filter:
                                    ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                child: SizedBox(
                                  height: AppSpacing.xxl,
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      final current = _currentPasswordController.text;
                                      final newPw = _newPasswordController.text;
                                      if (current.isEmpty || newPw.isEmpty) return;
                                      if (newPw.length < 8) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_chromePasswordMustBeAtLeast8Characters))); return; }
                                      try {
                                        await dio.post('auth/change-password', data: {'currentPassword': current, 'newPassword': newPw});
                                        _currentPasswordController.clear(); _newPasswordController.clear();
                                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_chromePasswordChangedSuccessfully)));
                                      } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_chromeCurrentPasswordIsIncorrect))); }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.onGlass.withValues(alpha: 0.2),
                                      foregroundColor: AppColors.onGlass,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                        side: BorderSide(
                                          color: AppColors.onGlass.withValues(alpha: 0.2),
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      _chromeUpdatePassword,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // AI: Add app-specific profile sections here

                    // ── Settings Button (theme switcher, about) ──────
                    if (AppConfig.includeSettingsTab) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: () => context.push('/settings'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.onGlass.withValues(alpha: 0.12),
                                foregroundColor: AppColors.onGlass,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: AppColors.onGlass.withValues(alpha: 0.25),
                                  ),
                                ),
                              ),
                              child: Text(
                                _chromeSettings,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.base),
                    ],

                    // ── Logout Button ────────────────────────────────
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _handleLogout,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.error.withValues(alpha: 0.25),
                              foregroundColor: AppColors.onGlass,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: AppColors.error.withValues(alpha: 0.4),
                                ),
                              ),
                            ),
                            child: Text(
                              _chromeLogout,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
