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
const String _chromeCreateAccount = 'ایجاد حساب';
const String _chromeJoinUsToday = 'همین امروز به ما بپیوندید';
const String _chromeFullName = 'نام کامل';
const String _chromeYourFullName = 'نام کامل شما';
const String _chromeNameIsRequired = 'وارد کردن نام الزامی است';
const String _chromeEmail = 'ایمیل';
const String _chromeEmailIsRequired = 'وارد کردن ایمیل الزامی است';
const String _chromeEnterAValidEmail = 'یک ایمیل معتبر وارد کنید';
const String _chromePassword = 'رمز عبور';
const String _chromeMin8Characters = 'حداقل ۸ نویسه';
const String _chromePasswordIsRequired = 'وارد کردن رمز عبور الزامی است';
const String _chromePasswordMustBeAtLeast8Characters = 'رمز عبور باید حداقل ۸ نویسه باشد';
const String _chromeConfirmPassword = 'تأیید رمز عبور';
const String _chromeReEnterYourPassword = 'رمز عبور را دوباره وارد کنید';
const String _chromePleaseConfirmYourPassword = 'لطفاً رمز عبور خود را تأیید کنید';
const String _chromePasswordsDoNotMatch = 'رمزهای عبور یکسان نیستند';
const String _chromeAlreadyHaveAnAccount = 'قبلاً حساب ساخته‌اید؟';
const String _chromeSignIn = 'ورود';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() =>
      _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    await ref.read(authProvider.notifier).register(
          _emailController.text.trim(),
          _passwordController.text,
          _nameController.text.trim(),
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
            // ── Decorative Orbs ─────────────────────────────────
            Positioned(
              top: -80,
              left: -40,
              child: Container(
                width: 220,
                height: 220,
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
              bottom: 60,
              right: -50,
              child: Container(
                width: 160,
                height: 160,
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

            // ── Main Content ────────────────────────────────────
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  children: [
                    const SizedBox(height: 40),

                    // Header
                    Icon(
                      Icons.person_add_outlined,
                      color: AppColors.onGlass.withValues(alpha: 0.9),
                      size: 44,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _chromeCreateAccount,
                      style: TextStyle(
                        color: AppColors.onGlass,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _chromeJoinUsToday,
                      style: TextStyle(
                        color: AppColors.onGlass.withValues(alpha: 0.6),
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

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
                                // Name
                                TextFormField(
                                  controller: _nameController,
                                  keyboardType: TextInputType.name,
                                  textCapitalization:
                                      TextCapitalization.words,
                                  style:
                                      const TextStyle(color: AppColors.onGlass),
                                  decoration: _glassInput(
                                    label: _chromeFullName,
                                    hint: _chromeYourFullName,
                                    icon: Icons.person_outline,
                                  ),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return _chromeNameIsRequired;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 18),

                                // Email
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType:
                                      TextInputType.emailAddress,
                                  style:
                                      const TextStyle(color: AppColors.onGlass),
                                  decoration: _glassInput(
                                    label: _chromeEmail,
                                    hint: 'you@example.com',
                                    icon: Icons.email_outlined,
                                  ),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return _chromeEmailIsRequired;
                                    }
                                    if (!RegExp(
                                            r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                        .hasMatch(v.trim())) {
                                      return _chromeEnterAValidEmail;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 18),

                                // Password
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  keyboardType:
                                      TextInputType.visiblePassword,
                                  style:
                                      const TextStyle(color: AppColors.onGlass),
                                  decoration: _glassInput(
                                    label: _chromePassword,
                                    hint: _chromeMin8Characters,
                                    icon: Icons.lock_outline,
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons
                                                .visibility_off_outlined
                                            : Icons
                                                .visibility_outlined,
                                        color: AppColors.onGlass
                                            .withValues(alpha: 0.5),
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
                                const SizedBox(height: 18),

                                // Confirm Password
                                TextFormField(
                                  controller: _confirmPasswordController,
                                  obscureText: _obscureConfirm,
                                  keyboardType:
                                      TextInputType.visiblePassword,
                                  style:
                                      const TextStyle(color: AppColors.onGlass),
                                  decoration: _glassInput(
                                    label: _chromeConfirmPassword,
                                    hint: _chromeReEnterYourPassword,
                                    icon: Icons.lock_outline,
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscureConfirm
                                            ? Icons
                                                .visibility_off_outlined
                                            : Icons
                                                .visibility_outlined,
                                        color: AppColors.onGlass
                                            .withValues(alpha: 0.5),
                                        size: 20,
                                      ),
                                      onPressed: () => setState(() =>
                                          _obscureConfirm =
                                              !_obscureConfirm),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return _chromePleaseConfirmYourPassword;
                                    }
                                    if (v != _passwordController.text) {
                                      return _chromePasswordsDoNotMatch;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 28),

                                // Register button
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
                                            : _handleRegister,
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
                                                _chromeCreateAccount,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight:
                                                      FontWeight.w600,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // Login link
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _chromeAlreadyHaveAnAccount,
                                      style: TextStyle(
                                        color: AppColors.onGlass
                                            .withValues(alpha: 0.6),
                                        fontSize: 14,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          context.go('/auth/login'),
                                      style: TextButton.styleFrom(
                                        // onGlass — sits on the glass card.
                                        foregroundColor: AppColors.onGlass,
                                      ),
                                      child: Text(_chromeSignIn),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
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
