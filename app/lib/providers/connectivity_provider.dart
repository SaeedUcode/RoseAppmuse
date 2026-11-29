import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the device currently has a usable network link. `true` == online.
///
/// Built on `connectivity_plus`, which reports reachability changes (wifi,
/// mobile, ethernet, vpn, none). We coalesce everything non-`none` to
/// online. This is network-availability only — a server outage is still
/// reported as online; surface that via the `ApiError.network` retry path,
/// not this provider.
///
/// Used by `OfflineBanner` at the root shell, and can be read from any
/// provider that wants to short-circuit network calls when offline (prefer
/// cached data or the local ObjectBox store instead of a failing request).
class ConnectivityNotifier extends StateNotifier<bool> {
  ConnectivityNotifier() : super(true) {
    _init();
  }

  final _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _sub;

  Future<void> _init() async {
    try {
      final initial = await _connectivity.checkConnectivity();
      _update(initial);
      _sub = _connectivity.onConnectivityChanged.listen(_update);
    } catch (_) {
      // Platform without connectivity support (rare) — assume online and
      // let HTTP errors fall through to the normal retry UI.
      state = true;
    }
  }

  void _update(List<ConnectivityResult> results) {
    final online = results.any((r) => r != ConnectivityResult.none);
    if (online != state) state = online;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final connectivityProvider = StateNotifierProvider<ConnectivityNotifier, bool>(
  (ref) => ConnectivityNotifier(),
);
