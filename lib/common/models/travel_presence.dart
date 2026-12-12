import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:meta/meta.dart';

import 'group_model.dart';

/// Where a travel friend is right now: the destination of their ongoing
/// trip (never a GPS position) and the day it ends. Stored in
/// `presence/{uid}` with `visibleTo`, the friends allowed to read it.
@immutable
class TravelPresence {
  const TravelPresence({
    required this.uid,
    required this.location,
    required this.until,
  });

  final String uid;
  final GroupLocation location;

  /// Last day of the trip; the status is stale after it.
  final DateTime until;

  factory TravelPresence.fromJson(String uid, Map<String, dynamic> json) {
    final until = json['until'];
    return TravelPresence(
      uid: uid,
      location: GroupLocation.fromJson(json),
      until: until is Timestamp ? until.toDate() : DateTime(1970),
    );
  }

  Map<String, dynamic> toJson({required List<String> visibleTo}) => {
        'countryCode': location.countryCode,
        'countryName': location.countryName,
        'cityId': location.cityId,
        'cityName': location.cityName,
        'lat': location.lat,
        'lng': location.lng,
        'until': Timestamp.fromDate(until),
        'visibleTo': visibleTo,
      };

  /// What the stored document depends on, to skip writes that change
  /// nothing.
  String signature(List<String> visibleTo) => [
        location.countryCode,
        location.cityId,
        until.toIso8601String(),
        ...visibleTo,
      ].join('|');
}
