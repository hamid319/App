import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/app/theme.dart';
import 'package:outwego/common/models/group_model.dart';
import 'package:outwego/common/models/trip_expense.dart';
import 'package:outwego/common/models/user_model.dart';
import 'package:outwego/features/auth/logic/auth_controller.dart';
import 'package:outwego/features/group/logic/group_controller.dart';
import 'package:outwego/features/group/logic/trip_controller.dart';
import 'package:outwego/features/group/ui/costs_screen.dart';
import 'package:outwego/l10n/app_localizations.dart';

class _StaticAuth extends AuthController {
  @override
  Future<UserModel?> build() async =>
      const UserModel(uid: 'me', email: 'me@example.com');
}

Future<void> _pump(WidgetTester tester, List<String> members) async {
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
      userGroupsProvider.overrideWith((ref) => Stream.value([group])),
      tripExpensesProvider.overrideWith((ref, id) => Stream.value([
            TripExpense(
              id: 'e1',
              title: 'Dinner',
              amountCents: 4000,
              paidBy: 'me',
              participants: members,
              createdBy: 'me',
            ),
            TripExpense(
              id: 'e2',
              title: 'Museum',
              amountCents: 2000,
              paidBy: 'me',
              participants: members,
              createdBy: 'me',
            ),
          ])),
      tripClaimsProvider.overrideWith((ref, id) => Stream.value(const {})),
      groupMemberNameProvider.overrideWith((ref, uid) async => 'Lea'),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const CostsScreen(groupId: 'g1'),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('alone the costs are a spending log', (tester) async {
    await _pump(tester, const ['me']);

    expect(find.text('You spent'), findsOneWidget);
    expect(find.textContaining('60'), findsWidgets);
    expect(find.text('You get'), findsNothing);
    expect(find.textContaining('owes you'), findsNothing);
    expect(find.textContaining('You paid'), findsNothing);
  });

  testWidgets('in a group the costs show who owes whom', (tester) async {
    await _pump(tester, const ['me', 'lea']);

    expect(find.text('You spent'), findsNothing);
    expect(find.textContaining('owes you'), findsOneWidget);
  });
}
