import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/app_config.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/optimized_image.dart';
import '../widgets/profile_dialogs.dart';
import '../design/spacing.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds regenerate them as catalog lookups.
const String _chromeEditProfile = 'Edit Profile';
const String _chromePasswordChangedSuccessfully = 'Password changed successfully';
const String _chromeChangePassword = 'Change Password';
const String _chromeSettings = 'Settings';
const String _chromeLogout = 'Logout';
const String _chromeYourAccount = 'Your account';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    final user = authState is Authenticated ? authState.user : null;
    final userName = user?.name ?? _chromeYourAccount;
    final userEmail = user?.email ?? '';
    final userAvatar = user?.avatar;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // -- Avatar ---------------------------------------------------
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.onSurface.withValues(alpha: 0.12),
                    width: 1.5,
                  ),
                ),
                child: userAvatar != null
                    ? OptimizedImage(
                        url: userAvatar,
                        radius: 48,
                        fit: BoxFit.cover,
                        fallbackIcon: Icons.person_outline_rounded,
                      )
                    : const Icon(
                        Icons.person_outline_rounded,
                        color: AppColors.textSecondary,
                        size: 44,
                      ),
              ),
              const SizedBox(height: 20),

              // -- Name & Email ---------------------------------------------
              Text(
                userName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.onBackground,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                userEmail,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // AI: Add app-specific profile sections here

              // -- Action Buttons -------------------------------------------
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    final newName = await showEditProfileDialog(context, currentName: userName);
                    if (newName != null && newName.isNotEmpty) {
                      await ref.read(authProvider.notifier).updateProfile(name: newName);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(_chromeEditProfile),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    final success = await showChangePasswordDialog(context);
                    if (success && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(_chromePasswordChangedSuccessfully)),
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.onSurface,
                    side: BorderSide(
                      color: AppColors.onSurface.withValues(alpha: 0.15),
                    ),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(_chromeChangePassword),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Settings (theme switcher, about) — routed at /settings
              if (AppConfig.includeSettingsTab) ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => context.push('/settings'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.onSurface,
                      side: BorderSide(
                        color: AppColors.onSurface.withValues(alpha: 0.15),
                      ),
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(_chromeSettings),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => _handleLogout(context, ref),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.error,
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  child: Text(_chromeLogout),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    await ref.read(authProvider.notifier).logout();
    if (context.mounted) {
      context.go('/auth/login');
    }
  }
}

