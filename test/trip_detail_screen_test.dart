import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/app/theme.dart';
import 'package:outwego/common/models/group_model.dart';
import 'package:outwego/common/models/place_model.dart';
import 'package:outwego/common/models/trip_idea.dart';
import 'package:outwego/common/models/trip_poll.dart';
import 'package:outwego/common/models/user_model.dart';
import 'package:outwego/common/utils/group_swipes.dart';
import 'package:outwego/features/auth/logic/auth_controller.dart';
import 'package:outwego/features/group/logic/group_controller.dart';
import 'package:outwego/features/group/logic/trip_controller.dart';
import 'package:outwego/features/group/ui/trip_detail_screen.dart';
import 'package:outwego/l10n/app_localizations.dart';

class _StaticAuth extends AuthController {
  @override
  Future<UserModel?> build() async =>
      const UserModel(uid: 'me', email: 'me@example.com');
}

final _group = GroupModel(
  groupId: 'g1',
  groupName: 'Weekend trip',
  members: const ['me', 'lea'],
  ownerUid: 'me',
  tripStart: DateTime(2026, 10, 29),
  tripEnd: DateTime(2026, 10, 31),
  invite: const GroupInvite(code: 'ABC123'),
);

final _ideas = [
  TripIdea(
    id: 'i1',
    placeId: 'p1',
    title: 'Oceanarium',
    addedBy: 'lea',
    likedBy: const ['lea', 'me'],
    createdAt: DateTime(2026, 10, 1),
  ),
  TripIdea(
    id: 'i2',
    title: 'Sunset boat tour',
    addedBy: 'me',
    likedBy: const ['me'],
    createdAt: DateTime(2026, 10, 2),
  ),
];

const _poll = TripPoll(
  id: 'poll',
  question: 'Where do we stay?',
  options: [
    PollOption(id: 'o0', label: 'Apartment'),
    PollOption(id: 'o1', label: 'Hostel'),
  ],
  votes: {'lea': 'o0'},
  createdBy: 'lea',
);

