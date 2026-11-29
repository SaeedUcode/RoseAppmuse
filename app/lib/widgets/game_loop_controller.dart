import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Frame-loop host for gameplay screens with a lifecycle-safe [Ticker].
///
/// Owns the entire Ticker lifecycle so game code never has to get it
/// right by hand:
/// - The tick callback is `mounted`-guarded — a stray frame can never
///   call into a disposed State (`setState()` after dispose is the
///   dominant runtime crash class in games).
/// - The ticker is disposed BEFORE `super.dispose()`.
/// - The loop pauses automatically while the app is backgrounded
///   (WidgetsBindingObserver) and resumes on return; toggle [running]
///   for a programmatic pause (e.g. a pause menu).
///
/// [onTick] receives the total [Duration] the loop has been running
/// (monotonic across pauses) and a delta-time `dt` in seconds, clamped
/// to [maxDt] so a long gap (pause, backgrounded app, debugger break)
/// never produces one giant physics step.
///
/// ```dart
/// GameLoop(
///   running: !session.paused,
///   onTick: (elapsed, dt) {
///     setState(() => world.update(dt)); // safe: never fires after dispose
///   },
///   child: CustomPaint(painter: WorldPainter(world)),
/// )
/// ```
class GameLoop extends StatefulWidget {
  const GameLoop({
    super.key,
    required this.onTick,
    required this.child,
    this.running = true,
    this.maxDt = 1 / 15,
  });

  /// Called once per frame while [running] with the total elapsed time
  /// and the clamped delta-time in seconds.
  final void Function(Duration elapsed, double dt) onTick;

  final Widget child;

  /// Toggle to pause/resume the loop. The elapsed clock does not
  /// advance while paused.
  final bool running;

  /// Upper bound for `dt` in seconds. Default ~66 ms (one step at 15 fps).
  final double maxDt;

  @override
  State<GameLoop> createState() => _GameLoopState();
}

class _GameLoopState extends State<GameLoop>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;

  /// Elapsed accumulated over previous run segments (before each pause).
  Duration _accumulated = Duration.zero;

  /// Last raw elapsed value seen within the current run segment.
  Duration _segmentLast = Duration.zero;

  bool _appVisible = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_handleTick);
    if (widget.running) {
      _ticker.start();
    }
  }

  void _handleTick(Duration elapsed) {
    if (!mounted) {
      return;
    }
    final dtRaw = (elapsed - _segmentLast).inMicroseconds /
        Duration.microsecondsPerSecond;
    _segmentLast = elapsed;
    final dt = dtRaw.clamp(0.0, widget.maxDt).toDouble();
    widget.onTick(_accumulated + elapsed, dt);
  }

  @override
  void didUpdateWidget(GameLoop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.running != oldWidget.running) {
      _syncTicker();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appVisible = state == AppLifecycleState.resumed;
    _syncTicker();
  }

  void _syncTicker() {
    final shouldRun = widget.running && _appVisible;
    if (shouldRun && !_ticker.isActive) {
      // Ticker.start() restarts its elapsed clock from zero, so bank the
      // finished segment and reset the segment cursor.
      _segmentLast = Duration.zero;
      _ticker.start();
    } else if (!shouldRun && _ticker.isActive) {
      _accumulated += _segmentLast;
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
