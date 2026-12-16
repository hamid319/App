import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/services/auth_service.dart';
import 'core/services/calendar_service.dart';
import 'core/services/firestore_service.dart';
import 'core/services/location_service.dart';
import 'core/services/push_service.dart';
import 'core/services/social_sign_in_service.dart';
import 'core/services/trip_reminder_service.dart';
import 'common/models/group_model.dart';
import 'common/models/phrase_book.dart';
import 'common/models/travel_presence.dart';
import 'common/utils/travel_friends.dart';
import 'features/group/data/packing_repository.dart';
import 'features/phrases/data/phrase_repository.dart';
import 'features/group/data/trip_repository.dart';
import 'features/profile/data/blocked_users_repository.dart';
import 'features/profile/data/presence_repository.dart';
import 'features/profile/logic/travel_status_controller.dart';
import 'features/profile/data/profile_repository.dart';
import 'features/swipe/data/places_repository.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Native Google and Apple sign-in sheets (see [SocialSignInService]).
final socialSignInServiceProvider =
    Provider<SocialSignInService>((ref) => SocialSignInService());
final firestoreServiceProvider =
    Provider<FirestoreService>((ref) => FirestoreService());
final locationServiceProvider =
    Provider<LocationService>((ref) => LocationService());
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.read(firestoreServiceProvider)),
);
final placesRepositoryProvider = Provider<PlacesRepository>(
  (ref) => PlacesRepository(),
);

/// Local notifications (check-in reminders).
final pushServiceProvider = Provider<PushService>((ref) => PushService());
final tripReminderServiceProvider =
    Provider<TripReminderService>((ref) => TripReminderService());
final calendarServiceProvider =
    Provider<CalendarService>((ref) => CalendarService());

/// Trip planning data (ideas, polls, expenses). Global because screens of
/// other features (place detail, discover) add places to a trip.
final tripRepositoryProvider =
    Provider<TripRepository>((ref) => TripRepository());

/// The signed-in Firebase account for shared widgets outside the auth
/// feature: its uid and whether it is a guest. Null when signed out.
final currentAccountProvider =
    StreamProvider<({String uid, bool isGuest})?>((ref) {
  return ref.watch(authServiceProvider).userChanges().map((user) =>
      user == null ? null : (uid: user.uid, isGuest: user.isAnonymous));
});

/// People whose reviews the signed-in user hid. Global because the place
/// reviews (places) filter by it and settings (profile) lists it.
final blockedUsersRepositoryProvider =
    Provider<BlockedUsersRepository>((ref) => BlockedUsersRepository());

/// uid -> name of the blocked people; empty for guests and when signed out.
final blockedUsersProvider = StreamProvider<Map<String, String>>((ref) {
  final account = ref.watch(currentAccountProvider).value;
  if (account == null || account.isGuest) return Stream.value(const {});
  return ref.watch(blockedUsersRepositoryProvider).watch(account.uid);
});

/// The signed-in user's trips, the same data as the trips tab.
final myTripsProvider = StreamProvider<List<GroupModel>>((ref) {
  final uid = ref.watch(currentAccountProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(tripRepositoryProvider).streamUserTrips(uid);
});

/// Travel statuses (`presence/{uid}`). Global because the trips tab
/// (group) and the travel map (profile) both show travel friends.
final presenceRepositoryProvider =
    Provider<PresenceRepository>((ref) => PresenceRepository());

/// Whether travel friends see where the user travels (null: not asked);
/// keeps the user's own status in step while it is alive (app.dart).
final travelStatusProvider =
    AsyncNotifierProvider<TravelStatusController, bool?>(
        TravelStatusController.new);

/// Travel friends who are on a trip right now (people who share a trip
/// with the user and share their status), latest trip end first.
final friendsTravellingProvider = StreamProvider<List<TravelPresence>>((ref) {
  final account = ref.watch(currentAccountProvider).value;
  if (account == null || account.isGuest) return Stream.value(const []);
  final trips = ref.watch(myTripsProvider).value ?? const [];
  final blocked = ref.watch(blockedUsersProvider).value ?? const {};
  final friends =
      travelFriendUids(trips, account.uid, blocked.keys.toSet()).toSet();
  if (friends.isEmpty) return Stream.value(const []);
  return ref
      .watch(presenceRepositoryProvider)
      .watchSharedWith(account.uid)
      .map((all) => friendsTravelling(all, friends, DateTime.now()));
});

/// Cities the signed-in user checked in at on site (passport stamps).
final checkInsProvider = StreamProvider<Map<String, DateTime>>((ref) {
  final uid = ref.watch(currentAccountProvider).value?.uid;
  if (uid == null) return Stream.value(const {});
  return ref.watch(tripRepositoryProvider).streamCheckIns(uid);
});

/// Packing lists. Global because the profile (miles) and the reminders
/// need the trips the user has fully packed for.
final packingRepositoryProvider =
    Provider<PackingRepository>((ref) => PackingRepository());

/// Ids of the trips the signed-in user has fully packed for.
final packedTripIdsProvider = StreamProvider<Set<String>>((ref) {
  final uid = ref.watch(currentAccountProvider).value?.uid;
  if (uid == null) return Stream.value(const {});
  return ref.watch(packingRepositoryProvider).streamPackedTripIds(uid);
});

/// Whether a trip's wishlist already has an idea for a place.
final placeInTripProvider = StreamProvider.autoDispose
    .family<bool, ({String groupId, String placeId})>((ref, key) => ref
        .watch(tripRepositoryProvider)
        .streamHasPlaceIdea(key.groupId, key.placeId));

final phraseRepositoryProvider =
    Provider<PhraseRepository>((ref) => PhraseRepository());

/// The bundled phrasebook, loaded once. Global because the phrasebook and
/// the trip page (its language) both use it.
final phraseBookProvider = FutureProvider<PhraseBook>(
    (ref) => ref.watch(phraseRepositoryProvider).load());

/// Bumped when something outside Discover rewrites the saved Discover
/// preferences (onboarding's first city), so the Discover preferences
/// controller reloads them. Global so onboarding needs no swipe import.
final discoverPreferencesRevisionProvider =
    NotifierProvider<DiscoverPreferencesRevision, int>(
  DiscoverPreferencesRevision.new,
);

class DiscoverPreferencesRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

/// An invite code entered in onboarding before signing in. After the sign-in
/// `finishAccountEntry` (app/account_entry.dart) takes it and joins the trip.
/// Memory only: it is gone when the app restarts.
final pendingInviteCodeProvider =
    NotifierProvider<PendingInviteCode, String?>(PendingInviteCode.new);

class PendingInviteCode extends Notifier<String?> {
  @override
  String? build() => null;

  /// Stores [code] trimmed and upper-cased; empty clears it.
  void set(String? code) {
    final normalized = code?.trim().toUpperCase() ?? '';
    state = normalized.isEmpty ? null : normalized;
  }

  /// Returns the code and clears it, so it is used at most once.
  String? take() {
    final code = state;
    state = null;
    return code;
  }
}
