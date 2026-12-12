import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../common/models/place_model.dart';
import '../common/utils/passport_stamps.dart';
import '../common/widgets/city_scene.dart';
import '../common/widgets/confirm_dialog.dart';
import '../common/widgets/duck_moment.dart';
import '../common/widgets/ticket.dart';
import '../core/constants/popular_cities.dart';
import '../core/constants/sizes.dart';
import '../core/services/preferences_service.dart';
import '../features/group/widgets/match_celebration.dart';
import '../features/group/widgets/packing_done_celebration.dart';
import '../features/group/widgets/trip_created_celebration.dart';
import '../features/group/widgets/trip_joined_celebration.dart';
import '../features/profile/widgets/passport_stamp_view.dart';
import '../l10n/l10n.dart';
import '../main_providers.dart';
import 'app_version.dart';
import 'theme.dart';

/// Hidden developer page (long press on the version in settings): replays
/// the onboarding and the app's celebrations, shows messages and haptics,
/// and resets one-time tips. Everything here is a preview; nothing is
/// written to the trips or the account.
class DevScreen extends ConsumerWidget {
  const DevScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final version = ref.watch(appVersionProvider).value ?? '…';
    final uid = ref.watch(currentAccountProvider).value?.uid;
    final mode = kReleaseMode
        ? 'release'
        : kProfileMode
            ? 'profile'
            : 'debug';

