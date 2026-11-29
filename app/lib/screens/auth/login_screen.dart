import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../design/spacing.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds regenerate them as catalog lookups.
const String _chromeWelcomeBack = 'خوش برگشتید';
const String _chromeSignInToContinue = 'برای ادامه وارد شوید';
const String _chromeEmail = 'ایمیل';
const String _chromeEmailIsRequired = 'وارد کردن ایمیل الزامی است';
const String _chromeEnterAValidEmail = 'یک ایمیل معتبر وارد کنید';
const String _chromePassword = 'رمز عبور';
const String _chromeEnterYourPassword = 'رمز عبور خود را وارد کنید';
const String _chromePasswordIsRequired = 'وارد کردن رمز عبور الزامی است';
const String _chromePasswordMustBeAtLeast8Characters = 'رمز عبور باید حداقل ۸ نویسه باشد';
const String _chromeForgotPassword = 'رمز عبور را فراموش کرده‌اید؟';
const String _chromeSignIn = 'ورود';
const String _chromeDontHaveAnAccount = 'حساب ندارید؟';
const String _chromeRegister = 'ثبت‌نام';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    await ref.read(authProvider.notifier).login(
          _emailController.text.trim(),
          _passwordController.text,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    final state = ref.read(authProvider);
    if (state is Authenticated) {
      context.go(appInitialRoute);
    } else if (state is Unauthenticated && state.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.error!),
          backgroundColor: AppColors.error,
        ),
      );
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
            // ── Decorative Blurred Orbs ─────────────────────────
            Positioned(
              top: -60,
              right: -40,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.3),
                      AppColors.primary.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 100,
              left: -60,
              child: Container(
                width: 180,
                height: 180,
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
                    const SizedBox(height: 60),

                    // Header
                    Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.onGlass.withValues(alpha: 0.9),
                      size: 48,
                    ),
                    const SizedBox(height: AppSpacing.base),
                    Text(
                      _chromeWelcomeBack,
                      style: TextStyle(
                        color: AppColors.onGlass,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _chromeSignInToContinue,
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
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Email
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  style: const TextStyle(color: AppColors.onGlass),
                                  decoration: _glassInput(
                                    label: _chromeEmail,
                                    hint: 'you@example.com',
                                    icon: Icons.email_outlined,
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
                                const SizedBox(height: 20),

                                // Password
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  keyboardType: TextInputType.visiblePassword,
                                  style: const TextStyle(color: AppColors.onGlass),
                                  decoration: _glassInput(
                                    label: _chromePassword,
                                    hint: _chromeEnterYourPassword,
                                    icon: Icons.lock_outline,
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        color: AppColors.onGlass.withValues(alpha: 0.5),
                                        size: 20,
                                      ),
                                      onPressed: () => setState(() =>
                                          _obscurePassword =
                                              !_obscurePassword),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return _chromePasswordIsRequired;
                                    }
                                    if (v.length < 8) {
                                      return _chromePasswordMustBeAtLeast8Characters;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: AppSpacing.sm),

                                // Forgot password
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () =>
                                        context.go('/auth/forgot-password'),
                                    style: TextButton.styleFrom(
                                      // onGlass, not onPrimary — this link sits on
                                      // the glass card, not on a primary-filled
                                      // surface, and onPrimary may be dark.
                                      foregroundColor: AppColors.onGlass,
                                    ),
                                    child: Text(
                                      _chromeForgotPassword,
                                      style: TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // Login button
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                        sigmaX: 10, sigmaY: 10),
                                    child: SizedBox(
                                      height: 52,
                                      child: ElevatedButton(
                                        onPressed: _isLoading
                                            ? null
                                            : _handleLogin,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: AppColors.onPrimary,
                                          disabledBackgroundColor:
                                              AppColors.primary.withValues(alpha: 0.4),
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        child: _isLoading
                                            ? SizedBox(
                                                width: AppSpacing.lg,
                                                height: AppSpacing.lg,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: AppColors.onPrimary,
                                                ),
                                              )
                                            : Text(
                                                _chromeSignIn,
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

                                // Register link
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _chromeDontHaveAnAccount,
                                      style: TextStyle(
                                        color: AppColors.onGlass.withValues(alpha: 0.6),
                                        fontSize: 14,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          context.go('/auth/register'),
                                      style: TextButton.styleFrom(
                                        // onGlass — sits on the glass card.
                                        foregroundColor: AppColors.onGlass,
                                      ),
                                      child: Text(_chromeRegister),
                                    ),
                                  ],
                                ),
                              ],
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
