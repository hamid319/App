import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/app/theme.dart';
import 'package:outwego/common/models/group_model.dart';
import 'package:outwego/common/models/journal_entry.dart';
import 'package:outwego/common/models/user_model.dart';
import 'package:outwego/features/auth/logic/auth_controller.dart';
import 'package:outwego/features/group/logic/group_controller.dart';
import 'package:outwego/features/group/logic/trip_controller.dart';
import 'package:outwego/features/group/ui/journal_screen.dart';
import 'package:outwego/features/group/widgets/journal_photos.dart';
import 'package:outwego/l10n/app_localizations.dart';

class _StaticAuth extends AuthController {
  @override
  Future<UserModel?> build() async =>
      const UserModel(uid: 'me', email: 'me@example.com');
}

final _group = GroupModel(
  groupId: 'g1',
  groupName: 'Lisbon',
  members: const ['me', 'lea'],
  ownerUid: 'me',
  // Ended, so the recap button shows even without entries.
  tripStart: DateTime(2025, 10, 29),
  tripEnd: DateTime(2025, 10, 31),
);

Future<void> _pump(WidgetTester tester, List<JournalEntry> entries) async {
  await tester.binding.setSurfaceSize(const Size(390, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(_StaticAuth.new),
      userGroupsProvider.overrideWith((ref) => Stream.value([_group])),
      tripJournalProvider.overrideWith((ref, id) => Stream.value(entries)),
      groupMemberNameProvider.overrideWith((ref, uid) async => 'Lea'),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const JournalScreen(groupId: 'g1'),
    ),
  ));
  if (entries.isNotEmpty) {
    await tester.pumpAndSettle();
    return;
  }
  // Not pumpAndSettle: the empty state's duck keeps breathing.
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('empty journal invites the first memory', (tester) async {
    await _pump(tester, const []);
    expect(find.text('No photos yet'), findsOneWidget);
    expect(find.text('Photos'), findsOneWidget);
    expect(find.text('Note'), findsOneWidget);
    // The trip has ended, so the recap is one tap away.
    expect(find.byTooltip('View recap'), findsOneWidget);
    // Nothing to save yet.
    expect(find.byTooltip('Save all photos'), findsNothing);
  });

  testWidgets('a day shows everyone\'s photos in one grid', (tester) async {
    JournalPhoto photo(String id) => JournalPhoto(
        path: 'trips/g1/journal/$id/0.jpg',
        url: 'https://example.com/$id.jpg',
        width: 4,
        height: 3);
    await _pump(tester, [
      JournalEntry(
          id: 'a',
          authorUid: 'lea',
          day: '2025-10-30',
          text: '',
          photos: [photo('a')]),
      JournalEntry(
          id: 'b',
          authorUid: 'me',
          day: '2025-10-30',
          text: 'Pastéis',
          photos: [photo('b')]),
    ]);
    expect(find.byType(JournalImage), findsNWidgets(2));
    // Only the entry with text gets a note card below the grid.
    expect(find.text('Pastéis'), findsOneWidget);
    expect(find.byTooltip('Entry options'), findsOneWidget);
    expect(find.byTooltip('Save all photos'), findsOneWidget);
  });

  testWidgets('entries are grouped under their trip day', (tester) async {
    await _pump(tester, const [
      JournalEntry(
          id: 'a', authorUid: 'lea', day: '2025-10-30', text: 'Tram 28'),
      JournalEntry(
          id: 'b', authorUid: 'me', day: '2025-10-30', text: 'Pastéis'),
    ]);
    expect(find.text('DAY 2 · THURSDAY, OCTOBER 30'), findsOneWidget);
    expect(find.text('Tram 28'), findsOneWidget);
    expect(find.text('Lea'), findsOneWidget);
    // Only my own entry has the edit/delete menu.
    expect(find.byTooltip('Entry options'), findsOneWidget);
  });
}
