import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../../common/models/group_model.dart';
import '../../../common/models/journal_entry.dart';
import '../../../common/models/place_model.dart';
import '../../../common/models/sync_status.dart';
import '../../../common/models/trip_expense.dart';
import '../../../common/models/trip_idea.dart';
import '../../../common/models/trip_plan.dart';
import '../../../common/models/trip_poll.dart';
import '../../../common/utils/day_route.dart';
import '../../../common/utils/expense_split.dart';
import '../../../common/utils/group_swipes.dart';
import '../../../common/utils/passport_stamps.dart';
import '../../../common/utils/trip_days.dart';
import '../../../common/widgets/member_avatar.dart' show friendlyMemberName;
import '../../../core/config/app_config.dart';
import '../../../core/services/maps_availability.dart';
import '../../../main_providers.dart';
import '../../auth/logic/auth_controller.dart';
import '../../swipe/data/places_repository.dart';
import '../data/journal_repository.dart';
import '../data/receipt_scan_repository.dart';
import '../data/trip_repository.dart';
import 'group_controller.dart';
import '../../../common/models/trip_plan_prefs.dart';
import '../../../common/utils/plan_check.dart';

/// One trip (group) of the signed-in user, live from [userGroupsProvider].
/// Data is null when the user is not (or no longer) a member.
final tripProvider =
    Provider.family<AsyncValue<GroupModel?>, String>((ref, groupId) {
  return ref.watch(userGroupsProvider).whenData((groups) {
    for (final g in groups) {
      if (g.groupId == groupId) return g;
    }
    return null;
  });
});

final tripIdeasProvider = StreamProvider.autoDispose
    .family<List<TripIdea>, String>((ref, groupId) =>
        ref.watch(tripRepositoryProvider).streamIdeas(groupId));

/// Every member's swipes on the trip's deck.
final tripSwipesProvider = StreamProvider.autoDispose
    .family<List<MemberSwipes>, String>((ref, groupId) =>
        ref.watch(tripRepositoryProvider).streamSwipes(groupId));

/// How the group answered each place it swiped on.
final tripSwipeTallyProvider = Provider.autoDispose
    .family<Map<String, PlaceTally>, String>((ref, groupId) {
  final swipes = ref.watch(tripSwipesProvider(groupId)).value ?? const [];
  final members = ref.watch(tripProvider(groupId)).value?.members ?? const [];
  return tallySwipes(swipes, members);
});

/// The wishlist as the screens show it: the ideas plus the group's swipe
/// matches, best liked first.
final tripWishlistProvider = Provider.autoDispose
    .family<AsyncValue<List<TripIdea>>, String>((ref, groupId) {
  final tally = ref.watch(tripSwipeTallyProvider(groupId));
  final members = ref.watch(tripProvider(groupId)).value?.members ?? const [];
  return ref
      .watch(tripIdeasProvider(groupId))
      .whenData((ideas) => wishlistWithMatches(ideas, tally, members.length));
});

/// The places the group swipes on: the trip city's sights, best known
/// first and in the same order for everyone, so matches come early.
final tripSwipePlacesProvider = FutureProvider.autoDispose
    .family<List<PlaceModel>, String>((ref, groupId) async {
  // Only a change of city reloads the deck, not every trip update.
  final cityId =
      ref.watch(tripProvider(groupId).select((t) => t.value?.location?.cityId));
  final location = ref.read(tripProvider(groupId)).value?.location;
  if (cityId == null || location == null) return const [];
  final repo = ref.read(placesRepositoryProvider);
  final curated =
      await repo.loadCityPlaces(PlacesRepository.curatedCityId(location));
  final sights =
      curated.where((p) => !p.isVenue).take(AppConfig.groupDeckSize).toList();
  if (sights.isNotEmpty) return sights;
  // A city without a curated import: the shared pool, in a fixed order.
  final pool =
      await repo.fetchPlacesForCity(location, limit: AppConfig.maxPlacesLimit);
  return pool..sort((a, b) => a.id.compareTo(b.id));
});

