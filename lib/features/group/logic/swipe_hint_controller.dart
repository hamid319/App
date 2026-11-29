import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/preferences_service.dart';

/// Whether the trip swipe deck shows its "how swiping works" hint: once per
/// device, until the user taps "Got it".
final swipeHintProvider =
    AsyncNotifierProvider<SwipeHintController, bool>(SwipeHintController.new);

class SwipeHintController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async => !await PreferencesService.hasSeenSwipeHint();

  Future<void> dismiss() async {
    state = const AsyncData(false);
    await PreferencesService.setSwipeHintSeen();
  }
}
