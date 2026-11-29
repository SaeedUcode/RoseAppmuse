import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/secure_store.dart';

/// Tracks whether the user has seen the first-launch onboarding tour.
/// Persisted via the timeout-hardened `secureStore` so the tour survives app
/// restarts (and a slow keystore can never freeze the boot check). Uninstall
/// wipes it.
///
/// Usage from router redirect:
/// ```dart
/// if (authState is Authenticated && !ref.read(firstLaunchProvider).seenTour) {
///   return '/welcome';
/// }
/// ```
class FirstLaunchState {
  final bool loaded;
  final bool seenTour;
  const FirstLaunchState({this.loaded = false, this.seenTour = false});
  FirstLaunchState copyWith({bool? loaded, bool? seenTour}) =>
      FirstLaunchState(loaded: loaded ?? this.loaded, seenTour: seenTour ?? this.seenTour);
}

class FirstLaunchNotifier extends StateNotifier<FirstLaunchState> {
  FirstLaunchNotifier() : super(const FirstLaunchState()) {
    _load();
  }

  static const _key = 'seen_onboarding_tour_v1';

  Future<void> _load() async {
    // secureStore.read never throws or hangs (timeout → null), so a keystore
    // glitch simply defaults to "not seen"; the next write fixes it.
    final value = await secureStore.read(_key);
    state = FirstLaunchState(loaded: true, seenTour: value == '1');
  }

  Future<void> markTourSeen() async {
    state = state.copyWith(seenTour: true);
    await secureStore.write(_key, '1');
  }

  /// Testing / re-onboarding flow — wipes the flag so the tour shows
  /// again next time. Not exposed in the default settings UI; add a
  /// developer switch if you want it user-facing.
  Future<void> resetTour() async {
    state = state.copyWith(seenTour: false);
    await secureStore.delete(_key);
  }
}

final firstLaunchProvider = StateNotifierProvider<FirstLaunchNotifier, FirstLaunchState>(
  (ref) => FirstLaunchNotifier(),
);
