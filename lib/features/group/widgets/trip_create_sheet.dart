import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/models/group_model.dart';
import '../../../common/utils/passport_stamps.dart';
import '../../../common/utils/trip_dates.dart';
import '../../../common/widgets/city_picker.dart';
import '../../../core/constants/popular_cities.dart';
import '../../../core/errors/user_message.dart';
import '../../../core/services/push_service.dart';
import '../../../l10n/l10n.dart';
import '../../../main_providers.dart';
import '../logic/group_controller.dart';
import 'calendar_trip_sheet.dart';
import 'trip_created_celebration.dart';
import 'trip_ui.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../core/constants/sizes.dart';

/// Sheet to plan a new trip: name, city and optional dates (also from a
/// calendar event), optionally with [city] already picked. Returns the new
/// trip's group id and whether to start swiping, or null.
Future<({String id, bool swipe})?> showCreateTripSheet(BuildContext context,
    {PopularCity? city}) {
  return showModalBottomSheet<({String id, bool swipe})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.swipeColors.sheet,
    shape: const RoundedRectangleBorder(
      borderRadius:
          BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLg)),
    ),
    builder: (_) => _CreateTripSheet(city: city),
  );
}

class _CreateTripSheet extends ConsumerStatefulWidget {
  const _CreateTripSheet({this.city});

  final PopularCity? city;

  @override
  ConsumerState<_CreateTripSheet> createState() => _CreateTripSheetState();
}

class _CreateTripSheetState extends ConsumerState<_CreateTripSheet> {
  final _name = TextEditingController();
  late PopularCity? _city = widget.city;
  DateTimeRange? _dates;
  bool _busy = false;

  // Shown above the button: a snackbar would sit behind this sheet.
  String? _note;
  bool _noteIsError = false;

  void _show(String message, {bool error = false}) => setState(() {
        _note = message;
        _noteIsError = error;
      });

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Fills name, city and dates from an event the user picks in their
  /// calendar. Calendar access is only requested here, on the user's tap.
  Future<void> _fillFromCalendar() async {
    final calendar = ref.read(calendarServiceProvider);
    final trip = await showCalendarTripSheet(
      context,
      loadTrips: calendar.upcomingTrips,
    );
    if (trip == null || !mounted) return;
    final city = PopularCity.findIn([trip.location, trip.title]);
    setState(() {
      _name.text = trip.title;
      if (city != null) _city = city;
      _dates = DateTimeRange(start: trip.start, end: trip.end);
    });
    if (city == null) _show(context.l10n.calendarCityNotFound);
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 730)),
      initialDateRange: _dates,
      builder: withAppTheme,
    );
    if (picked != null && mounted) setState(() => _dates = picked);
  }

  Future<void> _create() async {
    final l10n = context.l10n;
    final name = _name.text.trim();
    final city = _city;
    if (name.isEmpty || city == null) {
      _show(l10n.enterNameAndLocation, error: true);
      return;
    }
    final location = GroupLocation(
      countryCode: city.countryCode,
      countryName: city.countryNameEn,
      // Stable key for the place cache, e.g. "los_angeles".
      cityId: city.id.substring(city.id.indexOf('_') + 1),
      cityName: city.nameEn,
      lat: city.lat,
      lng: city.lng,
    );
    setState(() {
      _busy = true;
      _note = null;
    });
    // The first trip triggers the push prompt; hold it until the
    // celebration is closed (set before the trip exists, to win the race).
    PushService.promptHeld.value = true;
    try {
      await ref.read(groupControllerProvider.notifier).createGroupWithSettings(
            groupName: name,
            location: location,
            tripStart: _dates?.start,
            tripEnd: _dates?.end,
          );
      if (!mounted) return;
      setState(() => _busy = false);
      final state = ref.read(groupControllerProvider);
      if (state.hasError) {
        _show(
          userMessage(state.error!,
              fallback: l10n.errorCreateGroup, l10n: l10n),
          error: true,
        );
        return;
      }
      final id = ref.read(selectedGroupIdProvider);
      final swipe = await showTripCreatedCelebration(
        context,
        cityName: city.nameFor(Localizations.localeOf(context).languageCode),
        stickerSeed: stampSeed(location.cityId),
      );
      if (!mounted) return;
      Navigator.of(context).pop(id == null ? null : (id: id, swipe: swipe));
    } finally {
      PushService.promptHeld.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final city = _city;
    final dates = _dates;
    final muted = text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            AppSizes.space16, 0, AppSizes.space16, AppSizes.space16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.tripNewTitle, style: text.headlineSmall),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: _fillFromCalendar,
                icon: const AppIcon(AppIcons.date),
                label: Text(l10n.fromCalendar),
              ),
            ),
            const SizedBox(height: AppSizes.space4),
            InsetGroup(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSizes.space16),
                  child: TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: l10n.groupNameHint,
                      labelText: l10n.groupNameLabel,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                    ),
                  ),
                ),
                ListTile(
                  leading: const AppIcon(AppIcons.place),
                  title: Text(l10n.cityLabel),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (city != null) Text(city.nameFor(lang), style: muted),
                      AppIcon(AppIcons.chevronRight,
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant),
                    ],
                  ),
                  onTap: () => showCityPicker(
                    context,
                    selectedId: city?.id,
                    offerCurrentLocation: false,
                    onSelected: (c) => setState(() => _city = c),
                  ),
                ),
                ListTile(
                  leading: const AppIcon(AppIcons.dateRange),
                  title: Text(l10n.tripDatesLabel),
                  subtitle: dates == null
                      ? null
                      : Text(
                          formatTripDates(dates.start, dates.end,
                              Localizations.localeOf(context).toLanguageTag()),
                          style: muted,
                        ),
                  trailing: dates != null
                      ? IconButton(
                          tooltip: l10n.clearTripDates,
                          icon: const AppIcon(AppIcons.close, size: 18),
                          onPressed: () => setState(() => _dates = null),
                        )
                      : AppIcon(AppIcons.chevronRight,
                          color: scheme.onSurfaceVariant),
                  onTap: _pickDates,
                ),
              ],
            ),
            const SizedBox(height: AppSizes.space16),
            if (_note case final note?) ...[
              Text(
                note,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                    color:
                        _noteIsError ? scheme.error : scheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSizes.space12),
            ],
            FloatingPrimaryButton(
              label: l10n.tripCreateButton,
              icon: AppIcons.add,
              loading: _busy,
              onPressed: _create,
            ),
          ],
        ),
      ),
    );
  }
}
