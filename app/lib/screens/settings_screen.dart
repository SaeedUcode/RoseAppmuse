import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/toast_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/dialogs.dart';
import '../design/spacing.dart';
import '../design/radii.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds regenerate them as catalog lookups.
const String _chromeSettings = 'Settings';
const String _chromeAppearance = 'Appearance';
const String _chromeTheme = 'Theme';
const String _chromeInteraction = 'Interaction';
const String _chromeHapticFeedback = 'Haptic feedback';
const String _chromeVibrationOnButtonPressesAndListSelection = 'Vibration on button presses and list selections';
const String _chromeAccount = 'Account';
const String _chromeLogOut = 'Log out';
const String _chromeVersion = 'Version';
const String _chromeCopySupportId = 'Copy support ID';
const String _chromeFollowSystem = 'Follow system';
const String _chromeLogOut2 = 'Log out?';
const String _chromeSupportIdCopied = 'Support ID copied';
const String _chromeAbout = 'About';
const String _chromeLight = 'Light';
const String _chromeDark = 'Dark';
const String _chromeSendThisToSupport = 'Send this to support if something\'s wrong';
const String _chromeYoullNeedToLogInAgain = 'You\'ll need to log in again to access your data.';

/// Generic app-settings screen. The profile_*.dart variants handle
/// identity/account/logout; this screen focuses on app-level preferences
/// (theme, haptics, about) that don't belong on a stylised profile.
///
/// Routed at `/settings`. Link from profile via a "Settings" tile.
///
/// NOTE FOR AI: the copy below is in ENGLISH as the neutral default. During
/// Todo 2 you MUST translate these strings to match the app's chosen
/// language (see `lib/theme/app_locale.dart`). Same goes for every other
/// template string you retain — never ship English copy in a non-English
/// app.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_chromeSettings),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SectionHeader(title: _chromeAppearance),
          _SettingsGroup(
            children: [
              ListTile(
                leading: const Icon(Icons.brightness_6_outlined),
                title: Text(_chromeTheme),
                subtitle: Text(_themeLabel(settings.themeMode)),
                onTap: () => _showThemePicker(context, ref, settings.themeMode),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionHeader(title: _chromeInteraction),
          _SettingsGroup(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.vibration),
                title: Text(_chromeHapticFeedback),
                subtitle: Text(
                  _chromeVibrationOnButtonPressesAndListSelection,
                ),
                value: settings.hapticsEnabled,
                onChanged: (v) => notifier.setHapticsEnabled(v),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionHeader(title: _chromeAccount),
          _SettingsGroup(
            children: [
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: AppColors.error),
                title: Text(
                  _chromeLogOut,
                  style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w500),
                ),
                onTap: () => _handleLogout(context, ref),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionHeader(title: _chromeAbout),
          _SettingsGroup(
            children: [
              ListTile(
                leading: Icon(Icons.info_outline),
                title: Text(_chromeVersion),
                trailing: Text(
                  '1.0.0',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.bug_report_outlined),
                title: Text(_chromeCopySupportId),
                subtitle: Text(
                  _chromeSendThisToSupport,
                ),
                onTap: () => _copySupportId(context, ref),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  static String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return _chromeFollowSystem;
      case ThemeMode.light:
        return _chromeLight;
      case ThemeMode.dark:
        return _chromeDark;
    }
  }

  Future<void> _showThemePicker(BuildContext context, WidgetRef ref, ThemeMode current) async {
    final picked = await showModalBottomSheet<ThemeMode>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final mode in ThemeMode.values)
              ListTile(
                title: Text(_themeLabel(mode)),
                trailing: mode == current ? const Icon(Icons.check_rounded) : null,
                onTap: () => Navigator.of(ctx).pop(mode),
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
    if (picked != null) {
      await ref.read(settingsProvider.notifier).setThemeMode(picked);
    }
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final confirm = await showConfirmDialog(
      context,
      title: _chromeLogOut2,
      message: _chromeYoullNeedToLogInAgain,
      confirmLabel: _chromeLogOut,
      isDestructive: true,
      icon: Icons.logout_rounded,
    );
    if (confirm != true) return;
    await ref.read(authProvider.notifier).logout();
    if (context.mounted) context.go('/auth/login');
  }

  Future<void> _copySupportId(BuildContext context, WidgetRef ref) async {
    final auth = ref.read(authProvider);
    final userId = auth is Authenticated ? auth.user.id : 'anonymous';
    final supportId = 'u=$userId ts=${DateTime.now().toUtc().toIso8601String()}';
    await Clipboard.setData(ClipboardData(text: supportId));
    ref.read(toastProvider.notifier).success(_chromeSupportIdCopied);
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
      elevation: 0,
      margin: EdgeInsets.zero,
      child: Column(children: _interleave(children)),
    );
  }

  List<Widget> _interleave(List<Widget> items) {
    if (items.length <= 1) return items;
    final result = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      result.add(items[i]);
      if (i < items.length - 1) {
        result.add(Divider(
          height: 1,
          indent: 56,
          color: AppColors.onSurface.withValues(alpha: 0.08),
        ));
      }
    }
    return result;
  }
}