/// The deck for the count on the trip page's swipe button. Waits until
/// the page has slid in: the count is not worth a stutter in the
/// transition.
final tripSwipeBadgePlacesProvider = FutureProvider.autoDispose
    .family<List<PlaceModel>, String>((ref, groupId) async {
  final settled = Completer<void>();
  final timer = Timer(const Duration(milliseconds: 400), settled.complete);
  ref.onDispose(timer.cancel);
  await settled.future;
  return ref.watch(tripSwipePlacesProvider(groupId).future);
});

final tripPollsProvider = StreamProvider.autoDispose
    .family<List<TripPoll>, String>((ref, groupId) =>
        ref.watch(tripRepositoryProvider).streamPolls(groupId));

final tripExpensesProvider = StreamProvider.autoDispose
    .family<List<TripExpense>, String>((ref, groupId) =>
        ref.watch(tripRepositoryProvider).streamExpenses(groupId));

final receiptScanRepositoryProvider =
    Provider<ReceiptScanRepository>((ref) => ReceiptScanRepository());

/// Receipt lines each member took, for the balances and the claim screen.
final tripClaimsProvider = StreamProvider.autoDispose
    .family<ReceiptClaims, String>((ref, groupId) =>
        ref.watch(tripRepositoryProvider).streamClaims(groupId));

/// Whether Mapbox has a token, for the trip maps.
final mapsConfiguredProvider =
    FutureProvider<bool>((ref) => MapsAvailability().isConfigured());

final journalRepositoryProvider =
    Provider<JournalRepository>((ref) => JournalRepository());

/// The trip's journal, by day then time.
final tripJournalProvider = StreamProvider.autoDispose
    .family<List<JournalEntry>, String>((ref, groupId) =>
        ref.watch(journalRepositoryProvider).streamEntries(groupId));

/// Offline / unsent-changes state of one trip, for the trip screens.
final tripSyncStatusProvider = StreamProvider.autoDispose
    .family<SyncStatus, String>((ref, groupId) =>
        ref.watch(tripRepositoryProvider).streamTripSyncStatus(groupId));

/// Offline / unsent-changes state of the trips list.
final tripsSyncStatusProvider = StreamProvider.autoDispose<SyncStatus>((ref) {
  final uid = ref.watch(authControllerProvider).value?.uid;
  if (uid == null) return Stream.value(SyncStatus.synced);
  return ref.watch(tripRepositoryProvider).streamTripsSyncStatus(uid);
});

/// Places by id in the given order; the key is the ids joined with '|'.
final tripPlacesProvider =
    FutureProvider.autoDispose.family<List<PlaceModel>, String>((ref, key) {
  final ids = key.isEmpty ? <String>[] : key.split('|');
  return ref.watch(placesRepositoryProvider).loadPlacesByIds(ids);
});

/// Key for [tripPlacesProvider]: stable for the same set of ids.
String placesKey(Iterable<String> ids) =>
    (ids.toSet().toList()..sort()).join('|');

/// Curated places of the trip's city, best-known first: the cover photo
/// and suggestions for new ideas. Empty for cities without the import.
final tripCityPlacesProvider =
    FutureProvider.family<List<PlaceModel>, String>((ref, cityKey) async {
  if (cityKey.isEmpty) return const [];
  try {
    return await ref
        .read(placesRepositoryProvider)
        .loadCityPlaces(cityKey, limit: 60);
  } catch (_) {
    return const [];
  }
});

/// Cover of a curated city for the destination cards: its best-known place
/// with a photo, from at most three reads (cached by the repository).
final cityCoverProvider =
    FutureProvider.family<PlaceModel?, String>((ref, cityId) async {
  try {
    final places = await ref
        .read(placesRepositoryProvider)
        .loadCityPlaces(cityId, limit: 3);
    return places.where((p) => p.imageUrls.isNotEmpty).firstOrNull ??
        places.firstOrNull;
  } catch (_) {
    return null;
  }
});

/// [tripCityPlacesProvider] key of a trip, '' without a location.
String tripCityKey(GroupModel group) => group.location == null
    ? ''
    : PlacesRepository.curatedCityId(group.location!);

/// The signed-in user's own PayPal handle, from their private profile.
/// Read again each time the costs screen opens, so an edit in the settings
/// shows up.
final myPaypalHandleProvider = FutureProvider.autoDispose<String?>((ref) async {
  final uid = ref.watch(authControllerProvider.select((s) => s.value?.uid));
  if (uid == null) return null;
  final profile =
      await ref.watch(profileRepositoryProvider).getUserProfile(uid);
  return profile.paypalHandle;
});

