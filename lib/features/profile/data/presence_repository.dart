import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../common/models/travel_presence.dart';

/// Travel statuses (`presence/{uid}`): each user writes only their own,
/// travel friends listed in `visibleTo` may read it (firestore.rules).
class PresenceRepository {
  PresenceRepository([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('presence');

  /// Statuses shared with [uid]; one query, stale ones filtered on the
  /// device (an end-date filter would need a composite index).
  Stream<List<TravelPresence>> watchSharedWith(String uid) =>
      _col.where('visibleTo', arrayContains: uid).snapshots().map((snap) => [
            for (final d in snap.docs) TravelPresence.fromJson(d.id, d.data()),
          ]);

  Future<void> save(TravelPresence presence, List<String> visibleTo) =>
      _col.doc(presence.uid).set({
        ...presence.toJson(visibleTo: visibleTo),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Future<void> delete(String uid) => _col.doc(uid).delete();
}
