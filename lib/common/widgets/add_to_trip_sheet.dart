import 'package:flutter/material.dart';
import 'app_toast.dart';
import '../../app/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/user_message.dart';
import '../../l10n/l10n.dart';
import '../../main_providers.dart';
import '../models/group_model.dart';
import '../models/place_model.dart';
import '../utils/trip_dates.dart';
import '../utils/trip_days.dart';
import 'app_icon.dart';
import '../../core/constants/sizes.dart';

/// "Add to trip" for a place, from the place detail and the place tiles of
/// the home feed and favorites: lists the user's trips (upcoming first) and
/// puts the place on the chosen trip's wishlist. Trips that already have it
/// show a check mark instead of adding it twice.
///
/// Lives in common/ because the places and home features use it; it talks
/// to the trip data through the global providers in main_providers.dart,
/// not through the group feature.
Future<void> showAddToTripSheet(BuildContext context, PlaceModel place) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.swipeColors.sheet,
    shape: const RoundedRectangleBorder(
      borderRadius:
          BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLg)),
    ),
    builder: (_) => AddToTripSheet(place: place),
  );
}

class AddToTripSheet extends ConsumerWidget {
  const AddToTripSheet({super.key, required this.place});

  final PlaceModel place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final account = ref.watch(currentAccountProvider);
    final trips = ref.watch(myTripsProvider);

    final Widget body;
    if (!account.hasValue && !account.hasError ||
        !trips.hasValue && !trips.hasError) {
      body = const Padding(
        padding: EdgeInsets.all(AppSizes.space32),
        child: Center(child: CircularProgressIndicator.adaptive()),
      );
    } else if (trips.hasError) {
      body = Text(
        userMessage(trips.error!, fallback: l10n.errorLoadGroups, l10n: l10n),
        style: text.bodyMedium?.copyWith(color: scheme.error),
      );
    } else {
      final me = account.value;
      final all = trips.value ?? const <GroupModel>[];
      if (me == null || me.isGuest || all.isEmpty) {
        body = _NoTrips(onCreate: () {
          final router = GoRouter.of(context);
          Navigator.pop(context);
          // Guests land on the account prompt of the trips tab.
          router.go('/trips?create=1');
        });
      } else {
        final split = splitTrips(all, DateTime.now());
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TripGroup(
              place: place,
              uid: me.uid,
              trips: split.upcoming,
            ),
            if (split.past.isNotEmpty) ...[
              const SizedBox(height: AppSizes.space16),
              Padding(
                padding: const EdgeInsets.only(
                    left: AppSizes.space4, bottom: AppSizes.space8),
                child: Text(
                  l10n.tripsPast,
                  style:
                      text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
              _TripGroup(place: place, uid: me.uid, trips: split.past),
            ],
          ],
        );
      }
    }

    return ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
            AppSizes.space16, 0, AppSizes.space16, AppSizes.space24),
        children: [
          Text(l10n.addToTrip, style: text.headlineSmall),
          const SizedBox(height: AppSizes.space2),
          Text(
            place.nameFor(lang),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSizes.space16),
          body,
        ],
      ),
    );
  }
}

/// iOS-style inset group of trip rows.
class _TripGroup extends StatelessWidget {
  const _TripGroup({
    required this.place,
    required this.uid,
    required this.trips,
  });

  final PlaceModel place;
  final String uid;
  final List<GroupModel> trips;

  @override
  Widget build(BuildContext context) {
    if (trips.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      child: Material(
        color: scheme.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, trip) in trips.indexed) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.only(
                      left: AppSizes.space16 + 40 + AppSizes.space12),
                  child: Divider(
                      height: 0.5,
                      thickness: 0.5,
                      color: scheme.outlineVariant),
                ),
              _TripRow(place: place, uid: uid, trip: trip),
            ],
          ],
        ),
      ),
    );
  }
}

class _TripRow extends ConsumerWidget {
  const _TripRow({required this.place, required this.uid, required this.trip});

  final PlaceModel place;
  final String uid;
  final GroupModel trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final added = ref
        .watch(placeInTripProvider((groupId: trip.groupId, placeId: place.id)));
    final isAdded = added.value ?? false;
    final name = trip.groupName ?? l10n.unnamedGroup;
    final subtitle = trip.tripStart != null
        ? formatTripDates(trip.tripStart!, trip.tripEnd, locale)
        : trip.location?.cityNameFor(l10n.localeName);

    void choose() {
      final messenger = ScaffoldMessenger.of(context);
      final router = GoRouter.of(context);
      final title = place.nameFor(Localizations.localeOf(context).languageCode);
      if (!isAdded) {
        // Not awaited: Firestore shows the idea at once and sends it when
        // online; the sheet does not wait for the server.
        ref
            .read(tripRepositoryProvider)
            .addPlaceIdea(trip.groupId,
                placeId: place.id, title: title, uid: uid)
            .catchError((Object e) {
          messenger.toast(
              userMessage(e, fallback: l10n.errorGeneric, l10n: l10n),
              tone: ToastTone.error);
          return (id: '', added: false);
        });
      }
      Navigator.pop(context);
      messenger.toast(
        isAdded ? l10n.addToTripAlready(name) : l10n.addToTripSaved(name),
        tone: isAdded ? ToastTone.info : ToastTone.success,
        actionLabel: l10n.addToTripOpen,
        onAction: () => router.push('/trip/${trip.groupId}'),
      );
    }

    return InkWell(
      onTap: added.hasValue ? choose : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.space16, vertical: AppSizes.space12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: AppIcon(AppIcons.trips,
                  size: 20, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(width: AppSizes.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(fontSize: 16)),
                  if (subtitle != null && subtitle.isNotEmpty)
                    Text(subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelSmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.space8),
            isAdded
                ? Semantics(
                    label: l10n.addToTripAdded,
                    child: AppIcon(AppIcons.done, color: scheme.primary),
                  )
                : AppIcon(AppIcons.addCircle, color: scheme.primary),
          ],
        ),
      ),
    );
  }
}

class _NoTrips extends StatelessWidget {
  const _NoTrips({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.addToTripNoTrips,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSizes.space16),
        ElevatedButton.icon(
          onPressed: onCreate,
          icon: const AppIcon(AppIcons.add),
          label: Text(l10n.addToTripCreate),
        ),
      ],
    );
  }
}