Future<void> _pump(WidgetTester tester,
    {Locale locale = const Locale('en'),
    List<MemberSwipes> swipes = const [],
    GroupModel? group,
    List<TripIdea>? ideas}) async {
  await tester.binding.setSurfaceSize(const Size(390, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(_StaticAuth.new),
      userGroupsProvider.overrideWith((ref) => Stream.value([group ?? _group])),
      tripIdeasProvider
          .overrideWith((ref, id) => Stream.value(ideas ?? _ideas)),
      tripPollsProvider.overrideWith((ref, id) => Stream.value([_poll])),
      tripSwipesProvider.overrideWith((ref, id) => Stream.value(swipes)),
      tripSwipeBadgePlacesProvider.overrideWith((ref, id) async => const []),
      tripJournalProvider.overrideWith((ref, id) => Stream.value(const [])),
      tripExpensesProvider.overrideWith((ref, id) => Stream.value(const [])),
      tripClaimsProvider.overrideWith((ref, id) => Stream.value(const {})),
      tripPlacesProvider.overrideWith((ref, key) async => const [
            PlaceModel(id: 'p1', name: 'Oceanarium', lat: 38.76, lng: -9.09),
          ]),
      groupMemberNameProvider.overrideWith(
          (ref, uid) async => uid == 'lea' ? 'lea@example.com' : 'Hamid'),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const TripDetailScreen(groupId: 'g1'),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => dotenv.loadFromString(envString: 'GOOGLE_PLACES_API_KEY='));

  testWidgets('shows the overview, steps, poll and wishlist', (tester) async {
    await _pump(tester);

    expect(find.text('Weekend trip'), findsOneWidget);
    // Member names are resolved, never emails.
    expect(find.textContaining('Hamid, lea'), findsOneWidget);
    expect(find.textContaining('@'), findsNothing);

    // The dashboard leads into map, journal and costs, with their state.
    for (final tile in ['Map', 'Album', 'Costs', 'No photos']) {
      expect(find.text(tile), findsOneWidget);
    }
    // The journal is live now, no "soon" badge.
    expect(find.text('soon'), findsNothing);

    expect(find.text('Where do we stay?'), findsOneWidget);
    expect(find.text('1 of 2 voted'), findsOneWidget);
    expect(find.text('Apartment'), findsOneWidget);

    expect(find.text('Wishlist'), findsOneWidget);
    expect(find.text('+ Idea'), findsOneWidget);
    expect(find.text('Oceanarium'), findsOneWidget);
    expect(find.text('Sunset boat tour'), findsOneWidget);
    expect(find.text('by lea'), findsOneWidget);

    // Nobody knows to swipe first unless the screen says so.
    expect(find.text('How this trip works'), findsOneWidget);
    expect(find.text('0 of 3 done'), findsOneWidget);
    expect(find.text('Start swiping'), findsOneWidget);
    // The day plan is not offered before its turn.
    expect(find.text('Build day plan from 1 idea'), findsNothing);
    // Two members: inviting is done, so it is not shown.
    expect(find.text('Invite friends'), findsNothing);
    // Swipe and search add to the wishlist; phrases are for the trip.
    expect(find.text('Swipe'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    // Packing and phrases sit on the dashboard, not at the bottom.
    expect(find.text('For the trip'), findsNothing);
    expect(find.text('Packing list'), findsOneWidget);
    expect(find.text('Phrases'), findsOneWidget);
  });

  testWidgets('after swiping the wishlist is next, the plan can come early',
      (tester) async {
    await _pump(tester, swipes: const [
      MemberSwipes(uid: 'me', votes: {'p1': SwipeVote.like}),
    ]);

    expect(find.text('1 of 3 done'), findsOneWidget);
    expect(find.text('Start swiping'), findsNothing);
    expect(find.text('Search places'), findsOneWidget);
    // One idea has a place, so the plan can be built before there are 3.
    expect(find.text('Create the day plan now'), findsOneWidget);
  });

  testWidgets('without dates the owner sets them before the day plan',
      (tester) async {
    await _pump(
      tester,
      group: GroupModel(
        groupId: 'g1',
        groupName: 'Weekend trip',
        members: const ['me', 'lea'],
        ownerUid: 'me',
        invite: const GroupInvite(code: 'ABC123'),
      ),
      ideas: [
        for (final i in [1, 2, 3])
          TripIdea(
            id: 'i$i',
            placeId: 'p$i',
            title: 'Place $i',
            addedBy: 'me',
            likedBy: const ['me'],
            createdAt: DateTime(2026, 10, i),
          ),
      ],
      swipes: const [
        MemberSwipes(uid: 'me', votes: {'p1': SwipeVote.like}),
      ],
    );

    expect(find.text('2 of 3 done'), findsOneWidget);
    expect(find.text('Set the dates'), findsWidgets);
    expect(find.text('Create it for one day anyway'), findsOneWidget);
    expect(find.text('Build day plan from 3 ideas'), findsNothing);
  });

  testWidgets('German texts', (tester) async {
    await _pump(tester, locale: const Locale('de'));
    expect(find.text('Wunschliste'), findsOneWidget);
    expect(find.text('Album'), findsOneWidget);
    expect(find.text('Keine Fotos'), findsOneWidget);
    expect(find.text('So plant ihr eure Reise'), findsOneWidget);
    expect(find.text('Jetzt swipen'), findsOneWidget);
    expect(find.text('1 von 2 haben abgestimmt'), findsOneWidget);
  });

  testWidgets('alone the overview speaks to you and has no new poll',
      (tester) async {
    await _pump(
      tester,
      locale: const Locale('de'),
      group: GroupModel(
        groupId: 'g1',
        groupName: 'Weekend trip',
        members: const ['me'],
        ownerUid: 'me',
        tripStart: DateTime(2026, 10, 29),
        tripEnd: DateTime(2026, 10, 31),
        invite: const GroupInvite(code: 'ABC123'),
      ),
    );

    expect(find.text('So planst du deine Reise'), findsOneWidget);
    expect(find.text('So plant ihr eure Reise'), findsNothing);
    expect(find.text('Neue Abstimmung'), findsNothing);
    // Inviting stays possible, as an optional step.
    expect(find.text('Freunde einladen'), findsOneWidget);
  });

  testWidgets('the name stays pinned once the cover scrolls away',
      (tester) async {
    await _pump(tester);
    // A phone-sized screen, so the plan is longer than the screen.
    await tester.binding.setSurfaceSize(const Size(390, 700));
    await tester.pumpAndSettle();
    expect(find.text('Weekend trip'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.text('Weekend trip'), findsNWidgets(2));
  });
}
