import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../common/models/member_location.dart';

/// Members' current locations on a trip (`groups/{groupId}/locations/{uid}`):
/// each member writes only their own, members read all (firestore.rules).
class MemberLocationRepository {
  MemberLocationRepository([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String groupId) =>
      _db.collection('groups').doc(groupId).collection('locations');

  Stream<List<MemberLocation>> watch(String groupId) =>
      _col(groupId).snapshots().map((snap) => [
            for (final d in snap.docs) MemberLocation.fromJson(d.id, d.data()),
          ]);

  Future<void> save(String groupId, String uid, double lat, double lng) =>
      _col(groupId).doc(uid).set({
        'lat': lat,
        'lng': lng,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Future<void> delete(String groupId, String uid) =>
      _col(groupId).doc(uid).delete();
}
