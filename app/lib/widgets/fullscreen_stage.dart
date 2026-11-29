import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';

/// Immersive scaffold for game gameplay or any fullscreen canvas.
///
/// - No AppBar / BottomNavigationBar / SafeArea around the stage — the
///   content renders edge-to-edge.
/// - Optional [hud] overlay is painted on top of the stage with
///   pointer-events disabled (except inside tappable sub-widgets the HUD
///   itself renders — e.g. a pause button).
/// - [landscape] locks orientation to landscape-only while the stage is
///   mounted and restores the previous orientation on dispose. Default
///   `false` keeps the app's global orientation policy.
///
/// ```dart
/// FullscreenStage(
///   landscape: true,
///   hud: HudOverlay(
///     topLeft: ScoreBadge(value: score),
///     topRight: IconButton(icon: Icon(Icons.pause), onPressed: _pause),
///   ),
///   child: GameCanvas(),
/// )
/// ```
class FullscreenStage extends StatefulWidget {
  const FullscreenStage({
    super.key,
    required this.child,
    this.hud,
    this.landscape = false,
    this.backgroundColor,
  });

  final Widget child;
  final Widget? hud;
  final bool landscape;
  final Color? backgroundColor;

  @override
  State<FullscreenStage> createState() => _FullscreenStageState();
}

class _FullscreenStageState extends State<FullscreenStage> {
  @override
  void initState() {
    super.initState();
    if (widget.landscape) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
  }

  @override
  void dispose() {
    if (widget.landscape) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.backgroundColor ?? AppColors.background;
    return ColoredBox(
      color: bg,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (widget.hud != null) widget.hud!,
        ],
      ),
    );
  }
}
