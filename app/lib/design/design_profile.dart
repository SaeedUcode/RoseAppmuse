// DESIGN ENGINE V2 GENERATED — selected profile only (glass).
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

abstract final class DesignProfileTokens {
  static const id = 'glass';
  static const composition = 'floating-layers';
  static const navigationStyle = 'tabs';
  static const motionStyle = 'cinematic';
  static const motionDuration = Duration(milliseconds: 480);
  static const motionCurve = Curves.easeInOutQuart;
  static const cardRadius = 26.0;
  static const cardPadding = 16.0;
  static const elevation = 3.0;
  static const alwaysShowNavigationLabels = false;
}

class ProfileSurface extends StatelessWidget {
  const ProfileSurface({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(DesignProfileTokens.cardRadius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Material(
          elevation: DesignProfileTokens.elevation,
          color: scheme.surfaceContainerHighest.withValues(alpha: .72),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignProfileTokens.cardRadius),
            side: BorderSide(color: scheme.outline.withValues(alpha: .65)),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: const EdgeInsets.all(DesignProfileTokens.cardPadding), child: child),
          ),
        ),
      ),
    );
  }
}

class ProfileHero extends StatelessWidget {
  const ProfileHero({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(children: [
      const ProfileDecoration(),
      
      
      
      Container(constraints: const BoxConstraints(minHeight: 210), padding: const EdgeInsets.all(20), alignment: Alignment.bottomLeft, decoration: BoxDecoration(gradient: LinearGradient(colors: [scheme.primary.withValues(alpha: .6), scheme.surface])), child: Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: scheme.surface.withValues(alpha: .74), borderRadius: BorderRadius.circular(24), border: Border.all(color: scheme.outline.withValues(alpha: .5))), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: theme.textTheme.displaySmall), if (subtitle != null) Text(subtitle!, style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant))]))),
    ]);
  }
}

class ProfileDecoration extends StatelessWidget {
  const ProfileDecoration({super.key});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6), child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.tertiary)), const SizedBox(width: 8), Container(width: 54, height: 3, color: scheme.primary)])));
  }
}

class ProfileHeroArtwork extends StatelessWidget {
  const ProfileHeroArtwork({super.key});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [Container(width: 62, height: 62, decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(20))), const SizedBox(width: 10), Container(width: 38, height: 38, decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.tertiaryContainer))])));
  }
}

class ProfileEditorialArtwork extends StatelessWidget {
  const ProfileEditorialArtwork({super.key});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(child: Container(height: 96, margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8), decoration: BoxDecoration(borderRadius: BorderRadius.circular(DesignProfileTokens.cardRadius), gradient: LinearGradient(colors: [scheme.primaryContainer, scheme.surfaceContainerHighest])), child: Stack(children: [Positioned(top: 16, right: 16, child: Container(width: 42, height: 42, decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.tertiaryContainer))), Positioned(left: 18, bottom: 18, child: Container(width: 112, height: 4, color: scheme.primary))])));
  }
}

class ProfileProductArtwork extends StatelessWidget {
  const ProfileProductArtwork({super.key});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(child: SizedBox(height: 104, child: Center(child: Stack(alignment: Alignment.center, children: [Container(width: 78, height: 78, decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(24))), Container(width: 34, height: 34, decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.primary))]))));
  }
}

class ProfileCollection extends StatelessWidget {
  const ProfileCollection({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView.separated(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(DesignProfileTokens.cardPadding), itemCount: children.length, separatorBuilder: (_, __) => const SizedBox(height: 14), itemBuilder: (_, index) => children[index]);
}

class ProfileDetailSurface extends StatelessWidget {
  const ProfileDetailSurface({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ProfileSurface(child: child);
}

class ProfileStateView extends StatelessWidget {
  const ProfileStateView({super.key, required this.title, required this.message});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => ProfileSurface(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      Text(message, style: Theme.of(context).textTheme.bodyMedium),
    ]),
  );
}