    void snack(String text) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(appBackIcon),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => context.pop(),
        ),
        title: Text(l10n.devTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSizes.screenEdge, 0, AppSizes.screenEdge, AppSizes.space32),
        children: [
          _Group(label: l10n.devInfoSection, tiles: [
            _InfoTile(label: l10n.devVersion, value: version),
            _InfoTile(label: l10n.devBuildMode, value: mode),
            _InfoTile(
                label: l10n.devPlatform, value: defaultTargetPlatform.name),
            _InfoTile(
                label: l10n.devLanguage,
                value: Localizations.localeOf(context).toLanguageTag()),
            _InfoTile(
              label: l10n.devUserId,
              value: uid ?? l10n.devSignedOut,
              onTap: uid == null
                  ? null
                  : () {
                      Clipboard.setData(ClipboardData(text: uid));
                      snack(l10n.devCopied);
                    },
            ),
          ]),
          _Group(label: l10n.devOnboardingSection, tiles: [
            _ActionTile(
              icon: Icons.play_circle_outline_rounded,
              title: l10n.devOnboardingPreview,
              subtitle: l10n.devOnboardingPreviewSubtitle,
              onTap: () => context.push('/onboarding?preview=1'),
            ),
            _ActionTile(
              icon: Icons.restart_alt_rounded,
              title: l10n.devOnboardingReset,
              onTap: () async {
                await PreferencesService.resetOnboarding();
                snack(l10n.devDone);
              },
            ),
            _ActionTile(
              icon: Icons.lightbulb_outline_rounded,
              title: l10n.devHintsReset,
              subtitle: l10n.devHintsResetSubtitle,
              onTap: () async {
                await PreferencesService.resetHints();
                snack(l10n.devDone);
              },
            ),
          ]),
          _Group(label: l10n.devCelebrationsSection, tiles: [
            _ActionTile(
              icon: Icons.luggage_rounded,
              title: l10n.devTripCreated,
              onTap: () => showTripCreatedCelebration(context,
                  cityName: l10n.devSampleCity,
                  stickerSeed: math.Random().nextInt(1 << 16)),
            ),
            _ActionTile(
              icon: Icons.group_add_rounded,
              title: l10n.devTripJoined,
              onTap: () => showTripJoinedCelebration(context),
            ),
            _ActionTile(
              icon: Icons.checklist_rounded,
              title: l10n.devPackingDone,
              onTap: () => showPackingDoneCelebration(context,
                  cityName: l10n.devSampleCity),
            ),
            _ActionTile(
              icon: Icons.favorite_rounded,
              title: l10n.devMatch,
              onTap: () => showMatchCelebration(
                context,
                place: PlaceModel(
                  id: 'dev_place',
                  name: l10n.devSamplePlace,
                  lat: 38.6916,
                  lng: -9.2160,
                ),
                likes: 3,
                participants: [if (uid != null) uid],
                onOpenPlace: () {},
              ),
            ),
          ]),
          _Group(
              label: l10n.devCitySceneSection,
              tiles: const [_CityScenePreview()]),
          _Group(label: l10n.devStamp, tiles: [
            _StampPreview(city: l10n.devSampleCity),
          ]),
          _Group(label: l10n.devDuckSection, tiles: [
            Padding(
              padding: const EdgeInsets.all(AppSizes.space12),
              child: Wrap(
                alignment: WrapAlignment.spaceAround,
                runSpacing: AppSizes.space12,
                children: [
                  for (final (mood, label) in [
                    (DuckMood.idle, l10n.devDuckIdle),
                    (DuckMood.wave, l10n.devDuckWave),
                    (DuckMood.hop, l10n.devDuckHop),
                    (DuckMood.sleep, l10n.devDuckSleep),
                  ])
                    SizedBox(
                      width: 140,
                      child: Column(
                        children: [
                          DuckMoment(mood: mood, size: 96),
                          const SizedBox(height: AppSizes.space4),
                          Text(label,
                              style: Theme.of(context).textTheme.labelLarge),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ]),
          _Group(label: l10n.devMessagesSection, tiles: [
            _ActionTile(
              icon: Icons.chat_bubble_outline_rounded,
              title: l10n.devSnackbar,
              onTap: () => snack(l10n.devSnackbarText),
            ),
            _ActionTile(
              icon: Icons.error_outline_rounded,
              title: l10n.devErrorMessage,
              onTap: () => snack(l10n.errorGeneric),
            ),
            _ActionTile(
              icon: Icons.help_outline_rounded,
              title: l10n.devDialog,
              onTap: () => confirmDialog(context,
                  title: l10n.devDialogTitle,
                  body: l10n.devDialogBody,
                  confirm: l10n.devConfirm),
            ),
            _ActionTile(
              icon: Icons.delete_outline_rounded,
              title: l10n.devDialogDestructive,
              onTap: () => confirmDialog(context,
                  title: l10n.devDialogTitle,
                  body: l10n.devDialogBody,
                  confirm: l10n.delete,
                  destructive: true),
            ),
          ]),
          _Group(label: l10n.devHapticsSection, tiles: [
            Padding(
              padding: const EdgeInsets.all(AppSizes.space12),
              child: Wrap(
                spacing: AppSizes.space8,
                runSpacing: AppSizes.space8,
                children: [
                  for (final (label, fire) in [
                    (l10n.devHapticLight, HapticFeedback.lightImpact),
                    (l10n.devHapticMedium, HapticFeedback.mediumImpact),
                    (l10n.devHapticHeavy, HapticFeedback.heavyImpact),
                    (l10n.devHapticSelection, HapticFeedback.selectionClick),
                  ])
                    OutlinedButton(onPressed: fire, child: Text(label)),
                ],
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.label, required this.tiles});

  final String label;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.groupGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: AppSizes.space16),
            child: SectionLabel(label, onPage: true),
          ),
          Ticket(
            child: Column(
              children: [
                for (final (i, tile) in tiles.indexed) ...[
                  if (i > 0) const Divider(height: 1, indent: 56),
                  tile,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      title: Text(label),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 200),
        child: Text(
          value,
          textAlign: TextAlign.end,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      ),
      onTap: onTap,
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Icon(Icons.chevron_right_rounded,
          color: Theme.of(context).colorScheme.onSurfaceVariant),
      onTap: onTap,
    );
  }
}

/// The animated Paris cover as a trip card and as the small list picture,
/// with day, sunset and night to switch.
class _CityScenePreview extends StatefulWidget {
  const _CityScenePreview();

  @override
  State<_CityScenePreview> createState() => _CityScenePreviewState();
}

class _CityScenePreviewState extends State<_CityScenePreview> {
  SceneTime? _time;
  String _city = CityScene.cityIds.first;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final name = PopularCity.byId(_city)?.nameFor(lang) ?? _city;
    return Padding(
      padding: const EdgeInsets.all(AppSizes.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSizes.space8,
            runSpacing: AppSizes.space8,
            children: [
              for (final id in CityScene.cityIds)
                ChoiceChip(
                  label: Text(PopularCity.byId(id)?.nameFor(lang) ?? id),
                  selected: id == _city,
                  onSelected: (_) => setState(() => _city = id),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.space12),
          SegmentedButton<SceneTime?>(
            segments: [
              ButtonSegment(value: null, label: Text(l10n.devCitySceneNow)),
              ButtonSegment(
                  value: SceneTime.day, label: Text(l10n.devCitySceneDay)),
              ButtonSegment(
                  value: SceneTime.sunset,
                  label: Text(l10n.devCitySceneSunset)),
              ButtonSegment(
                  value: SceneTime.night, label: Text(l10n.devCitySceneNight)),
            ],
            selected: {_time},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _time = s.first),
          ),
          const SizedBox(height: AppSizes.space16),
          // As on the trips tab: the big next-trip card, animated.
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 232,
              child:
                  CityScene(key: ValueKey(_city), cityId: _city, time: _time),
            ),
          ),
          const SizedBox(height: AppSizes.space8),
          Text(name, style: text.titleMedium),
          const SizedBox(height: AppSizes.space16),
          // As in the trip list: the small square picture, still.
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox.square(
                  dimension: 56,
                  child: CityScene(cityId: _city, time: _time, animate: false),
                ),
              ),
              const SizedBox(width: AppSizes.space12),
              Expanded(
                child: Text(l10n.devCitySceneHint,
                    style: text.bodySmall?.copyWith(color: muted)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A sample stamp that presses itself again on every tap.
class _StampPreview extends StatefulWidget {
  const _StampPreview({required this.city});

  final String city;

  @override
  State<_StampPreview> createState() => _StampPreviewState();
}

class _StampPreviewState extends State<_StampPreview> {
  int _round = 0;

  @override
  Widget build(BuildContext context) {
    final stamp = PassportStamp(
      cityId: 'dev_${_round % 7}',
      cityName: widget.city,
      countryCode: 'PT',
      date: DateTime.now(),
      checkedIn: true,
    );
    return InkWell(
      onTap: () => setState(() => _round++),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.space16),
        child: Column(
          children: [
            StampPress(
              key: ValueKey(_round),
              play: true,
              delay: const Duration(milliseconds: 150),
              child: PassportStampView(stamp: stamp),
            ),
            const SizedBox(height: AppSizes.space8),
            Text(context.l10n.devStampSubtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
