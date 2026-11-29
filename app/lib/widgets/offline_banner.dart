import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/connectivity_provider.dart';
import '../theme/app_theme.dart';
import '../design/spacing.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds regenerate them as catalog lookups.
const String _chromeNoInternetConnection = 'اتصال اینترنت برقرار نیست';

/// Thin banner that slides in above the content whenever the device loses
/// its network link. Mounted once at the root shell (`MainShell`) so it
/// covers every screen without per-screen wiring.
///
/// ```dart
/// Scaffold(
///   body: Column(children: [const OfflineBanner(), Expanded(child: body)]),
/// )
/// ```
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key, this.message});

  /// Custom banner copy; defaults to the localized chrome string.
  final String? message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(connectivityProvider);
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      child: online
          ? const SizedBox.shrink()
          : Material(
              color: AppColors.error,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base, vertical: AppSpacing.sm),
                  child: Row(
                    children: [
                      const Icon(Icons.wifi_off_rounded, size: 18, color: Colors.white),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          message ?? _chromeNoInternetConnection,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
