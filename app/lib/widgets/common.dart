import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import '../services/api_error.dart';
import '../theme/app_theme.dart';
import '../design/spacing.dart';
import '../design/radii.dart';
import '../design/motion.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds regenerate them as catalog lookups.
const String _chromeTryAgain = 'دوباره تلاش کنید';
const String _chromeLogInAgain = 'ورود دوباره';

/// Dashboard-style stat card with icon, value, and label.
/// Usage: StatCard(icon: Icons.people, value: '42', label: 'Users')
class StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color? iconColor;

  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = iconColor ?? AppColors.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Color.lerp(colors.surface, accent, isDark ? 0.08 : 0.05),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(icon, size: 22, color: accent),
          ),
          const SizedBox(height: 14),
          Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: AppSpacing.xs),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Empty state placeholder with icon, title, and description.
/// Usage: EmptyStateCard(icon: Icons.inbox, title: 'No items', description: 'Add your first item')
class EmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Widget? action;

  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.textSecondary.withValues(alpha: 0.5)),
            const SizedBox(height: AppSpacing.base),
            Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(description, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

/// Error card with a kind-specific icon, message and action.
///
/// Prefer [ErrorCard.fromApiError] — it picks the right icon, copy and CTA
/// automatically based on [ApiError.kind], which matches how the ApiClient
/// classifies errors coming off the interceptor. Use the default constructor
/// only when you have a bespoke, non-API error to display.
///
/// ```dart
/// state.when(
///   data: (items) => ListView(...),
///   loading: () => const LoadingCard(),
///   error: (e, _) => ErrorCard.fromApiError(
///     e is ApiError ? e : ApiError.fromException(e),
///     onRetry: () => ref.read(provider.notifier).refresh(),
///   ),
/// )
/// ```
class ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  /// Icon for the header glyph. Defaults to [Icons.error_outline].
  final IconData icon;

  /// Label for the primary action button (defaults to "دوباره تلاش کنید" when
  /// [onRetry] is retry, or the variant-specific CTA for auth/validation).
  final String? actionLabel;

  /// Per-field validation errors to list below the message. Only set for
  /// validation variants.
  final Map<String, String>? fieldErrors;

  const ErrorCard({
    super.key,
    required this.message,
    this.onRetry,
    this.icon = Icons.error_outline,
    this.actionLabel,
    this.fieldErrors,
  });

  /// Build an ErrorCard from an [ApiError] with appropriate icon/copy/CTA.
  /// Action labels default to the phrase-book chrome declarations above, so
  /// they follow the app's language; pass `retryLabel` / `reLoginLabel` only
  /// to override the copy.
  factory ErrorCard.fromApiError(
    ApiError error, {
    VoidCallback? onRetry,
    VoidCallback? onReLogin,
    String? retryLabel,
    String? reLoginLabel,
  }) {
    switch (error.kind) {
      case ApiErrorKind.network:
        return ErrorCard(
          icon: Icons.wifi_off_rounded,
          message: error.userMessage,
          onRetry: onRetry,
          actionLabel: retryLabel ?? _chromeTryAgain,
        );
      case ApiErrorKind.validation:
        return ErrorCard(
          icon: Icons.report_gmailerrorred_rounded,
          message: error.userMessage,
          fieldErrors: error.fieldErrors,
        );
      case ApiErrorKind.auth:
        return ErrorCard(
          icon: Icons.lock_outline_rounded,
          message: error.userMessage,
          onRetry: onReLogin,
          actionLabel: reLoginLabel ?? _chromeLogInAgain,
        );
      case ApiErrorKind.server:
        return ErrorCard(
          icon: Icons.cloud_off_rounded,
          message: error.userMessage,
          onRetry: onRetry,
          actionLabel: retryLabel ?? _chromeTryAgain,
        );
      case ApiErrorKind.notFound:
        return ErrorCard(
          icon: Icons.search_off_rounded,
          message: error.userMessage,
        );
      case ApiErrorKind.unknown:
        return ErrorCard(
          icon: Icons.error_outline,
          message: error.userMessage,
          onRetry: onRetry,
          actionLabel: retryLabel ?? _chromeTryAgain,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.error),
            const SizedBox(height: AppSpacing.base),
            Text(message, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            if (fieldErrors != null && fieldErrors!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              ...fieldErrors!.entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    '• ${entry.key}: ${entry.value}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.error),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.base),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(actionLabel ?? _chromeTryAgain),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Loading card with centered spinner.
/// Usage: LoadingCard() or LoadingCard(message: 'Loading items...')
class LoadingCard extends StatelessWidget {
  final String? message;

  const LoadingCard({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.base),
              Text(message!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shimmer loading placeholder for lists/cards.
/// Usage: ShimmerLoadingCard()
class ShimmerLoadingCard extends StatelessWidget {
  const ShimmerLoadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final highlightColor = isDark ? Colors.grey[700]! : Colors.grey[100]!;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: Row(
          children: [
            Container(
              width: AppSpacing.xxl,
              height: AppSpacing.xxl,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(width: AppSpacing.base),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: AppSpacing.base,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    width: 100,
                    height: AppSpacing.md,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Form field with realtime validation. Unlike a raw `TextFormField` with
/// `autovalidateMode: AutovalidateMode.disabled`, this field shows the
/// validator's error immediately after the user blurs the field the first
/// time — not only when they tap Submit. Matches what "shipped" apps feel
/// like: mistakes surface the moment the user moves on, not at the end.
///
/// ```dart
/// ValidatedTextField(
///   controller: emailCtrl,
///   label: 'E-post',
///   validator: (v) => (v?.contains('@') ?? false) ? null : 'Ogiltig e-post',
///   keyboardType: TextInputType.emailAddress,
/// )
/// ```
class ValidatedTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int? maxLines;
  final int? maxLength;
  final bool enabled;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final bool autofocus;

  const ValidatedTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  @override
  State<ValidatedTextField> createState() => _ValidatedTextFieldState();
}

class _ValidatedTextFieldState extends State<ValidatedTextField> {
  final FocusNode _focus = FocusNode();
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus && widget.controller.text.isNotEmpty && !_touched) {
        setState(() => _touched = true);
      }
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      focusNode: _focus,
      enabled: widget.enabled,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      maxLength: widget.maxLength,
      autofocus: widget.autofocus,
      autovalidateMode: _touched ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
      validator: widget.validator,
      onChanged: (v) {
        if (!_touched && v.isNotEmpty) setState(() => _touched = true);
        widget.onChanged?.call(v);
      },
      onFieldSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        prefixIcon: widget.prefixIcon,
        suffixIcon: widget.suffixIcon,
      ),
    );
  }
}

/// Scaffold wrapper that automatically adds viewInsets.bottom padding when
/// the soft keyboard is open, so form fields aren't hidden. Use instead of
/// a raw `Scaffold` for any screen with input fields.
///
/// ```dart
/// return KeyboardAwareScaffold(
///   appBar: AppBar(...),
///   body: Padding(...),  // form fields inside
/// );
/// ```
class KeyboardAwareScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;

  const KeyboardAwareScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;
    return Scaffold(
      appBar: appBar,
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: viewInsets.bottom),
            child: body,
          ),
        ),
      ),
    );
  }
}

/// Skeleton list — renders N `ShimmerLoadingCard` rows for the common
/// "loading a list" pattern. Prefer over a bare `CircularProgressIndicator`
/// for list/feed screens: the shimmer rows preserve layout dimensions so
/// the UI doesn't jump when real data arrives.
///
/// ```dart
/// state.when(
///   loading: () => const SkeletonList(count: 5),
///   error: (e, _) => ErrorCard.fromApiError(e as ApiError),
///   data: (items) => ListView(...),
/// )
/// ```
class SkeletonList extends StatelessWidget {
  final int count;
  final EdgeInsets? padding;

  const SkeletonList({super.key, this.count = 5, this.padding});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: padding ?? const EdgeInsets.all(AppSpacing.base),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      itemBuilder: (_, __) => const ShimmerLoadingCard(),
    );
  }
}

