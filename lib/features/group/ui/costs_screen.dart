import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../common/models/group_model.dart';
import '../../../common/models/trip_expense.dart';
import '../../../common/utils/expense_split.dart';
import '../../../common/utils/money.dart';
import '../../../common/widgets/error_view.dart';
import '../../../core/errors/user_message.dart';
import '../../../core/services/link_launcher.dart';
import '../../../common/widgets/duck_moment.dart';
import '../../../l10n/l10n.dart';
import '../../auth/logic/auth_controller.dart';
import '../logic/trip_controller.dart';
import '../widgets/expense_sheet.dart';
import '../widgets/receipt_scan.dart';
import '../widgets/sync_badge.dart';
import '../widgets/trip_ui.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../core/constants/sizes.dart';

/// Shared costs of a trip: what I get or owe, who pays whom, and the list
/// of expenses.
class CostsScreen extends ConsumerWidget {
  const CostsScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final trip = ref.watch(tripProvider(groupId));
    final uid = ref.watch(authControllerProvider).value?.uid ?? '';

    return Scaffold(
      body: trip.when(
        loading: () => WithBackButton(
          fallbackRoute: '/trip/$groupId',
          child: const Center(child: CircularProgressIndicator.adaptive()),
        ),
        error: (e, _) => WithBackButton(
          fallbackRoute: '/trip/$groupId',
          child: ErrorView(
            message: userMessage(e, fallback: l10n.errorGeneric, l10n: l10n),
          ),
        ),
        data: (group) {
          if (group == null) {
            return ErrorView(
              message: l10n.groupNotFound,
              onRetry: () => context.go('/trips'),
            );
          }
          final expenses = ref.watch(tripExpensesProvider(groupId));
          return Stack(
            children: [
              expenses.when(
                loading: () => WithBackButton(
                  fallbackRoute: '/trip/$groupId',
                  child:
                      const Center(child: CircularProgressIndicator.adaptive()),
                ),
                error: (e, _) => WithBackButton(
                  fallbackRoute: '/trip/$groupId',
                  child: ErrorView(
                    message:
                        userMessage(e, fallback: l10n.errorGeneric, l10n: l10n),
                    onRetry: () =>
                        ref.invalidate(tripExpensesProvider(groupId)),
                  ),
                ),
                data: (list) =>
                    _CostsBody(group: group, uid: uid, expenses: list),
              ),
              BottomFloat(
                button: FloatingPrimaryButton(
                  label: l10n.tripAddExpense,
                  icon: AppIcons.add,
                  onPressed: () => showExpenseSheet(context, group, uid),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CostsBody extends ConsumerStatefulWidget {
  const _CostsBody({
    required this.group,
    required this.uid,
    required this.expenses,
  });

  final GroupModel group;
  final String uid;
  final List<TripExpense> expenses;

  @override
  ConsumerState<_CostsBody> createState() => _CostsBodyState();
}

class _CostsBodyState extends ConsumerState<_CostsBody> {
  /// Swiped away, until the stream drops them: a dismissed row has to
  /// leave the tree in the same frame.
  final Set<String> _removed = {};

  void _delete(TripExpense expense) {
    setState(() => _removed.add(expense.id));
    final actions = ref.read(tripActionsProvider.notifier);
    runTripWrite(
      context,
      () => actions.deleteExpense(widget.group.groupId, expense),
      onError: () {
        if (mounted) setState(() => _removed.remove(expense.id));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final uid = widget.uid;
    final expenses = [
      for (final e in widget.expenses)
        if (!_removed.contains(e.id)) e,
    ];
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    String money(int cents) => formatCents(cents, locale);
    String name(String id) {
      final i = group.members.indexOf(id);
      return memberName(
          ref, id, i < 0 ? l10n.userFallbackName : l10n.memberFallback(i + 1));
    }

    final claims =
        ref.watch(tripClaimsProvider(group.groupId)).value ?? const {};
    final balances =
        computeBalances(expenses, members: group.members, claims: claims);
    final transfers = simplifyDebts(balances);
    final mine = balances[uid] ?? 0;
    final total = expenses.fold(0, (sum, e) => sum + e.amountCents);
    final myTransfers =
        transfers.where((t) => t.from == uid || t.to == uid).toList();
    final otherTransfers =
        transfers.where((t) => t.from != uid && t.to != uid).toList();
    // Alone the screen is a spending log: what you spent, no balances.
    final solo = group.isSolo;

    return ListView(
      padding: EdgeInsets.fromLTRB(
          16, MediaQuery.paddingOf(context).top + 8, 16, 120),
      children: [
        Row(
          children: [
            GlassButton(
              icon: appBackIcon,
              tooltip: l10n.back,
              opacity: 1,
              onTap: () => context.canPop()
                  ? context.pop()
                  : context.go('/trip/${group.groupId}'),
            ),
            const Spacer(),
            TripSyncBadge(groupId: group.groupId),
          ],
        ),
        const SizedBox(height: AppSizes.space16),
        // Which part of the trip this is; the trip page leads here.
        Text(
          l10n.tripTabCosts,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: text.headlineMedium,
        ),
        const SizedBox(height: AppSizes.space16),
        TripCard(
          radius: 20,
          padding: const EdgeInsets.all(AppSizes.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                solo
                    ? l10n.tripSpentSolo
                    : mine > 0
                        ? l10n.tripYouGet
                        : mine < 0
                            ? l10n.tripYouOwe
                            : l10n.tripAllSettled,
                style:
                    text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSizes.space2),
              Text(
                money(solo ? total : mine.abs()),
                style: text.displaySmall?.copyWith(
                  fontSize: 40,
                  // Money coming in reads green; the heart red of "like"
                  // says error or debt on iOS.
                  color: !solo && mine > 0 ? scheme.primary : scheme.onSurface,
                ),
              ),
              if (!solo && transfers.isNotEmpty) ...[
                const SizedBox(height: AppSizes.space16),
                for (final t in [...myTransfers, ...otherTransfers])
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.space8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            t.to == uid
                                ? l10n.tripOwesYou(name(t.from))
                                : t.from == uid
                                    ? l10n.tripYouOweTo(name(t.to))
                                    : l10n.tripOwes(name(t.from), name(t.to)),
                            style: text.bodyMedium,
                          ),
                        ),
                        Text(money(t.amountCents),
                            style: text.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
              ],
              if (!solo && myTransfers.isNotEmpty) ...[
                const SizedBox(height: AppSizes.space8),
                _PaypalButton(
                  group: group,
                  uid: uid,
                  transfers: myTransfers,
                  name: name,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSizes.space12),
        InsetGroup(
          children: [
            ListTile(
              leading: AppIcon(AppIcons.scan, color: scheme.primary),
              title: Text(l10n.receiptScan),
              subtitle: Text(solo
                  ? l10n.receiptScanSubtitleSolo
                  : l10n.receiptScanSubtitle),
              trailing: AppIcon(AppIcons.chevronRight,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
              onTap: () => startReceiptScan(context, ref, group.groupId),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.space16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.space4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(child: Text(l10n.tripExpenses, style: text.titleLarge)),
              Text(
                l10n.tripExpensesTotal(money(total)),
                style:
                    text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.space8),
        if (expenses.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSizes.space16, AppSizes.space8, AppSizes.space16, 0),
            child: Column(
              children: [
                const DuckMoment(mood: DuckMood.sleep, size: 110),
                const SizedBox(height: AppSizes.space8),
                Text(
                  solo ? l10n.tripExpensesEmptySolo : l10n.tripExpensesEmpty,
                  textAlign: TextAlign.center,
                  style:
                      text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          )
        else
          InsetGroup(
            separatorIndent: 14 + 40 + 12,
            children: [
              for (final (i, e) in expenses.indexed)
                _ExpenseRow(
                  group: group,
                  expense: e,
                  openLines: e.isReceipt ? openItems(e, claims).length : 0,
                  uid: uid,
                  tone: i % 3,
                  name: name,
                  onDelete: () => _delete(e),
                ),
            ],
          ),
      ],
    );
  }
}

/// Requests money (when I am owed) or pays via the creditor's paypal.me
/// link (when I owe). Without a PayPal name the request is copied as text.
class _PaypalButton extends ConsumerWidget {
  const _PaypalButton({
    required this.group,
    required this.uid,
    required this.transfers,
    required this.name,
  });

  final GroupModel group;
  final String uid;
  final List<DebtTransfer> transfers;
  final String Function(String uid) name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final owing = transfers.where((t) => t.from == uid).toList();
    final trip = group.groupName ?? l10n.unnamedGroup;

    if (owing.isNotEmpty) {
      // Pay the biggest creditor first.
      final t = owing.first;
      final handle = ref
          .watch(tripPaymentHandleProvider((groupId: group.groupId, uid: t.to)))
          .asData
          ?.value;
      final uri = paypalMeUri(handle, t.amountCents);
      if (uri == null) return const SizedBox.shrink();
      return OutlinedButton(
        onPressed: () async {
          try {
            await LinkLauncher.open(uri.toString());
          } catch (_) {
            if (context.mounted) showTripSnack(context, l10n.errorGeneric);
          }
        },
        child: Text(l10n.tripPayWithPaypal(name(t.to))),
      );
    }

    final handle = ref.watch(myPaypalHandleProvider).asData?.value;
    final hasPaypal = paypalMeUri(handle, 1) != null;
    return OutlinedButton(
      onPressed: () async {
        final lines = [
          for (final t in transfers)
            if (paypalMeUri(handle, t.amountCents) case final uri?)
              l10n.tripPaypalRequestLine(
                  name(t.from), formatCents(t.amountCents, locale), '$uri')
            else
              l10n.tripRequestLine(
                  name(t.from), formatCents(t.amountCents, locale)),
        ];
        await Clipboard.setData(ClipboardData(
            text: [l10n.tripRequestIntro(trip), ...lines].join('\n')));
        if (!context.mounted) return;
        showTripSnack(
          context,
          hasPaypal ? l10n.tripRequestCopied : l10n.tripRequestCopiedNoPaypal,
        );
      },
      child: Text(l10n.tripRequestPaypal),
    );
  }
}

class _ExpenseRow extends ConsumerWidget {
  const _ExpenseRow({
    required this.group,
    required this.expense,
    required this.openLines,
    required this.uid,
    required this.tone,
    required this.name,
    required this.onDelete,
  });

  final GroupModel group;
  final TripExpense expense;

  /// Receipt lines nobody has taken yet.
  final int openLines;
  final String uid;
  final int tone;
  final String Function(String uid) name;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final colors = context.swipeColors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final payer =
        expense.paidBy == uid ? l10n.tripYouPaid : name(expense.paidBy);
    final everyone = group.members.every(expense.participants.contains);
    final split = group.isSolo
        ? null
        : expense.isReceipt
            ? l10n.receiptOpenLines(openLines)
            : everyone
                ? l10n.tripSplitEqually
                : expense.participants.length == 1
                    ? l10n.tripSplitOnlyFor(expense.participants.first == uid
                        ? l10n.tripYou
                        : name(expense.participants.first))
                    : l10n.tripSplitPeople(expense.participants.length);
    final fill = [colors.sky, colors.peach, colors.mint][tone];

    final mine = expense.isEditableBy(uid);
    final ownSolo =
        group.isSolo && expense.paidBy == uid && expense.createdBy == uid;
    final addedBy = mine
        ? l10n.tripExpenseAddedByYou
        : l10n.tripExpenseAddedBy(name(expense.createdBy));

    final row = InkWell(
      // Everyone opens a receipt to take their lines; only the creator may
      // change an expense (the rules say the same).
      onTap: expense.isReceipt
          ? () =>
              context.push('/trip/${group.groupId}/costs/receipt/${expense.id}')
          : mine
              ? () => showExpenseSheet(context, group, uid, expense: expense)
              : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.space16, vertical: AppSizes.space12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: AppIcon(
                  expense.isReceipt ? AppIcons.scan : AppIcons.receipt,
                  size: 20,
                  color: scheme.onSurface),
            ),
            const SizedBox(width: AppSizes.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(expense.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(fontSize: 16)),
                  // Alone, "you paid, added by you" says nothing; older
                  // expenses from a former member still name them.
                  if (!ownSolo) ...[
                    const SizedBox(height: AppSizes.space2),
                    Text(
                      [payer, if (split != null) split].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    Text(
                      addedBy,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSizes.space8),
            Text(formatCents(expense.amountCents, locale),
                style: text.titleMedium?.copyWith(fontSize: 16)),
            if (mine || expense.isReceipt) ...[
              const SizedBox(width: AppSizes.space4),
              AppIcon(AppIcons.chevronRight,
                  size: 20, color: scheme.onSurfaceVariant),
            ],
          ],
        ),
      ),
    );
    if (!mine) return row;

    // Swipe left to delete, as in iOS lists; asks first.
    return Dismissible(
      key: ValueKey('expense-${expense.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.space16),
        child: AppIcon(AppIcons.delete, color: scheme.onError),
      ),
      confirmDismiss: (_) => confirmDeleteExpense(context, expense),
      onDismissed: (_) => onDelete(),
      child: row,
    );
  }
}
