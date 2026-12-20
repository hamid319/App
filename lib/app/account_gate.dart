import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/logic/auth_controller.dart';
import '../l10n/l10n.dart';
import 'package:flutter/services.dart';
import '../core/constants/sizes.dart';
import '../common/widgets/app_icon.dart';
import '../common/widgets/duck_moment.dart';
import '../features/auth/ui/auth_screen.dart';
import '../features/auth/widgets/auth_header.dart';
import 'theme.dart';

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

    final l10n = context.l10n;
    // Same green head and sheet as login and register, so signing up from
    // here reads as one flow.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthHeader(
                title: _title(l10n),
                subtitle: l10n.gateBody,
                actions: guestActions,
                mark: const DuckMoment(
                    mood: DuckMood.idle, size: 96, onDark: true),
              ),
              AuthSheet(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Perk(
                      icon: AppIcons.heart,
                      title: l10n.gatePerkFavorites,
                      body: l10n.gatePerkFavoritesBody,
                    ),
                    Divider(height: 1, indent: 60, color: context.pageLine),
                    _Perk(
                      icon: AppIcons.groupAdd,
                      title: l10n.gatePerkGroups,
                      body: l10n.gatePerkGroupsBody,
                    ),
                    Divider(height: 1, indent: 60, color: context.pageLine),
                    _Perk(
                      icon: AppIcons.stamp,
                      title: l10n.gatePerkStamps,
                      body: l10n.gatePerkStampsBody,
                    ),
                    const SizedBox(height: AppSizes.space24),
                    ElevatedButton(
                      onPressed: () => context.push('/register'),
                      child: Text(l10n.gateCreateAccount),
                    ),
                    const SizedBox(height: AppSizes.space8),
                    TextButton(
                      onPressed: () => context.push('/login'),
                      child: Text(l10n.gateHaveAccount),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One thing an account brings: icon tile, title and a short line.
class _Perk extends StatelessWidget {
  const _Perk({required this.icon, required this.title, required this.body});

  final AppIconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.space12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.pageFill,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
            alignment: Alignment.center,
            child: AppIcon(icon, color: scheme.primary),
          ),
          const SizedBox(width: AppSizes.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleMedium),
                Text(
                  body,
                  style:
                      text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
