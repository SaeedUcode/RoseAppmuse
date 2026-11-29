import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../design/spacing.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds regenerate them as catalog lookups.
const String _chromePasswordsDoNotMatch = 'رمزهای عبور یکسان نیستند';
const String _chromeInvalidOrExpiredResetLinkPleaseRequestAN = 'پیوند بازنشانی نامعتبر است یا منقضی شده. لطفاً پیوند جدیدی درخواست کنید.';
const String _chromePasswordReset = 'رمز عبور بازنشانی شد!';
const String _chromeSetNewPassword = 'تعیین رمز عبور جدید';
const String _chromeYouCanNowSignInWithYourNewPassword = 'اکنون می‌توانید با رمز عبور جدید وارد شوید';
const String _chromeEnterYourNewPasswordBelow = 'رمز عبور جدید خود را در زیر وارد کنید';
const String _chromeYourPasswordHasBeenSuccessfullyUpdated = 'رمز عبور شما با موفقیت به‌روزرسانی شد.';
const String _chromeGoToLogin = 'رفتن به صفحهٔ ورود';
const String _chromeNewPassword = 'رمز عبور جدید';
const String _chromeMin8Characters = 'حداقل ۸ نویسه';
const String _chromeAtLeast8Characters = 'حداقل ۸ نویسه';
const String _chromeConfirmPassword = 'تأیید رمز عبور';
const String _chromeReEnterYourPassword = 'رمز عبور را دوباره وارد کنید';
const String _chromeResetPassword = 'بازنشانی رمز عبور';

class ResetScreen extends ConsumerStatefulWidget {
  final String token;
  const ResetScreen({super.key, required this.token});

  @override
  ConsumerState<ResetScreen> createState() => _ResetScreenState();
}

class _ResetScreenState extends ConsumerState<ResetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;
  bool _done = false;
  bool _obscure = true;
  bool _obscureConfirm = true;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordController.text != _confirmController.text) {
      setState(() => _error = _chromePasswordsDoNotMatch);
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await authService.resetPassword(
          widget.token, _passwordController.text);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _done = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = _chromeInvalidOrExpiredResetLinkPleaseRequestAN;
      });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            // Darkened brand stops — white onGlass text needs a dark underlay to
            // stay readable on light palettes (WCAG AA; see AppColors docs).
            colors: [AppColors.glassGradientStart, AppColors.glassGradientEnd],
          ),
        ),
        child: Stack(
          children: [
            // ── Decorative Orbs ─────────────────────────────────
            Positioned(
              top: -50,
              right: -30,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.secondary.withValues(alpha: 0.25),
                      AppColors.secondary.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 80,
              left: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.2),
                      AppColors.primary.withValues(alpha: 0.0),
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
                    const SizedBox(height: 80),

                    // Header
                    Icon(
                      _done ? Icons.check_circle_outline : Icons.vpn_key_outlined,
                      color: AppColors.onGlass.withValues(alpha: 0.9),
                      size: 48,
                    ),
                    const SizedBox(height: AppSpacing.base),
                    Text(
                      _done ? _chromePasswordReset : _chromeSetNewPassword,
                      style: const TextStyle(
                        color: AppColors.onGlass,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _done
                          ? _chromeYouCanNowSignInWithYourNewPassword
                          : _chromeEnterYourNewPasswordBelow,
                      style: TextStyle(
                        color: AppColors.onGlass.withValues(alpha: 0.6),
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // ── Glass Card ──────────────────────────────────
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: AppColors.onGlass.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.onGlass.withValues(alpha: 0.2),
                              width: 1,
                            ),
                          ),
                          child: _done
                              ? _buildSuccessContent()
                              : _buildFormContent(),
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

  Widget _buildSuccessContent() {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary.withValues(alpha: 0.2),
            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          child: Icon(
            Icons.check_rounded,
            color: AppColors.onGlass.withValues(alpha: 0.9),
            size: 32,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          _chromeYourPasswordHasBeenSuccessfullyUpdated,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onGlass.withValues(alpha: 0.7),
            fontSize: 15,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => context.go('/auth/login'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _chromeGoToLogin,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormContent() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Error
          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Text(
                _error!,
                style: TextStyle(
                  color: AppColors.error,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // New Password
          TextFormField(
            controller: _passwordController,
            obscureText: _obscure,
            style: const TextStyle(color: AppColors.onGlass),
            decoration: _glassInput(
              label: _chromeNewPassword,
              hint: _chromeMin8Characters,
              icon: Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.onGlass.withValues(alpha: 0.5),
                  size: 20,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            validator: (v) =>
                (v == null || v.length < 8) ? _chromeAtLeast8Characters : null,
          ),
          const SizedBox(height: 20),

          // Confirm Password
          TextFormField(
            controller: _confirmController,
            obscureText: _obscureConfirm,
            style: const TextStyle(color: AppColors.onGlass),
            decoration: _glassInput(
              label: _chromeConfirmPassword,
              hint: _chromeReEnterYourPassword,
              icon: Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.onGlass.withValues(alpha: 0.5),
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
            validator: (v) => (v != _passwordController.text)
                ? _chromePasswordsDoNotMatch
                : null,
          ),
          const SizedBox(height: 28),

          // Submit button
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? SizedBox(
                          width: AppSpacing.lg,
                          height: AppSpacing.lg,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : Text(
                          _chromeResetPassword,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
