import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/sizes.dart';
import '../../../core/errors/user_message.dart';
import '../../../l10n/l10n.dart';
import '../../../main_providers.dart';
import '../../../common/widgets/app_toast.dart';
import '../../../common/widgets/app_icon.dart';

/// Settings → Blocked people: everyone whose reviews the user hid, each
/// with a button to show their reviews again.
Future<void> showBlockedPeopleSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _BlockedPeopleSheet(),
  );
}

class _BlockedPeopleSheet extends ConsumerWidget {
  const _BlockedPeopleSheet();

  Future<void> _unblock(
      BuildContext context, WidgetRef ref, String blockedUid) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final uid = ref.read(currentAccountProvider).value?.uid;
    if (uid == null) return;
    try {
      await ref.read(blockedUsersRepositoryProvider).unblock(uid, blockedUid);
    } catch (e) {
      messenger.toast(userMessage(e, fallback: l10n.errorGeneric, l10n: l10n),
          tone: ToastTone.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final blocked = ref.watch(blockedUsersProvider).value ?? const {};
    final entries = blocked.entries.toList()
      ..sort((a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase()));
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSizes.screenEdge, 0, AppSizes.screenEdge, AppSizes.space16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.blockedPeopleTitle, style: text.titleLarge),
            const SizedBox(height: AppSizes.space8),
            Text(l10n.blockedPeopleBody,
                style:
                    text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: AppSizes.space12),
            if (entries.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.space16),
                child: Text(l10n.blockedPeopleEmpty,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant)),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final e in entries)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const AppIcon(AppIcons.personOff),
                        title: Text(e.value.isEmpty
                            ? l10n.reviewAnonymousAuthor
                            : e.value),
                        trailing: TextButton(
                          onPressed: () => _unblock(context, ref, e.key),
                          child: Text(l10n.blockedPeopleUnblock),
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
