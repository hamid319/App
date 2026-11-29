import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/app/theme.dart';
import 'package:outwego/common/models/group_model.dart';
import 'package:outwego/common/models/place_model.dart';
import 'package:outwego/common/models/user_model.dart';
import 'package:outwego/common/utils/group_swipes.dart';
import 'package:outwego/features/auth/logic/auth_controller.dart';
import 'package:outwego/features/group/logic/group_controller.dart';
import 'package:outwego/features/group/logic/swipe_hint_controller.dart';
import 'package:outwego/features/group/logic/trip_controller.dart';
import 'package:outwego/features/group/ui/trip_swipe_screen.dart';
import 'package:outwego/l10n/app_localizations.dart';

class _StaticAuth extends AuthController {
  @override
  Future<UserModel?> build() async =>
      const UserModel(uid: 'me', email: 'me@example.com');
}

class _NoHint extends SwipeHintController {
  @override
  Future<bool> build() async => false;
}

Future<void> _pumpDeck(WidgetTester tester, List<String> members,
    {bool finished = true}) async {
  final group = GroupModel(
    groupId: 'g1',
    groupName: 'Trip',
    members: members,
    ownerUid: 'me',
    invite: const GroupInvite(code: 'ABC123'),
  );
  await tester.pumpWidget(ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(_StaticAuth.new),
      swipeHintProvider.overrideWith(_NoHint.new),
      userGroupsProvider.overrideWith((ref) => Stream.value([group])),
      tripSwipePlacesProvider.overrideWith((ref, id) async => const [
            PlaceModel(id: 'p1', name: 'Oceanarium', lat: 38.76, lng: -9.09),
          ]),
      // With a vote for every place the deck is finished.
      tripSwipesProvider.overrideWith((ref, id) => Stream.value([
            if (finished)
              const MemberSwipes(uid: 'me', votes: {'p1': SwipeVote.like}),
          ])),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const TripSwipeScreen(groupId: 'g1'),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('alone, the finished deck offers to invite friends',
      (tester) async {
    await _pumpDeck(tester, const ['me']);

    expect(find.textContaining('already on the wishlist'), findsOneWidget);
    expect(find.text('Invite friends'), findsOneWidget);
    expect(find.text('To the wishlist'), findsOneWidget);
  });

  testWidgets('in a group, the finished deck waits for the others',
      (tester) async {
    await _pumpDeck(tester, const ['me', 'lea']);

    expect(find.text('Invite friends'), findsNothing);
    expect(find.text('To the wishlist'), findsOneWidget);
  });

  testWidgets('alone there is no veto', (tester) async {
    await _pumpDeck(tester, const ['me'], finished: false);
    expect(find.text('Veto'), findsNothing);
  });

  testWidgets('in a group the veto is offered', (tester) async {
    await _pumpDeck(tester, const ['me', 'lea'], finished: false);
    expect(find.text('Veto'), findsOneWidget);
  });
}
