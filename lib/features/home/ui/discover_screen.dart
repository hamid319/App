import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/errors/user_message.dart';
import '../../swipe/logic/swipe_controller.dart';
import '../../../common/widgets/swipe_deck.dart';
import '../../swipe/widgets/discover_filters.dart';
import '../../swipe/logic/discover_preferences_controller.dart';
import '../../../l10n/l10n.dart';
import '../../../common/widgets/ticket.dart';
import '../widgets/location_needed.dart';
import '../../../common/widgets/app_toast.dart';
import '../../../core/constants/sizes.dart';
import '../../../common/widgets/app_icon.dart';

/// The solo swipe deck, opened full screen from the home feed's
/// "Start swiping" ticket. Place and filters sit in its app bar.
class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
        actions: const [
          DiscoverLocationChip(),
          SizedBox(width: AppSizes.space8),
          DiscoverFilterButton(),
          SizedBox(width: AppSizes.space12),
        ],
      ),
      // Outside the shell there is no nav bar, so keep the buttons clear of
      // the home indicator.
      body: const SafeArea(top: false, child: _SwipeContent()),
    );
  }
}

class _SwipeContent extends ConsumerWidget {
  const _SwipeContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(swipeControllerProvider);
    final ctrl = ref.read(swipeControllerProvider.notifier);

    return state.when(
      loading: () => const SwipeDeckSkeleton(),
      error: (e, st) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.space24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(AppIcons.error,
                  size: 64, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: AppSizes.space16),
              Text(
                context.l10n.errorLoadingPlacesTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSizes.space8),
              Text(
                userMessage(e,
                    fallback: context.l10n.errorLoadPlaces, l10n: context.l10n),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSizes.space16),
              ElevatedButton(
                onPressed: () => ref.refresh(swipeControllerProvider),
                child: Text(context.l10n.retry),
              ),
            ],
          ),
        ),
      ),
      data: (places) {
        final current = ctrl.currentPlace;
        if (current == null) {
          if (ctrl.emptyReason == DeckEmptyReason.noLocation) {
            return LocationNeeded(
              problem: ctrl.locationProblem!,
              onRetry: () => ref.invalidate(swipeControllerProvider),
            );
          }
          return _EmptyDeck(reason: ctrl.emptyReason);
        }
        return SwipeDeck(
          place: current,
          nextPlace: ctrl.nextPlaceInDeck,
          later: ctrl.placesAfterNext,
          canUndo: ctrl.canUndo,
          onUndo: ctrl.undo,
          onSkip: ctrl.skip,
          onDetail: () => context.push('/place/${current.id}', extra: current),
          onLike: () async {
            unawaited(ctrl.like());
            final messenger = ScaffoldMessenger.of(context);
            final router = GoRouter.of(context);
            final l10n = context.l10n;
            // Guests keep swiping freely; they get one gentle nudge to save
            // their likes with an account instead of a blocking prompt.
            // Everyone else sees the LIKE stamp and the favorites badge.
            if (await ctrl.takeGuestFavoriteHint()) {
              // Lifted above the swipe buttons so a tap on them never
              // hits the toast's action by mistake.
              messenger.toast(
                l10n.guestLikeHint,
                tone: ToastTone.success,
                duration: const Duration(seconds: 6),
                actionLabel: l10n.signUp,
                onAction: () => router.push('/register'),
                bottomGap: AppSizes.swipeButtonsHeight,
              );
            }
          },
        );
      },
    );
  }
}

/// What to show when the deck is empty, with the matching way out.
class _EmptyDeck extends ConsumerWidget {
  const _EmptyDeck({required this.reason});

  final DeckEmptyReason reason;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final prefs = ref.watch(discoverPreferencesProvider).value ??
        const DiscoverPreferences();

    final (
      AppIconData icon,
      ChipTone tone,
      String title,
      String body,
      Widget action
    ) = switch (reason) {
      DeckEmptyReason.noPlacesInArea => (
          AppIcons.travelExplore,
          ChipTone.sky,
          l10n.emptyNoPlacesTitle,
          l10n.emptyNoPlacesBody(placeLabel(context, prefs)),
          FilledButton.icon(
            onPressed: () => showLocationPicker(context, ref),
            icon: const AppIcon(AppIcons.place),
            label: Text(l10n.changePlace),
          ),
        ),
      DeckEmptyReason.filteredOut => (
          AppIcons.filtersOff,
          ChipTone.peach,
          l10n.emptyFilteredTitle,
          l10n.emptyFilteredBody,
          FilledButton.icon(
            onPressed: () =>
                ref.read(discoverPreferencesProvider.notifier).resetFilters(),
            icon: const AppIcon(AppIcons.restart),
            label: Text(l10n.resetFilters),
          ),
        ),
      _ => (
          AppIcons.done,
          ChipTone.mint,
          l10n.noMorePlacesTitle,
          l10n.seenAllPlaces,
          OutlinedButton.icon(
            onPressed: () => ref.invalidate(swipeControllerProvider),
            icon: const AppIcon(AppIcons.refresh),
            label: Text(l10n.reload),
          ),
        ),
    };

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.space32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconBadge(icon: icon, tone: tone),
            const SizedBox(height: AppSizes.space24),
            Text(title, style: text.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: AppSizes.space8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSizes.space24),
            SizedBox(height: 48, child: action),
          ],
        ),
      ),
    );
  }
}