/// PayPal handle shared with current members of this trip.
final tripPaymentHandleProvider = FutureProvider.autoDispose
    .family<String?, ({String groupId, String uid})>((ref, key) async {
  final me = ref.watch(authControllerProvider).value;
  final members = ref.watch(tripProvider(key.groupId)).value?.members;
  if (me == null ||
      members == null ||
      !members.contains(me.uid) ||
      !members.contains(key.uid)) {
    return null;
  }
  return ref
      .watch(profileRepositoryProvider)
      .getTripPaymentHandle(key.groupId, key.uid);
});

/// Number of open polls of a trip, for the trips list.
final openPollCountProvider =
    Provider.autoDispose.family<int, String>((ref, groupId) {
  final polls = ref.watch(tripPollsProvider(groupId)).value ?? const [];
  return polls.where((p) => !p.closed).length;
});

final tripActionsProvider =
    NotifierProvider<TripActions, void>(TripActions.new);

/// Bytes and pixel size of a picked photo, read from the header without
/// decoding.
Future<JournalPhotoUpload> readJournalPhoto(XFile file) async {
  final bytes = await file.readAsBytes();
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  final descriptor = await ui.ImageDescriptor.encoded(buffer);
  final size = (width: descriptor.width, height: descriptor.height);
  descriptor.dispose();
  buffer.dispose();
  return (bytes: bytes, width: size.width, height: size.height);
}

/// Album uploads under way, per trip: photos done and in all.
final albumUploadProvider =
    NotifierProvider<AlbumUpload, Map<String, ({int done, int total})>>(
        AlbumUpload.new);

/// Uploads many photos to a trip's album, one after the other. Each photo
/// becomes its own entry (no text), so it can be deleted on its own and
/// the journal rules need no change. Global, so leaving the album does
/// not stop it; closing the app does.
class AlbumUpload extends Notifier<Map<String, ({int done, int total})>> {
  @override
  Map<String, ({int done, int total})> build() => const {};

  /// Uploads [files] for [day]; returns how many failed.
  Future<int> add(String groupId, DateTime day, List<XFile> files) async {
    final uid = ref.read(authControllerProvider).value?.uid;
    if (uid == null) throw StateError('Not authenticated');
    final repo = ref.read(journalRepositoryProvider);
    final key = journalDayKey(day);
    var failed = 0;
    for (final (i, file) in files.indexed) {
      _set(groupId, (done: i, total: files.length));
      try {
        await repo.addEntry(groupId,
            authorUid: uid,
            day: key,
            text: '',
            photos: [await readJournalPhoto(file)]);
      } catch (e) {
        // Offline or a broken file: the others still go up.
        debugPrint('Album upload: $e');
        failed++;
      }
    }
    state = {...state}..remove(groupId);
    await repo.announcePhotos(groupId,
        authorUid: uid, count: files.length - failed);
    return failed;
  }

  void _set(String groupId, ({int done, int total}) progress) =>
      state = {...state, groupId: progress};
}

/// Writes of the trip planning screens. Every action needs a signed-in user.
class TripActions extends Notifier<void> {
  @override
  void build() {}

  TripRepository get _repo => ref.read(tripRepositoryProvider);

  String get _uid {
    final uid = ref.read(authControllerProvider).value?.uid;
    if (uid == null) throw StateError('Not authenticated');
    return uid;
  }

  /// Checks in at the trip's city for the passport stamp when the device
  /// is near it. Returns null when checked in, else the distance in km.
  Future<int?> checkIn(GroupModel trip) async {
    final uid = _uid;
    final pos = await ref.read(locationServiceProvider).getCurrentLocation();
    final km = _km(pos, trip.location!);
    if (km > AppConfig.checkInRadiusKm) return km.round();
    _checkIn(uid, trip.location!);
    return null;
  }

