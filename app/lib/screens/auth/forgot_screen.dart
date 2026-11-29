import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../design/spacing.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds regenerate them as catalog lookups.
const String _chromeIfThatEmailExistsAResetLinkHasBeenSent = 'اگر این ایمیل وجود داشته باشد، پیوند بازنشانی ارسال شده است.';
const String _chromeForgotPassword = 'فراموشی رمز عبور';
const String _chromeWeWillHelpYouGetBackIn = 'کمکتان می‌کنیم دوباره وارد شوید';
const String _chromeCheckYourEmail = 'ایمیل خود را بررسی کنید';
const String _chromeIfAnAccountExistsWithThatEmailYouWillRec = 'اگر حسابی با این ایمیل وجود داشته باشد، به‌زودی پیوند بازنشانی رمز عبور را دریافت خواهید کرد.';
const String _chromeBackToLogin = 'بازگشت به ورود';
const String _chromeEnterYourEmailAddressAndWeWillSendYouALi = 'آدرس ایمیل خود را وارد کنید تا پیوند بازنشانی رمز عبور را برایتان بفرستیم.';
const String _chromeEmail = 'ایمیل';
const String _chromeEmailIsRequired = 'وارد کردن ایمیل الزامی است';
const String _chromeEnterAValidEmail = 'یک ایمیل معتبر وارد کنید';
const String _chromeSendResetLink = 'ارسال پیوند بازنشانی';

class ForgotScreen extends ConsumerStatefulWidget {
  const ForgotScreen({super.key});

  @override
  ConsumerState<ForgotScreen> createState() => _ForgotScreenState();
}

class _ForgotScreenState extends ConsumerState<ForgotScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await authService.forgotPassword(_emailController.text.trim());
    } catch (_) {
      // Always show success to prevent email enumeration
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _sent = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_chromeIfThatEmailExistsAResetLinkHasBeenSent),
      ),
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
              top: -40,
              left: -60,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.25),
                      AppColors.primary.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 120,
              right: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.secondary.withValues(alpha: 0.2),
                      AppColors.secondary.withValues(alpha: 0.0),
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
                      Icons.lock_reset_rounded,
                      color: AppColors.onGlass.withValues(alpha: 0.9),
                      size: 48,
                    ),
                    const SizedBox(height: AppSpacing.base),
                    Text(
                      _chromeForgotPassword,
                      style: TextStyle(
                        color: AppColors.onGlass,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _chromeWeWillHelpYouGetBackIn,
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
                          child: _sent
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
          _chromeCheckYourEmail,
          style: TextStyle(
            color: AppColors.onGlass,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          _chromeIfAnAccountExistsWithThatEmailYouWillRec,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onGlass.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          height: AppSpacing.xxl,
          child: OutlinedButton(
            onPressed: () => context.go('/auth/login'),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppColors.onGlass.withValues(alpha: 0.3), width: 1),
              foregroundColor: AppColors.onGlass,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(_chromeBackToLogin),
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
          Text(
            _chromeEnterYourEmailAddressAndWeWillSendYouALi,
            style: TextStyle(
              color: AppColors.onGlass.withValues(alpha: 0.6),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Email
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: AppColors.onGlass),
            decoration: InputDecoration(
              labelText: _chromeEmail,
              hintText: 'you@example.com',
              labelStyle: TextStyle(color: AppColors.onGlass.withValues(alpha: 0.7)),
              hintStyle: TextStyle(color: AppColors.onGlass.withValues(alpha: 0.3)),
              prefixIcon: Icon(Icons.email_outlined,
                  color: AppColors.onGlass.withValues(alpha: 0.6), size: 20),
              filled: true,
              fillColor: AppColors.onGlass.withValues(alpha: 0.08),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                    color: AppColors.onGlass.withValues(alpha: 0.12), width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                    color: AppColors.onGlass.withValues(alpha: 0.3), width: 1),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                    color: AppColors.error.withValues(alpha: 0.6), width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.error, width: 1),
              ),
              errorStyle: TextStyle(color: AppColors.error),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return _chromeEmailIsRequired;
              }
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                  .hasMatch(v.trim())) {
                return _chromeEnterAValidEmail;
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),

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
                          _chromeSendResetLink,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Back to login
          Center(
            child: TextButton(
              onPressed: () => context.go('/auth/login'),
              // onGlass, not onPrimary — the link sits on the glass backdrop.
              style: TextButton.styleFrom(foregroundColor: AppColors.onGlass),
              child: Text(_chromeBackToLogin),
            ),
          ),
        ],
      ),
    );
  }
}
