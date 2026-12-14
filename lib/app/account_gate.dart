import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/logic/auth_controller.dart';
import '../l10n/l10n.dart';
import '../core/constants/sizes.dart';
import '../common/widgets/empty_state.dart';

/// Why a guest is asked to create an account. Each reason has its own full
/// sentence in the translations, because word order differs per language.
enum GateReason {
  groupSwipe,
  groups,
  joinGroup,
  groupMatches,
  profile,
  favorites
}

/// Shows [child] only to users with a real account. Guests (anonymous
/// sessions) see a short explanation with buttons to sign up or log in.
class AccountGate extends ConsumerWidget {
  final GateReason reason;
  final Widget child;

  /// Extra app-bar actions shown to guests, e.g. a settings button.
  final List<Widget>? guestActions;

  const AccountGate({
    super.key,
    required this.reason,
    required this.child,
    this.guestActions,
  });

  String _title(AppLocalizations l10n) => switch (reason) {
        GateReason.groupSwipe => l10n.gateGroupSwipeTitle,
        GateReason.groups => l10n.gateGroupsTitle,
        GateReason.joinGroup => l10n.gateJoinGroupTitle,
        GateReason.groupMatches => l10n.gateGroupMatchesTitle,
        GateReason.profile => l10n.gateProfileTitle,
        GateReason.favorites => l10n.gateFavoritesTitle,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuest = ref.watch(
      authControllerProvider.select((s) => s.value?.isAnonymous ?? false),
    );
    if (!isGuest) return child;

    return Scaffold(
      appBar: AppBar(actions: guestActions),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.space32),
          // Every guest page greets with the duck, ready to go.
          child: EmptyState(
            title: _title(context.l10n),
            body: context.l10n.gateBody,
            action: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.push('/register'),
                child: Text(context.l10n.gateCreateAccount),
              ),
            ),
            secondary: TextButton(
              onPressed: () => context.push('/login'),
              child: Text(context.l10n.gateHaveAccount),
            ),
          ),
        ),
      ),
    );
  }
}
