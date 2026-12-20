import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/core/services/push_service.dart';

/// FCM on iOS: the APNs token shows up after [apnsAfter] calls.
class _FakeMessaging implements FirebaseMessaging {
  _FakeMessaging(this.apnsAfter);
  final int apnsAfter;
  int apnsCalls = 0;

  @override
  Future<NotificationSettings> requestPermission({
    bool alert = true,
    bool announcement = false,
    bool badge = true,
    bool carPlay = false,
    bool criticalAlert = false,
    bool provisional = false,
    bool sound = true,
    bool providesAppNotificationSettings = false,
  }) async =>
      const NotificationSettings(
        alert: AppleNotificationSetting.enabled,
        announcement: AppleNotificationSetting.disabled,
        authorizationStatus: AuthorizationStatus.authorized,
        badge: AppleNotificationSetting.enabled,
        carPlay: AppleNotificationSetting.disabled,
        lockScreen: AppleNotificationSetting.enabled,
        notificationCenter: AppleNotificationSetting.enabled,
        showPreviews: AppleShowPreviewSetting.always,
        timeSensitive: AppleNotificationSetting.disabled,
        criticalAlert: AppleNotificationSetting.disabled,
        sound: AppleNotificationSetting.enabled,
        providesAppNotificationSettings: AppleNotificationSetting.disabled,
      );

  @override
  Future<String?> getAPNSToken() async =>
      ++apnsCalls > apnsAfter ? 'apns' : null;

  @override
  Future<String?> getToken({String? vapidKey}) async => 'fcm-token';

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    PushService.apnsWait = const Duration(seconds: 2);
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('iOS: waits for a late APNs token, then saves the FCM token', () async {
    final db = FakeFirebaseFirestore();
    final fcm = _FakeMessaging(2);
    await PushService(firestore: db, messaging: fcm).register('u1', 'de');
    final doc = await db.collection('pushTokens').doc('fcm-token').get();
    expect(doc.data()?['uid'], 'u1');
  });

  test('iOS: no APNs token in time saves nothing', () async {
    final db = FakeFirebaseFirestore();
    PushService.apnsWait = Duration.zero;
    await PushService(firestore: db, messaging: _FakeMessaging(99))
        .register('u1', 'de');
    final docs = await db.collection('pushTokens').get();
    expect(docs.docs, isEmpty);
  });
}
