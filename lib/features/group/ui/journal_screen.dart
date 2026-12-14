import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../common/models/group_model.dart';
import '../../../common/models/journal_entry.dart';
import '../../../common/utils/trip_days.dart';
import '../../../common/utils/trip_journal.dart';
import '../../../common/widgets/confirm_dialog.dart';
import '../../../common/widgets/error_view.dart';
import '../../../common/widgets/member_avatar.dart';
import '../../../core/errors/user_message.dart';
import '../../../common/widgets/duck_moment.dart';
import '../../../l10n/l10n.dart';
import '../../auth/logic/auth_controller.dart';
import '../logic/trip_controller.dart';
import '../widgets/journal_entry_sheet.dart';
import '../widgets/journal_photos.dart';
import '../widgets/sync_badge.dart';
import '../widgets/trip_ui.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../core/constants/sizes.dart';

/// The trip album: everyone's photos as one grid per trip day, notes
/// below them. Anyone on the trip can save any photo to their phone.
class JournalScreen extends ConsumerWidget {
  const JournalScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final trip = ref.watch(tripProvider(groupId));
    final uid = ref.watch(authControllerProvider).value?.uid ?? '';

    Widget withBack(Widget child) =>
        WithBackButton(fallbackRoute: '/trip/$groupId', child: child);

