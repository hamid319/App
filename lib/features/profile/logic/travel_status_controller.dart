import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/utils/travel_friends.dart';
import '../../../core/services/preferences_service.dart';
import '../../../main_providers.dart';

/// Whether travel friends see where the user travels (null: not asked
/// yet), and keeps `presence/{uid}` in step: the ongoing trip's
/// destination while sharing, nothing otherwise. Writes only on change.
class TravelStatusController extends AsyncNotifier<bool?> {
  bool _syncing = false;
  bool _again = false;

  @override
  Future<bool?> build() async {
    ref.listen(currentAccountProvider, (_, __) => _sync());
    ref.listen(myTripsProvider, (_, __) => _sync());
    ref.listen(blockedUsersProvider, (_, __) => _sync());
    final share = await PreferencesService.getShareTravelStatus();
    unawaited(Future.microtask(_sync));
    return share;
  }

  Future<void> setSharing(bool share) async {
    state = AsyncData(share);
    await PreferencesService.setShareTravelStatus(share);
    await _sync();
  }

  Future<void> _sync() async {
    if (_syncing) {
      _again = true;
      return;
    }
    _syncing = true;
    try {
      do {
        _again = false;
        await _syncOnce();
      } while (_again);
    } catch (e) {
      // Offline or signed out meanwhile: the next change tries again.
      debugPrint('Travel status: $e');
    } finally {
      _syncing = false;
    }
  }

  Future<void> _syncOnce() async {
    final account = ref.read(currentAccountProvider).value;
    final trips = ref.read(myTripsProvider).value;
    final blocked = ref.read(blockedUsersProvider).value;
    final share = await future;
    if (account == null || account.isGuest || trips == null) return;
    if (blocked == null || share == null) return;

    final uid = account.uid;
    final presence = share ? presenceOnTrip(trips, uid, DateTime.now()) : null;
    final friends = travelFriendUids(trips, uid, blocked.keys.toSet());
    final wanted = presence == null || friends.isEmpty
        ? '$uid:'
        : '$uid:${presence.signature(friends)}';
    final last = await PreferencesService.getPresenceSignature();
    // Never written on this device and nothing to share: nothing to delete
    // either, unless sharing was turned off.
    if (wanted == last || (last == null && share && wanted == '$uid:')) {
      return;
    }

    final repo = ref.read(presenceRepositoryProvider);
    if (presence == null || friends.isEmpty) {
      await repo.delete(uid);
    } else {
      await repo.save(presence, friends);
    }
    await PreferencesService.setPresenceSignature(wanted);
  }
}
