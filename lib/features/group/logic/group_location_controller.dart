import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart'
    show AppLifecycleListener, AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../common/models/member_location.dart';
import '../../../core/services/preferences_service.dart';
import '../../../main_providers.dart';
import '../data/member_location_repository.dart';

final memberLocationRepositoryProvider =
    Provider<MemberLocationRepository>((ref) => MemberLocationRepository());

/// Members' points on a trip, live; only listened to while the map shows.
final memberLocationsProvider = StreamProvider.autoDispose
    .family<List<MemberLocation>, String>((ref, groupId) =>
        ref.watch(memberLocationRepositoryProvider).watch(groupId));

/// The trips whose group sees where the user is, kept on the device.
final groupLocationProvider =
    AsyncNotifierProvider<GroupLocationController, Set<String>>(
        GroupLocationController.new);

/// Shares the user's position with the groups in [state] while those trips
/// are under way and the app is open: a write at the first fix, then at
/// most once a minute when moved 50 m, and every 5 minutes as a sign of
/// life. No background location: closed, the point just ages.
class GroupLocationController extends AsyncNotifier<Set<String>> {
  StreamSubscription<Position>? _positions;
  Timer? _ticker;
  AppLifecycleListener? _lifecycle;
  bool _foreground = true;
  Set<String> _active = const {};
  Position? _last;
  bool _moved = false;
  bool _sentOnce = false;
  int _ticks = 0;

  @override
  Future<Set<String>> build() async {
    ref.listen(currentAccountProvider, (_, __) => _sync());
    ref.listen(myTripsProvider, (_, __) => _sync());
    _lifecycle = AppLifecycleListener(onStateChange: (s) {
      _foreground =
          s == AppLifecycleState.resumed || s == AppLifecycleState.inactive;
      _sync();
    });
    ref.onDispose(() {
      _stop();
      _lifecycle?.dispose();
    });
    final shared = await PreferencesService.getSharedLocationTrips();
    unawaited(Future.microtask(_sync));
    return shared;
  }

  /// Turns sharing with [groupId] on or off. False when the location
  /// permission was declined (sharing stays off).
  Future<bool> setSharing(String groupId, bool share) async {
    final uid = ref.read(currentAccountProvider).value?.uid;
    if (uid == null) return false;
    if (share && !await ref.read(locationServiceProvider).requestPermission()) {
      return false;
    }
    final next = {...?state.value};
    share ? next.add(groupId) : next.remove(groupId);
    state = AsyncData(next);
    await PreferencesService.setSharedLocationTrips(next);
    if (!share) {
      await ref.read(memberLocationRepositoryProvider).delete(groupId, uid);
    }
    _sync();
    return true;
  }

  void _sync() {
    final account = ref.read(currentAccountProvider).value;
    final trips = ref.read(myTripsProvider).value;
    final shared = state.value;
    if (account == null || account.isGuest || trips == null || shared == null) {
      _stop();
      return;
    }
    final (:active, :ended) = locationTrips(trips, shared, DateTime.now());
    if (ended.isNotEmpty) unawaited(_end(account.uid, shared, ended));
    final added = active.difference(_active).isNotEmpty;
    _active = active;
    if (active.isEmpty || !_foreground) {
      _stop();
    } else if (_positions == null) {
      _start();
    } else if (added && _sentOnce) {
      // A trip joined the shared ones: it gets the point right away.
      _send();
    }
  }

  /// A finished trip stops sharing for good, and its point goes.
  Future<void> _end(String uid, Set<String> shared, Set<String> ended) async {
    final next = shared.difference(ended);
    state = AsyncData(next);
    await PreferencesService.setSharedLocationTrips(next);
    final repo = ref.read(memberLocationRepositoryProvider);
    for (final g in ended) {
      await repo.delete(g, uid).catchError((Object e) {
        debugPrint('Group location: $e');
      });
    }
  }

  void _start() {
    _sentOnce = false;
    _positions = ref.read(locationServiceProvider).positions().listen(
      (p) {
        _last = p;
        _moved = true;
        if (!_sentOnce) _send();
      },
      onError: (Object e) => debugPrint('Group location: $e'),
    );
    _ticks = 0;
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      _ticks++;
      if (_moved || _ticks % 5 == 0) _send();
    });
  }

  void _stop() {
    _positions?.cancel();
    _positions = null;
    _ticker?.cancel();
    _ticker = null;
  }

  void _send() {
    final p = _last;
    final uid = ref.read(currentAccountProvider).value?.uid;
    if (p == null || uid == null) return;
    _sentOnce = true;
    _moved = false;
    final repo = ref.read(memberLocationRepositoryProvider);
    for (final g in _active) {
      // Not awaited: offline, the write waits for the network.
      unawaited(repo
          .save(g, uid, p.latitude, p.longitude)
          .catchError((Object e) => debugPrint('Group location: $e')));
    }
  }
}
