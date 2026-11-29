import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/first_launch_provider.dart';
import '../design/design.dart';
import '../design/design_profile.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds rewrite them to catalog getters. The label parameters
// default to null so the declarations decide — a default parameter must be
// const and can never carry the getter form.
const String _chromeSkip = 'رد شدن';
const String _chromeNext = 'بعدی';
const String _chromeGetStarted = 'شروع کنید';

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
/// "بعدی" to advance; last page shows "شروع کنید" which marks the tour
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
///     TourPage(icon: Icons.celebration, title: "آماده‌اید",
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
      backgroundColor: scheme.primaryContainer,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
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
                // Allow the label to grow with the user's text size.

                child: FilledButton(
                  onPressed: () async {
                    if (isLast) {
                      await _finish();
                    } else {
                      await _controller.nextPage(
                        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.standard,
                        curve: AppMotion.standardCurve,
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, AppSpacing.minTapTarget),
                    padding: const EdgeInsets.all(AppSpacing.base),
                    shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
                  ),
                  child: Text(
                    isLast ? (widget.finishLabel ?? _chromeGetStarted) : (widget.nextLabel ?? _chromeNext),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: scheme.onPrimary),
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
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(gradient: LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [scheme.primaryContainer, scheme.surface, scheme.secondaryContainer],
      )),
      child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ProfileSurface(child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: AppRadii.xlAll,
                border: Border.all(color: accent.withValues(alpha: 0.4)),
                boxShadow: AppShadows.md,
              ),
              child: Icon(page.icon, color: scheme.onSecondaryContainer, size: AppSpacing.xxl),
            ),
            const SizedBox(height: AppSpacing.xl),
            Semantics(header: true, child: Text(page.title, textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(color: scheme.onSurface))),
            const SizedBox(height: AppSpacing.base),
            Text(page.description, textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant, height: 1.6)),
          ]),
        )),
      )),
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
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.quick,
            curve: AppMotion.standardCurve,
            width: i == current ? AppSpacing.lg : AppSpacing.sm,
            height: AppSpacing.sm,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            decoration: BoxDecoration(
              color: i == current ? activeColor : activeColor.withValues(alpha: 0.25),
              borderRadius: AppRadii.pill,
            ),
          ),
      ],
    );
  }
}