  /// Checks in silently at those of [trips] the device is near, if the
  /// location is already allowed and on (never asks). Returns those.
  Future<List<GroupModel>> autoCheckIn(List<GroupModel> trips) async {
    final uid = _uid;
    final allowed = await Geolocator.checkPermission();
    if (allowed != LocationPermission.whileInUse &&
        allowed != LocationPermission.always) {
      return const [];
    }
    if (!await Geolocator.isLocationServiceEnabled()) return const [];
    final pos = await ref.read(locationServiceProvider).getCurrentLocation();
    final near = [
      for (final t in trips)
        if (_km(pos, t.location!) <= AppConfig.checkInRadiusKm) t,
    ];
    for (final t in near) {
      _checkIn(uid, t.location!);
    }
    return near;
  }

  double _km(Position pos, GroupLocation place) =>
      Geolocator.distanceBetween(
          pos.latitude, pos.longitude, place.lat, place.lng) /
      1000;

  // Not awaited: offline it is queued and applied locally at once.
  void _checkIn(String uid, GroupLocation place) =>
      unawaited(_repo.checkIn(uid, stampKey(place)));

  Future<void> addIdea(String groupId, String title, {String? placeId}) {
    final text = title.trim();
    final isLink = text.startsWith('http://') || text.startsWith('https://');
    return _repo.addIdea(
      groupId,
      title: text,
      uid: _uid,
      placeId: placeId,
      source: placeId == null && isLink ? IdeaSource.link : IdeaSource.manual,
    );
  }

  /// A match from the swipe deck has no idea document: its heart is the
  /// member's swipe vote.
  Future<void> toggleLike(String groupId, TripIdea idea) {
    final uid = _uid;
    if (isSwipeMatchIdea(idea)) {
      return _repo.setSwipeVote(groupId, uid, idea.placeId!,
          idea.isLikedBy(uid) ? SwipeVote.nope : SwipeVote.like);
    }
    return _repo.setIdeaLiked(groupId, idea.id, uid, !idea.isLikedBy(uid));
  }

  /// Records a swipe on [placeId]; null takes it back.
  Future<void> swipe(String groupId, String placeId, SwipeVote? vote) =>
      _repo.setSwipeVote(groupId, _uid, placeId, vote);

  /// Puts the member's one veto on [placeId]; null withdraws it.
  Future<void> setVeto(String groupId, String? placeId) =>
      _repo.setSwipeVeto(groupId, _uid, placeId);

  Future<void> deleteIdea(String groupId, String ideaId) =>
      _repo.deleteIdea(groupId, ideaId);

  Future<void> createPoll(
          String groupId, String question, List<String> options) =>
      _repo.createPoll(groupId,
          question: question, options: options, uid: _uid);

  /// Votes for [optionId]; tapping the own vote again takes it back.
  Future<void> vote(String groupId, TripPoll poll, String optionId) {
    final uid = _uid;
    final current = poll.voteOf(uid);
    return _repo.vote(
        groupId, poll.id, uid, current == optionId ? null : optionId);
  }

  Future<void> setPollClosed(String groupId, String pollId, bool closed) =>
      _repo.setPollClosed(groupId, pollId, closed);

  Future<void> addExpense(
    String groupId, {
    required String title,
    required int amountCents,
    required String paidBy,
    required List<String> participants,
    List<ReceiptItem> items = const [],
    int tipCents = 0,
  }) {
    final uid = _uid;
    return _repo.addExpense(
      groupId,
      TripExpense(
        id: '',
        title: title.trim(),
        amountCents: amountCents,
        paidBy: paidBy,
        participants: participants,
        createdBy: uid,
        items: items,
        tipCents: tipCents,
      ),
    );
  }

  /// Reads a receipt photo on the device (no upload).
  Future<ScannedReceipt> scanReceipt(XFile photo) =>
      ref.read(receiptScanRepositoryProvider).scan(photo.path);

  /// Takes or gives back one line of a receipt.
  Future<void> setClaim(
          String groupId, String expenseId, String itemId, bool claimed) =>
      _repo.setClaim(groupId, _uid, expenseId, itemId, claimed: claimed);

  /// Saves an edited expense; only its creator may.
  Future<void> updateExpense(String groupId, TripExpense expense) =>
      _repo.updateExpense(groupId, expense, uid: _uid);

  /// Deletes an expense; only its creator may.
  Future<void> deleteExpense(String groupId, TripExpense expense) =>
      _repo.deleteExpense(groupId, expense, uid: _uid);

