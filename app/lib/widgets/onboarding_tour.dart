import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/first_launch_provider.dart';
import '../theme/app_theme.dart';
import '../design/spacing.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds rewrite them to catalog getters. The label parameters
// default to null so the declarations decide — a default parameter must be
// const and can never carry the getter form.
const String _chromeSkip = 'Skip';
const String _chromeNext = 'Next';
const String _chromeGetStarted = 'Get started';

/// One page in the onboarding tour. The AI fills [title], [description],
/// and [icon] with content drawn from the brief (one card per key feature,
/// 2-4 cards total). All copy must be in the app's `appLocale` language.
class TourPage {
  final IconData icon;
  final String title;
  final String description;
  final Color? accent;

  const TourPage({
    required this.icon,
    required this.title,
    required this.description,
    this.accent,
  });
}

/// Full-screen onboarding tour shown once after first login. Swipe or tap
/// "Next" to advance; last page shows "Get started" which marks the tour
/// as seen and pops back to the router (which redirects to home).
///
/// Default pages are fallback placeholders — the AI should pass `pages:`
/// with 2-4 content-specific pages matched to the app's feature set.
///
/// ```dart
/// OnboardingTour(
///   pages: [
///     TourPage(icon: Icons.favorite, title: 'Track what matters',
///              description: 'Log workouts in seconds and watch progress.'),
///     TourPage(icon: Icons.group, title: 'Share with friends',
///              description: 'Invite a workout buddy and see their runs.'),
///     TourPage(icon: Icons.celebration, title: "You're ready",
///              description: "Let's go — tap to start your first workout."),
///   ],
///   onFinished: () => context.go('/'),
/// )
/// ```
class OnboardingTour extends ConsumerStatefulWidget {
  const OnboardingTour({
    super.key,
    required this.pages,
    required this.onFinished,
    this.skipLabel,
    this.nextLabel,
    this.finishLabel,
  });

  final List<TourPage> pages;
  final VoidCallback onFinished;
  final String? skipLabel;
  final String? nextLabel;
  final String? finishLabel;

  @override
  ConsumerState<OnboardingTour> createState() => _OnboardingTourState();
}

class _OnboardingTourState extends ConsumerState<OnboardingTour> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    try {
      await ref.read(firstLaunchProvider.notifier).markTourSeen();
    } catch (_) {
      // Secure-storage glitch — still let the user into the app. The tour
      // may show again on next launch, which is a cheap recovery cost
      // compared to trapping them here.
    }
    if (mounted) widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLast = _page == widget.pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () => _finish(),
                child: Text(widget.skipLabel ?? _chromeSkip),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => _TourPageView(page: widget.pages[i]),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _PageIndicator(count: widget.pages.length, current: _page, activeColor: scheme.primary),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () async {
                    if (isLast) {
                      await _finish();
                    } else {
                      await _controller.nextPage(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    isLast ? (widget.finishLabel ?? _chromeGetStarted) : (widget.nextLabel ?? _chromeNext),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _TourPageView extends StatelessWidget {
  const _TourPageView({required this.page});
  final TourPage page;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = page.accent ?? scheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 148,
            height: 148,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [accent, accent.withValues(alpha: 0.65)],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.28),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(page.icon, color: Colors.white, size: 64),
          ).animate(key: ValueKey(page.title)).scale(
                begin: const Offset(0.7, 0.7),
                end: const Offset(1, 1),
                duration: 380.ms,
                curve: Curves.easeOutBack,
              ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onBackground,
                ),
          ).animate(key: ValueKey('t-${page.title}')).fadeIn(delay: 100.ms, duration: 280.ms),
          const SizedBox(height: AppSpacing.md),
          Text(
            page.description,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
          ).animate(key: ValueKey('d-${page.title}')).fadeIn(delay: 180.ms, duration: 320.ms),
        ],
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.count, required this.current, required this.activeColor});
  final int count;
  final int current;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            width: i == current ? 24 : 8,
            height: AppSpacing.sm,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            decoration: BoxDecoration(
              color: i == current ? activeColor : activeColor.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
