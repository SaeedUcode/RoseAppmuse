import 'package:flutter/widgets.dart';
import '../design/spacing.dart';

/// Heads-up display overlay for games. Positions 4 optional slot
/// widgets in the 4 corners of a fullscreen stage. Pointer-events on
/// the HUD pass through to the stage EXCEPT inside slot widgets that
/// handle their own gestures (e.g. an `IconButton` for pause).
///
/// Wrap in `SafeArea` internally so HUD elements don't collide with
/// the status bar / home indicator / gesture insets.
///
/// ```dart
/// HudOverlay(
///   topLeft: Text('Score: $score', style: ...),
///   topRight: IconButton(icon: Icon(Icons.pause), onPressed: _pause),
///   bottomLeft: TimerText(seconds: remaining),
///   bottomRight: LivesBadge(count: lives),
/// )
/// ```
class HudOverlay extends StatelessWidget {
  const HudOverlay({
    super.key,
    this.topLeft,
    this.topRight,
    this.bottomLeft,
    this.bottomRight,
    this.padding = const EdgeInsets.all(AppSpacing.base),
  });

  final Widget? topLeft;
  final Widget? topRight;
  final Widget? bottomLeft;
  final Widget? bottomRight;

  /// Inset around each corner slot. Default 16 logical px.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: padding,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (topLeft != null)
              Align(alignment: Alignment.topLeft, child: topLeft!),
            if (topRight != null)
              Align(alignment: Alignment.topRight, child: topRight!),
            if (bottomLeft != null)
              Align(alignment: Alignment.bottomLeft, child: bottomLeft!),
            if (bottomRight != null)
              Align(alignment: Alignment.bottomRight, child: bottomRight!),
          ],
        ),
      ),
    );
  }
}
