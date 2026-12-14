import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/models/travel_presence.dart';
import '../../../common/utils/passport_stamps.dart';
import '../../../common/widgets/member_avatar.dart';
import '../../../common/widgets/ticket.dart';
import '../../../common/widgets/visited_map.dart';
import '../../../common/widgets/wallet_app_bar.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/sizes.dart';
import '../../../core/services/maps_availability.dart';
import '../../../l10n/l10n.dart';
import '../../../main_providers.dart';
import '../logic/passport_controller.dart';
import '../../../common/widgets/app_icon.dart';

final _mapsConfiguredProvider =
    FutureProvider<bool>((ref) => MapsAvailability().isConfigured());

/// A travel friend's public name, never an email.
final _friendNameProvider =
    FutureProvider.family<String?, String>((ref, uid) async {
  final profile =
      await ref.watch(profileRepositoryProvider).getPublicProfile(uid);
  return friendlyMemberName(profile.displayName);
});

/// The world with every city the user has travelled to lit up in orange
/// (the same cities as the stamp book). Only map tiles come from Mapbox.
class TravelMapScreen extends ConsumerWidget {
  const TravelMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final configured = ref.watch(_mapsConfiguredProvider);
    final stamps = ref.watch(passportStampsProvider);
    final cities = [
      for (final s in stamps.value ?? const <PassportStamp>[])
        if (s.lat != 0 || s.lng != 0) (s.lat, s.lng),
    ];
    final friends = ref.watch(friendsTravellingProvider).value ?? const [];

    return Scaffold(
      appBar: WalletAppBar(
        color: BrandColors.orange,
        onColor: BrandColors.forest,
        icon: AppIcons.map,
        title: l10n.profileMapTab,
      ),
      body: switch (configured) {
        AsyncData(value: false) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.space24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const IconBadge(icon: AppIcons.map, tone: ChipTone.sky),
                  const SizedBox(height: AppSizes.space24),
                  Text(l10n.mapsNotConfigured, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        // The world shows right away; the cities light up once known.
        AsyncData() => Stack(fit: StackFit.expand, children: [
            VisitedMap(cities: cities, friends: [
              for (final f in friends) (f.location.lat, f.location.lng),
            ]),
            if (friends.isNotEmpty)
              Positioned(
                left: 16,
                right: 16,
                bottom: 32,
                child: _FriendsLegend(friends: friends),
              ),
            if (stamps.hasValue && cities.isEmpty && friends.isEmpty)
              Positioned(
                left: 24,
                right: 24,
                bottom: 72,
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.space16,
                          vertical: AppSizes.space12),
                      child: Text(
                        l10n.travelMapEmpty,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        _ => const Center(child: CircularProgressIndicator.adaptive()),
      },
    );
  }
}

/// Who the green dots are: travel friends on a trip right now.
class _FriendsLegend extends ConsumerWidget {
  const _FriendsLegend({required this.friends});

  final List<TravelPresence> friends;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSizes.space16, AppSizes.space12,
            AppSizes.space16, AppSizes.space12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.travelMapFriends, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSizes.space8),
            for (final f in friends.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.space8),
                child: Row(
                  children: [
                    MemberAvatar(
                      id: f.uid,
                      name: ref.watch(_friendNameProvider(f.uid)).value ?? '?',
                      size: 26,
                    ),
                    const SizedBox(width: AppSizes.space12),
                    Expanded(
                      child: Text(
                        '${ref.watch(_friendNameProvider(f.uid)).value ?? '…'}'
                        ' · ${f.location.cityNameFor(l10n.localeName)}',
                        style: theme.textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
