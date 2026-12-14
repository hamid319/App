import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../common/models/travel_presence.dart';
import '../../../common/utils/travel_friends.dart';
import '../../../common/widgets/member_avatar.dart';
import '../../../l10n/l10n.dart';
import '../../../main_providers.dart';
import 'trip_ui.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../core/constants/sizes.dart';

/// The flag emoji of a two-letter country code ("GR" → 🇬🇷).
String countryFlag(String countryCode) {
  final code = countryCode.toUpperCase();
  if (code.length != 2) return '';
  return String.fromCharCodes(code.codeUnits.map((c) => 0x1F1E6 + c - 65));
}

/// On the trips tab: the one-time question whether travel friends may see
/// where the user travels (asked once a trip is under way), and the
/// friends who are on a trip right now.
class TravelFriendsSection extends ConsumerWidget {
  const TravelFriendsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final account = ref.watch(currentAccountProvider).value;
    if (account == null || account.isGuest) return const SizedBox.shrink();
    final trips = ref.watch(myTripsProvider).value ?? const [];
    final share = ref.watch(travelStatusProvider);
    final mine = presenceOnTrip(trips, account.uid, DateTime.now());
    final hasFriends =
        travelFriendUids(trips, account.uid, const {}).isNotEmpty;
    final ask =
        share.hasValue && share.value == null && mine != null && hasFriends;
    final friends = ref.watch(friendsTravellingProvider).value ?? const [];
    if (!ask && friends.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSizes.space24),
        if (ask) ...[
          _ShareCard(
            city: mine.location.cityNameFor(l10n.localeName),
            onAnswer: (yes) =>
                ref.read(travelStatusProvider.notifier).setSharing(yes),
          ),
          if (friends.isNotEmpty) const SizedBox(height: AppSizes.space24),
        ],
        if (friends.isNotEmpty) ...[
          TripSectionHeader(l10n.travelFriendsTitle),
          const SizedBox(height: AppSizes.space8),
          InsetGroup(
            separatorIndent: 14 + 40 + 12,
            children: [for (final f in friends) _FriendRow(presence: f)],
          ),
        ],
      ],
    );
  }
}

class _FriendRow extends ConsumerWidget {
  const _FriendRow({required this.presence});

  final TravelPresence presence;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final name = memberName(ref, presence.uid, '…');
    final city = presence.location.cityNameFor(l10n.localeName);
    final until = DateFormat.MMMd(l10n.localeName).format(presence.until);
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.space16, vertical: AppSizes.space12),
      child: Row(
        children: [
          MemberAvatar(id: presence.uid, name: name, size: 40),
          const SizedBox(width: AppSizes.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: text.titleMedium),
                Text(
                  l10n.travelFriendWhere(
                    '${countryFlag(presence.location.countryCode)} $city',
                    until,
                  ),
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

class _ShareCard extends StatelessWidget {
  const _ShareCard({required this.city, required this.onAnswer});

  final String city;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return TripCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon(AppIcons.members, color: scheme.primary),
              const SizedBox(width: AppSizes.space12),
              Expanded(
                child: Text(l10n.travelShareTitle, style: text.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.space8),
          Text(
            l10n.travelShareBody(city),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSizes.space12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onAnswer(false),
                  child: Text(l10n.travelShareNo),
                ),
              ),
              const SizedBox(width: AppSizes.space8),
              Expanded(
                child: FilledButton(
                  onPressed: () => onAnswer(true),
                  child: Text(l10n.travelShareYes),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
