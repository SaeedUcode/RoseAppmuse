import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../design/design.dart';
import '../widgets/common.dart';
import '../widgets/dashboard.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds regenerate them as catalog lookups.
const String _chromeNothingHereYet = 'Nothing here yet';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // AI: PRIMARY/HOME SCREEN — wire the blocks below to REAL data before you finish.
    // This is a ConsumerWidget: drive it with `ref.watch(<yourFeatureProvider>)`.
    // Replace the single hero metric '0' with the one number that matters most on
    // this screen (e.g. items due today, unread count, total saved), and replace
    // the "No activity yet" block with the user's actual recent items — render each
    // as a quiet ListTile/row tapping through to its detail route, wrapped in
    // AnimatedListItem(index: i, ...). Keep EmptyStateCard ONLY as the
    // genuinely-empty fallback, and translate ALL copy to the app's language. A
    // dashboard that ships fake zeros is a failed primary screen — keep '0' honest
    // until it's wired, never invent numbers.

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Greeting — large, thin, lots of air. No gradient. ────────
              Text(
                // AI: Replace with a time-aware greeting (e.g. timeAwareGreeting())
                // and/or the user's name once auth state is wired.
                'Good morning',
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w300,
                  color: scheme.onSurface,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                // AI: Replace with the live formatted date or a one-line context
                // subtitle (e.g. "3 things need your attention").
                'Here is your day',
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.55),
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // ── ONE focal metric — hairline-bordered flat card ───────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xl,
                ),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: AppRadii.mdAll,
                  border: Border.all(
                    color: scheme.onSurface.withValues(alpha: 0.12),
                  ),
                  boxShadow: AppShadows.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      // AI: Label the one metric you chose above. Translate copy.
                      'Active items',
                      style: textTheme.labelLarge?.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.55),
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // AI: Replace `value: 0` with the live count. AnimatedCounter
                    // tweens up from 0 and formats per locale. Keep '0' until wired.
                    AnimatedCounter(
                      value: 0,
                      style: textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w300,
                        color: scheme.onSurface,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Icon(
                          Icons.arrow_outward,
                          size: 16,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          // AI: Replace with a real delta / trend once data exists.
                          'No change yet',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // ── Quiet, sparse list ───────────────────────────────────────
              Text(
                // AI: Translate this section heading.
                'Recent',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface.withValues(alpha: 0.7),
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // AI: Replace this EmptyStateCard with the user's real recent items
              // when the list is non-empty — keep it ONLY as the genuinely-empty
              // fallback. Each real row should be a restrained ListTile/Row inside
              // AnimatedListItem(index: i, child: ...) tapping to its detail route.
              EmptyStateCard(
                icon: Icons.inbox_outlined,
                title: _chromeNothingHereYet,
                description: 'Your recent items will appear in this space.',
                action: TextButton(
                  onPressed: () {
                    // AI: Route to the create/add flow for this app.
                  },
                  child: const Text('Add your first item'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
