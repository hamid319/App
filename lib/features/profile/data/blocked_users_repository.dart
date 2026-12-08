import 'package:cloud_firestore/cloud_firestore.dart';

/// People whose reviews the user has hidden ("block"). One private doc,
/// `users/{uid}/moderation/blocked`, with `names: {uid: name}` (the name
/// as shown on the review, for the list in settings). Only the owner reads
/// and writes it; reviews are filtered on the device.
class BlockedUsersRepository {
  BlockedUsersRepository([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// Keep in sync with firestore.rules (users/{uid}/moderation/blocked).
  static const maxBlocked = 500;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid).collection('moderation').doc('blocked');

  Stream<Map<String, String>> watch(String uid) =>
      _doc(uid).snapshots().map((snap) {
        final names = snap.data()?['names'];
        if (names is! Map) return const {};
        return {
          for (final e in names.entries)
            if (e.key is String) e.key as String: '${e.value ?? ''}',
        };
      });

  Future<void> block(String uid,
      {required String blockedUid, required String name}) {
    return _doc(uid).set({
      'names': {blockedUid: name.length > 80 ? name.substring(0, 80) : name},
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> unblock(String uid, String blockedUid) {
    return _doc(uid).set({
      'names': {blockedUid: FieldValue.delete()},
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
