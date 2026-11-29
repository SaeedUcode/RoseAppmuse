import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../design/spacing.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds regenerate them as catalog lookups.
const String _chromePasswordsDoNotMatch = 'Passwords do not match';
const String _chromeInvalidOrExpiredResetLinkPleaseRequestAN = 'Invalid or expired reset link. Please request a new one.';
const String _chromePasswordReset = 'Password Reset!';
const String _chromeYouCanNowLogInWithYourNewPassword = 'You can now log in with your new password.';
const String _chromeGoToLogin = 'Go to Login';
const String _chromeSetNewPassword = 'Set New Password';
const String _chromeEnterYourNewPasswordBelow = 'Enter your new password below.';
const String _chromeNewPassword = 'New Password';
const String _chromeAtLeast8Characters = 'At least 8 characters';
const String _chromeConfirmPassword = 'Confirm Password';
const String _chromeResetPassword = 'Reset Password';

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
  String? _error;

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordController.text != _confirmController.text) {
      setState(() => _error = _chromePasswordsDoNotMatch);
      return;
    }

    setState(() { _isLoading = true; _error = null; });

    try {
      await authService.resetPassword(widget.token, _passwordController.text);
      if (!mounted) return;
      setState(() { _isLoading = false; _done = true; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _isLoading = false; _error = _chromeInvalidOrExpiredResetLinkPleaseRequestAN; });
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.primary.withValues(alpha: 0.12), Theme.of(context).colorScheme.surfaceContainerHighest],
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, size: 64, color: AppColors.primary),
                  const SizedBox(height: AppSpacing.base),
                  Text(_chromePasswordReset, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: AppSpacing.sm),
                  Text(_chromeYouCanNowLogInWithYourNewPassword, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(onPressed: () => context.go('/auth/login'), child: Text(_chromeGoToLogin)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primary.withValues(alpha: 0.12), Theme.of(context).colorScheme.surfaceContainerHighest],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.lock_reset, size: 48, color: AppColors.primary),
                    const SizedBox(height: AppSpacing.base),
                    Text(_chromeSetNewPassword, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: AppSpacing.sm),
                    Text(_chromeEnterYourNewPasswordBelow, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: AppSpacing.xl),
                    if (_error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                        child: Text(_error!, style: TextStyle(color: AppColors.error, fontSize: 14)),
                      ),
                      const SizedBox(height: AppSpacing.base),
                    ],
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        labelText: _chromeNewPassword,
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _obscure = !_obscure)),
                      ),
                      validator: (v) => (v == null || v.length < 8) ? _chromeAtLeast8Characters : null,
                    ),
                    const SizedBox(height: AppSpacing.base),
                    TextFormField(
                      controller: _confirmController,
                      obscureText: true,
                      decoration: InputDecoration(labelText: _chromeConfirmPassword, prefixIcon: Icon(Icons.lock_outline)),
                      validator: (v) => (v != _passwordController.text) ? _chromePasswordsDoNotMatch : null,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton(
                      onPressed: _isLoading ? null : _handleSubmit,
                      child: _isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(_chromeResetPassword),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