  /// Adds a journal entry; [photos] are uploaded first (needs a
  /// connection), [onProgress] counts finished uploads.
  Future<void> addJournalEntry(
    String groupId, {
    required DateTime day,
    required String text,
    List<XFile> photos = const [],
    void Function(int done, int total)? onProgress,
  }) async {
    final uid = _uid;
    final uploads = [for (final f in photos) await readJournalPhoto(f)];
    await ref.read(journalRepositoryProvider).addEntry(
          groupId,
          authorUid: uid,
          day: journalDayKey(day),
          text: text,
          photos: uploads,
          onProgress: onProgress,
        );
    // A note pushes on its own; photos without text are announced as one.
    if (text.trim().isEmpty) {
      await ref
          .read(journalRepositoryProvider)
          .announcePhotos(groupId, authorUid: uid, count: uploads.length);
    }
  }

  Future<void> editJournalText(
          String groupId, JournalEntry entry, String text) =>
      ref.read(journalRepositoryProvider).editText(groupId, entry, text);

  Future<void> deleteJournalEntry(String groupId, JournalEntry entry) =>
      ref.read(journalRepositoryProvider).deleteEntry(groupId, entry);

  /// Saves a manually changed day plan (reorder, move, remove, swap days).
  /// The screen applies each change to the plan it shows, which follows
  /// the trip stream, so another member's change from before is kept.
  // shortcut: no transaction (they fail offline); two members editing in
  // the same second: the last write wins.
  Future<void> savePlan(String groupId, TripPlan plan) =>
      _repo.saveTripPlan(groupId, plan);

  /// Builds the trip's day plan from the wishlist ideas that have a place,
  /// most liked first, spread over the trip days as short walking routes,
  /// following the group's answers from the plan assistant ([prefs]): how
  /// many stops a day, half days at arrival and departure, and with
  /// [TripPlanPrefs.lunch] one restaurant or café at midday.
  Future<TripPlan> buildPlan(
    GroupModel group,
    List<TripIdea> ideas, {
    TripPlanPrefs prefs = const TripPlanPrefs(),
  }) async {
    final ranked = sortIdeasByLikes(ideas.where((i) => i.placeId != null));
    final places = await ref
        .read(placesRepositoryProvider)
        .loadPlacesByIds([for (final i in ranked) i.placeId!]);
    final byId = {for (final p in places) p.id: p};
    final sights = <RouteStop>[], food = <RouteStop>[];
    for (final idea in ranked) {
      final p = byId[idea.placeId];
      if (p == null) continue;
      final stop = RouteStop(id: p.id, lat: p.lat, lng: p.lng);
      (prefs.lunch && isFoodPlace(p) ? food : sights).add(stop);
    }
    // Only food on the wishlist: plan it as normal stops.
    if (sights.isEmpty) {
      sights.addAll(food);
      food.clear();
    }
    if (sights.isEmpty) throw StateError('No ideas with a place');
    var days = distributeStopsOverDays(
      sights,
      tripDayCount(group.tripStart, group.tripEnd),
      perDay: prefs.pace.maxPerDay,
      halfEdgeDays: prefs.halfEdgeDays,
    );
    if (food.isNotEmpty) {
      days = addLunchStops(
          days,
          {
            for (final s in [...sights, ...food]) s.id: s
          },
          food);
    }
    final plan = TripPlan(days: days, prefs: prefs);
    await _repo.saveTripPlan(group.groupId, plan);
    return plan;
  }
}

/// Gives the owner's groups an entry in `inviteCodes` (groups made before
/// that lookup existed have none, so their code could not be resolved).
/// Best effort and once per group per app run; watched by the trips list.
final inviteIndexBackfillProvider = Provider<void>((ref) {
  final me = ref.watch(authControllerProvider).value;
  final uid = me?.uid;
  final groups = ref.watch(userGroupsProvider).value ?? const <GroupModel>[];
  if (uid == null) return;
  final repo = ref.read(groupRepositoryProvider);
  for (final group in groups) {
    if (group.ownerUid != uid || !_indexedInvites.add(group.groupId)) continue;
    repo
        .ensureInviteIndex(group,
            ownerName: friendlyMemberName(me?.displayName))
        .catchError((Object _) {
      // Retried on the next app start.
      _indexedInvites.remove(group.groupId);
    });
  }
});

final Set<String> _indexedInvites = {};
