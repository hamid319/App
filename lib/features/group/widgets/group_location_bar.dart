import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../common/models/group_model.dart';
import '../../../common/models/member_location.dart';
import '../../../common/widgets/member_avatar.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/maps_launcher.dart';
import '../../../l10n/l10n.dart';
import '../../../main_providers.dart';
import '../logic/group_location_controller.dart';
import 'trip_ui.dart';
import '../../../common/widgets/app_toast.dart';
import '../../../common/widgets/app_icon.dart';

/// Over the trip map while the trip is under way: the switch to share the
/// user's position with the group, then everyone else who shares theirs
/// (tap for directions).
class GroupLocationBar extends ConsumerWidget {
  const GroupLocationBar({
    super.key,
    required this.group,
    required this.locations,
  });

  final GroupModel group;

  /// The other members' points, already filtered ([visibleMemberLocations]).
  final List<MemberLocation> locations;

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool on) async {
    final l10n = context.l10n;
    final controller = ref.read(groupLocationProvider.notifier);
    if (!on) {
      await controller.setSharing(group.groupId, false);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.groupLocationTitle),
        content: Text(l10n.groupLocationBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.groupLocationYes),
          ),
        ],
      ),
    );
    if (ok != true) return;
    if (await controller.setSharing(group.groupId, true) || !context.mounted) {
      return;
    }
    context.toast(l10n.groupLocationDenied,
        actionLabel: l10n.locationAllow,
        onAction: () => ref
            .read(locationServiceProvider)
            .openSettingsFor(LocationProblem.deniedForever));
  }

  Future<void> _directions(
      BuildContext context, MemberLocation l, String name) async {
    final app = Theme.of(context).platform == TargetPlatform.iOS
        ? MapsApp.apple
        : MapsApp.google;
    try {
      await MapsLauncher.open(app, l.lat, l.lng, name);
    } catch (_) {
      if (context.mounted) {
        showTripSnack(context, context.l10n.errorGeneric, error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sharing =
        ref.watch(groupLocationProvider).value?.contains(group.groupId) ??
            false;
    final colors = context.swipeColors;
    // shortcut: "x min ago" is as of the last rebuild (a new point or
    // screen change); add a ticker if people find it stale.
    final now = DateTime.now();
    final chipShape = StadiumBorder(
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    );
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        children: [
          FilterChip(
            avatar:
                sharing ? null : const AppIcon(AppIcons.myLocation, size: 18),
            label: Text(
                sharing ? l10n.groupLocationSharing : l10n.groupLocationShare),
            selected: sharing,
            onSelected: (on) => _toggle(context, ref, on),
            backgroundColor: colors.sheet,
            shape: chipShape,
            elevation: 2,
          ),
          for (final l in locations) ...[
            const SizedBox(width: 8),
            Builder(builder: (context) {
              final name = memberName(ref, l.uid, '…');
              return ActionChip(
                avatar: MemberAvatar(id: l.uid, name: name, size: 24),
                label: Text('$name · ${_ago(l10n, l.updatedAt, now)}'),
                tooltip: l10n.groupLocationOpen(name),
                onPressed: () => _directions(context, l, name),
                backgroundColor: colors.sheet,
                shape: chipShape,
                elevation: 2,
              );
            }),
          ],
        ],
      ),
    );
  }
}

String _ago(AppLocalizations l10n, DateTime at, DateTime now) {
  final minutes = now.difference(at).inMinutes;
  if (minutes < 1) return l10n.groupLocationNow;
  if (minutes < 60) return l10n.groupLocationMinutes(minutes);
  return l10n.groupLocationHours(minutes ~/ 60);
}