    return Scaffold(
      body: trip.when(
        loading: () =>
            withBack(const Center(child: CircularProgressIndicator.adaptive())),
        error: (e, _) => withBack(ErrorView(
          message: userMessage(e, fallback: l10n.errorGeneric, l10n: l10n),
        )),
        data: (group) {
          if (group == null) {
            return ErrorView(
              message: l10n.groupNotFound,
              onRetry: () => context.go('/trips'),
            );
          }
          final journal = ref.watch(tripJournalProvider(groupId));
          final entries = journal.value ?? const <JournalEntry>[];
          final canRecap = entries.isNotEmpty ||
              isTripOver(group.tripStart, group.tripEnd, DateTime.now());
          return Stack(
            children: [
              journal.when(
                loading: () => withBack(
                    const Center(child: CircularProgressIndicator.adaptive())),
                error: (e, _) => withBack(ErrorView(
                  message:
                      userMessage(e, fallback: l10n.errorGeneric, l10n: l10n),
                  onRetry: () => ref.invalidate(tripJournalProvider(groupId)),
                )),
                data: (list) => _JournalBody(
                    group: group, uid: uid, entries: list, canRecap: canRecap),
              ),
              BottomFloat(
                button: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 54,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.surface,
                            shape: const StadiumBorder(),
                          ),
                          icon: const AppIcon(AppIcons.editNote),
                          onPressed: () =>
                              showJournalEntrySheet(context, group),
                          label: Text(l10n.albumAddNote,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.space12),
                    Expanded(
                      child: FloatingPrimaryButton(
                        label: l10n.journalAddShort,
                        icon: AppIcons.addPhoto,
                        onPressed: () => _addPhotos(context, ref, group),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Picks any number of photos and uploads them for a trip day: today
/// during the trip (or without dates), else the day the user chooses.
Future<void> _addPhotos(
    BuildContext context, WidgetRef ref, GroupModel group) async {
  final l10n = context.l10n;
  final days = tripDays(group.tripStart, group.tripEnd);
  final now = DateTime.now();
  var day = defaultJournalDay(days, now);
  final List<XFile> files;
  try {
    // Downscaled by the picker: about 0.5-1 MB per photo.
    files = await ImagePicker()
        .pickMultiImage(maxWidth: 2048, maxHeight: 2048, imageQuality: 80);
  } catch (e) {
    if (context.mounted) {
      showTripSnack(
          context, userMessage(e, fallback: l10n.journalPickError, l10n: l10n),
          error: true);
    }
    return;
  }
  if (files.isEmpty || !context.mounted) return;
  if (days.length > 1 && !days.any((d) => daysUntil(d, now) == 0)) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      useSafeArea: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.space16,
                AppSizes.space16, AppSizes.space16, AppSizes.space8),
            child: Text(l10n.albumWhichDay,
                style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final (i, d) in days.indexed)
            ListTile(
              title: Text(l10n.journalDayHeader(
                  i + 1, DateFormat.MMMMEEEEd(locale).format(d))),
              onTap: () => Navigator.pop(context, d),
            ),
          const SizedBox(height: AppSizes.space12),
        ],
      ),
    );
    if (picked == null) return;
    day = picked;
  }
  final failed = await ref
      .read(albumUploadProvider.notifier)
      .add(group.groupId, day, files);
  if (failed > 0 && context.mounted) {
    showTripSnack(context, l10n.albumUploadFailed(failed), error: true);
  }
}

class _JournalBody extends ConsumerWidget {
  const _JournalBody({
    required this.group,
    required this.uid,
    required this.entries,
    required this.canRecap,
  });

  final GroupModel group;
  final String uid;
  final List<JournalEntry> entries;
  final bool canRecap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final days =
        groupJournalByDay(entries, tripDays(group.tripStart, group.tripEnd));
    final photos = entries.fold(0, (sum, e) => sum + e.photos.length);
    final authors = {for (final e in entries) e.authorUid}.length;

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
            if (canRecap)
              IconButton(
                tooltip: l10n.journalOpenRecap,
                icon: const AppIcon(AppIcons.sparkle),
                onPressed: () => context.push('/trip/${group.groupId}/recap'),
              ),
            if (photos > 0)
              Builder(
                builder: (context) => IconButton(
                  tooltip: l10n.albumSaveAll,
                  icon: AppIcon(AppIcons.share),
                  onPressed: () => shareJournalPhotos(
                      context, [for (final e in entries) ...e.photos]),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSizes.space16),
        // Which part of the trip this is; the trip page leads here.
        Text(
          l10n.tripTabJournal,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: text.headlineMedium,
        ),
        if (ref.watch(albumUploadProvider)[group.groupId] case final up?) ...[
          const SizedBox(height: AppSizes.space12),
          Text(l10n.journalUploading(up.done + 1, up.total),
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: AppSizes.space8),
          LinearProgressIndicator(value: up.done / up.total),
        ],
        const SizedBox(height: AppSizes.space16),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSizes.space16, AppSizes.space32, AppSizes.space16, 0),
            child: Column(
              children: [
                const DuckMoment(mood: DuckMood.idle, size: 130),
                const SizedBox(height: AppSizes.space12),
                Text(l10n.journalEmptyTitle,
                    textAlign: TextAlign.center, style: text.titleLarge),
                const SizedBox(height: AppSizes.space8),
                Text(
                  group.isSolo
                      ? l10n.journalEmptyBodySolo
                      : l10n.journalEmptyBody,
                  textAlign: TextAlign.center,
                  style:
                      text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          )
        else ...[
          TripCard(
            radius: 18,
            child: Row(
              children: [
                _Stat(days.length, l10n.recapStatDays(days.length)),
                _Stat(photos, l10n.recapStatPhotos(photos)),
                _Stat(authors, l10n.recapStatMembers(authors)),
              ],
            ),
          ),
          for (final day in days) ...[
            const SizedBox(height: AppSizes.space24),
            Padding(
              padding: const EdgeInsets.only(
                  left: AppSizes.space4, bottom: AppSizes.space8),
              child: Text(
                _dayLabel(l10n, day, locale).toUpperCase(),
                style: text.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            _DayPhotos(group: group, uid: uid, entries: day.entries),
            for (final entry in day.entries)
              if (entry.text.isNotEmpty) ...[
                const SizedBox(height: AppSizes.space12),
                _EntryCard(group: group, uid: uid, entry: entry),
              ],
          ],
        ],
      ],
    );
  }

  String _dayLabel(AppLocalizations l10n, JournalDay day, String locale) {
    final date = DateFormat.MMMMEEEEd(locale).format(day.date);
    return day.tripDay == null
        ? date
        : l10n.journalDayHeader(day.tripDay!, date);
  }
}

/// A day's photos from everyone, three in a row; a tap opens them full
/// screen with who took each, its note, save and (own photos) delete.
class _DayPhotos extends ConsumerWidget {
  const _DayPhotos({
    required this.group,
    required this.uid,
    required this.entries,
  });

  final GroupModel group;
  final String uid;
  final List<JournalEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final items = [
      for (final e in entries)
        for (final p in e.photos) (entry: e, photo: p),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    final photos = [for (final i in items) i.photo];

    String author(JournalEntry e) {
      if (e.authorUid == uid) return l10n.tripYou;
      final i = group.members.indexOf(e.authorUid);
      return memberName(ref, e.authorUid,
          i < 0 ? l10n.userFallbackName : l10n.memberFallback(i + 1));
    }

    Future<void> delete(BuildContext viewer, JournalEntry entry) async {
      final ok = await confirmDialog(viewer,
          title: l10n.albumDeletePhoto,
          body: entry.photos.length > 1 || entry.text.isNotEmpty
              ? l10n.journalDeleteBody
              : l10n.albumDeletePhotoBody,
          confirm: l10n.delete,
          destructive: true);
      if (!ok || !viewer.mounted) return;
      Navigator.pop(viewer);
      if (!context.mounted) return;
      final actions = ref.read(tripActionsProvider.notifier);
      runTripWrite(
          context, () => actions.deleteJournalEntry(group.groupId, entry));
    }

    void open(int index) => showJournalPhotoViewer(
          context,
          photos,
          initial: index,
          caption: (i) => [
            author(items[i].entry),
            if (items[i].entry.text.isNotEmpty) items[i].entry.text,
          ].join(' · '),
          actions: (viewer, i) => [
            Builder(
              builder: (button) => IconButton(
                tooltip: l10n.albumSave,
                color: Colors.white,
                icon: AppIcon(AppIcons.share),
                onPressed: () => shareJournalPhotos(button, [photos[i]]),
              ),
            ),
            if (items[i].entry.authorUid == uid)
              IconButton(
                tooltip: l10n.delete,
                color: Colors.white,
                icon: const AppIcon(AppIcons.delete),
                onPressed: () => delete(viewer, items[i].entry),
              ),
          ],
        );

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: AppSizes.space2,
            crossAxisSpacing: AppSizes.space2),
        itemCount: items.length,
        itemBuilder: (context, i) => Semantics(
          button: true,
          label: l10n.journalPhotoOf(i + 1, items.length),
          child: GestureDetector(
            onTap: () => open(i),
            child: JournalImage(photo: items[i].photo),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value', style: text.headlineSmall),
          Text(label,
              style: text.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

enum _EntryAction { edit, delete }

class _EntryCard extends ConsumerWidget {
  const _EntryCard({
    required this.group,
    required this.uid,
    required this.entry,
  });

  final GroupModel group;
  final String uid;
  final JournalEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final mine = entry.authorUid == uid;
    final i = group.members.indexOf(entry.authorUid);
    final name = mine
        ? l10n.tripYou
        : memberName(ref, entry.authorUid,
            i < 0 ? l10n.userFallbackName : l10n.memberFallback(i + 1));
    final meta = [
      name,
      if (entry.createdAt != null)
        DateFormat.Hm(locale).format(entry.createdAt!),
    ].join(' · ');

    Future<void> onAction(_EntryAction action) async {
      switch (action) {
        case _EntryAction.edit:
          await showJournalEntrySheet(context, group, entry: entry);
        case _EntryAction.delete:
          if (!await confirmDeleteJournalEntry(context) || !context.mounted) {
            return;
          }
          final actions = ref.read(tripActionsProvider.notifier);
          runTripWrite(
              context, () => actions.deleteJournalEntry(group.groupId, entry));
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      child: ColoredBox(
        color: scheme.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(AppSizes.space16, AppSizes.space12,
                  mine ? AppSizes.space4 : AppSizes.space16, AppSizes.space12),
              child: Row(
                children: [
                  MemberAvatar(
                    id: entry.authorUid,
                    name: memberName(ref, entry.authorUid, name),
                    size: 36,
                  ),
                  const SizedBox(width: AppSizes.space12),
                  Expanded(
                    child: Text(meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ),
                  if (mine)
                    PopupMenuButton<_EntryAction>(
                      tooltip: l10n.journalEntryOptions,
                      icon: const AppIcon(AppIcons.more),
                      onSelected: onAction,
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: _EntryAction.edit,
                          child: Text(l10n.journalEditText),
                        ),
                        PopupMenuItem(
                          value: _EntryAction.delete,
                          child: Text(l10n.delete,
                              style: TextStyle(color: scheme.error)),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            if (entry.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.space16,
                    AppSizes.space12, AppSizes.space16, AppSizes.space16),
                child: Text(entry.text, style: text.bodyLarge),
              )
            else
              const SizedBox(height: AppSizes.space4),
          ],
        ),
      ),
    );
  }
}
