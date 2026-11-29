// DESIGN ENGINE V2 GENERATED — recipe-owned glass home.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design/design.dart';
import '../design/design_profile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: _HomeReveal(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const ProfileHero(title: 'جامعهٔ رزآپ', subtitle: 'گام بعدی شما، بر پایهٔ آنچه اهمیت دارد.'),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
                child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: -36, bottom: -36, child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [scheme.primary.withValues(alpha: .48), scheme.primary.withValues(alpha: 0)]),
              ),
            )),
            Semantics(
              button: true,
              label: 'باز کردن جامعهٔ رزآپ',
              child: ProfileSurface(
                onTap: () => context.go('/community'),
                child: Row(children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(DesignProfileTokens.cardRadius),
                    ),
                    child: Icon(Icons.arrow_outward_rounded, color: scheme.onPrimaryContainer, semanticLabel: 'باز کردن'),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('جامعهٔ رزآپ', style: theme.textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Text('فضای کاری اصلی خود را باز کنید', style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                  ])),
                  Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant, semanticLabel: 'ادامه'),
                ]),
              ),
            ),
          ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _HomeReveal extends StatelessWidget {
  const _HomeReveal({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: DesignProfileTokens.motionDuration,
        curve: DesignProfileTokens.motionCurve,
        child: child,
        builder: (context, value, child) => Opacity(
          opacity: value.clamp(0.0, 1.0).toDouble(),
          child: Transform.translate(offset: Offset(0, 18 * (1 - value)), child: child),
        ),
      );
}