/// Form section with a title header and grouped children.
/// Usage: FormSection(title: 'Personal Info', children: [TextFormField(...), ...])
class FormSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final EdgeInsets? padding;

  const FormSection({super.key, required this.title, required this.children, this.padding});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }
}

/// Circular avatar with initials derived from a name.
/// Usage: AvatarCircle(name: 'John Doe', radius: 24)
class AvatarCircle extends StatelessWidget {
  final String name;
  final double radius;
  final String? imageUrl;

  const AvatarCircle({super.key, required this.name, this.radius = 20, this.imageUrl});

  String get _initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  Color get _color {
    final hash = name.codeUnits.fold(0, (prev, c) => prev + c);
    return AppColors.avatarPalette[hash % AppColors.avatarPalette.length];
  }

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CircleAvatar(radius: radius, backgroundImage: NetworkImage(imageUrl!));
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: _color,
      child: Text(_initials, style: TextStyle(color: Colors.white, fontSize: radius * 0.7, fontWeight: FontWeight.w600)),
    );
  }
}

/// Wrap every list item with this so first-paint cascades instead of popping
/// in all at once. Fades + slides the child in with a 40ms stagger per
/// [index]. Total cascade clamps at ~520ms so long lists don't feel sluggish.
///
/// ```dart
/// ListView.builder(
///   itemCount: items.length,
///   itemBuilder: (c, i) => AnimatedListItem(
///     index: i,
///     child: ItemCard(item: items[i]),
///   ),
/// );
/// ```
class AnimatedListItem extends StatelessWidget {
  const AnimatedListItem({
    super.key,
    required this.index,
    required this.child,
    this.perItemStagger = const Duration(milliseconds: 40),
    this.maxTotalDelay = AppMotion.slow,
  });

  final int index;
  final Widget child;
  final Duration perItemStagger;
  final Duration maxTotalDelay;

  @override
  Widget build(BuildContext context) {
    final raw = perItemStagger * index;
    final delay = raw > maxTotalDelay ? maxTotalDelay : raw;
    return child
        .animate()
        .fadeIn(delay: delay, duration: 280.ms, curve: Curves.easeOutCubic)
        .slideY(begin: 0.06, end: 0, delay: delay, duration: 280.ms, curve: Curves.easeOutCubic);
  }
}

/// Skeleton that matches a typical detail screen shape (hero image + two
/// text blocks). Use on detail screens during the initial fetch instead of
/// a bare `CircularProgressIndicator` — keeps the layout from jumping when
/// real data arrives.
class SkeletonDetail extends StatelessWidget {
  const SkeletonDetail({super.key, this.heroHeight = 200});

  final double heroHeight;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final highlight = isDark ? Colors.grey[700]! : Colors.grey[100]!;
    Widget block(double width, double height) => Shimmer.fromColors(
          baseColor: base,
          highlightColor: highlight,
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
          ),
        );
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Shimmer.fromColors(
            baseColor: base,
            highlightColor: highlight,
            child: Container(
              height: heroHeight,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 20),
          block(double.infinity, 24),
          const SizedBox(height: 10),
          block(220, 16),
          const SizedBox(height: AppSpacing.lg),
          block(double.infinity, 12),
          const SizedBox(height: AppSpacing.sm),
          block(double.infinity, 12),
          const SizedBox(height: AppSpacing.sm),
          block(180, 12),
        ],
      ),
    );
  }
}
