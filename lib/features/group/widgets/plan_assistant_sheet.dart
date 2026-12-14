import 'package:flutter/material.dart';

import '../../../common/models/trip_plan_prefs.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';

/// Asks the group's planning questions one by one (pace, start of the day,
/// arrival and departure, lunch), each answered with a tap and with a
/// sensible answer already chosen. Returns the answers, or null when the
/// sheet is closed. The arrival question is skipped for one-day trips.
Future<TripPlanPrefs?> showPlanAssistant(
  BuildContext context, {
  required TripPlanPrefs initial,
  required int dayCount,
}) {
  return showModalBottomSheet<TripPlanPrefs>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (_) => _PlanAssistant(initial: initial, dayCount: dayCount),
  );
}

enum _Question { pace, start, edgeDays, lunch }

class _PlanAssistant extends StatefulWidget {
  const _PlanAssistant({required this.initial, required this.dayCount});

  final TripPlanPrefs initial;
  final int dayCount;

  @override
  State<_PlanAssistant> createState() => _PlanAssistantState();
}

class _PlanAssistantState extends State<_PlanAssistant> {
  late TripPlanPrefs _prefs = widget.initial;
  int _step = 0;

  late final List<_Question> _questions = [
    _Question.pace,
    _Question.start,
    if (widget.dayCount >= 2) _Question.edgeDays,
    _Question.lunch,
  ];

  bool get _last => _step == _questions.length - 1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final question = _questions[_step];
    final (title, options) = _content(context, question);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSizes.screenEdge, 0, AppSizes.screenEdge, AppSizes.space16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                for (var i = 0; i < _questions.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSizes.space4),
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 4,
                      decoration: BoxDecoration(
                        color:
                            i <= _step ? scheme.primary : scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSizes.space16),
            Text(
              l10n.planAssistantStep(_step + 1, _questions.length),
              style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSizes.space4),
            AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0.06, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: Column(
                key: ValueKey(question),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: text.headlineSmall),
                  const SizedBox(height: AppSizes.space16),
                  for (final option in options) ...[
                    _OptionCard(option: option),
                    const SizedBox(height: AppSizes.space8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSizes.space16),
            Row(
              children: [
                if (_step > 0)
                  TextButton(
                    onPressed: () => setState(() => _step--),
                    child: Text(l10n.planAssistantBack),
                  )
                else
                  TextButton(
                    onPressed: () => Navigator.pop(context, _prefs),
                    child: Text(l10n.planAssistantSkip),
                  ),
                const SizedBox(width: AppSizes.space12),
                // The theme makes filled buttons full width; here it takes
                // the rest of the row.
                Expanded(
                  child: FilledButton(
                    onPressed: _last
                        ? () => Navigator.pop(context, _prefs)
                        : () => setState(() => _step++),
                    child: Text(_last
                        ? l10n.planAssistantBuild
                        : l10n.planAssistantNext),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  (String, List<_Option>) _content(BuildContext context, _Question q) {
    final l10n = context.l10n;
    _Option option<T>(T value, T current, AppIconData icon, String title,
            String body, TripPlanPrefs Function() pick) =>
        _Option(
          icon: icon,
          title: title,
          body: body,
          selected: value == current,
          onTap: () => setState(() => _prefs = pick()),
        );
    return switch (q) {
      _Question.pace => (
          l10n.planQPace,
          [
            option(
                PlanPace.relaxed,
                _prefs.pace,
                AppIcons.beach,
                l10n.planPaceRelaxed,
                l10n.planPaceRelaxedBody,
                () => _prefs.copyWith(pace: PlanPace.relaxed)),
            option(
                PlanPace.balanced,
                _prefs.pace,
                AppIcons.walk,
                l10n.planPaceBalanced,
                l10n.planPaceBalancedBody,
                () => _prefs.copyWith(pace: PlanPace.balanced)),
            option(
                PlanPace.packed,
                _prefs.pace,
                AppIcons.sparkle,
                l10n.planPacePacked,
                l10n.planPacePackedBody,
                () => _prefs.copyWith(pace: PlanPace.packed)),
          ]
        ),
      _Question.start => (
          l10n.planQStart,
          [
            option(
                PlanStart.early,
                _prefs.start,
                AppIcons.lightMode,
                l10n.planStartEarly,
                l10n.planStartEarlyBody,
                () => _prefs.copyWith(start: PlanStart.early)),
            option(
                PlanStart.normal,
                _prefs.start,
                AppIcons.time,
                l10n.planStartNormal,
                l10n.planStartNormalBody,
                () => _prefs.copyWith(start: PlanStart.normal)),
            option(
                PlanStart.late,
                _prefs.start,
                AppIcons.darkMode,
                l10n.planStartLate,
                l10n.planStartLateBody,
                () => _prefs.copyWith(start: PlanStart.late)),
          ]
        ),
      _Question.edgeDays => (
          l10n.planQEdgeDays,
          [
            option(
                false,
                _prefs.halfEdgeDays,
                AppIcons.calendar,
                l10n.planEdgeFull,
                l10n.planEdgeFullBody,
                () => _prefs.copyWith(halfEdgeDays: false)),
            option(
                true,
                _prefs.halfEdgeDays,
                AppIcons.flight,
                l10n.planEdgeHalf,
                l10n.planEdgeHalfBody,
                () => _prefs.copyWith(halfEdgeDays: true)),
          ]
        ),
      _Question.lunch => (
          l10n.planQLunch,
          [
            option(true, _prefs.lunch, AppIcons.food, l10n.planLunchYes,
                l10n.planLunchYesBody, () => _prefs.copyWith(lunch: true)),
            option(false, _prefs.lunch, AppIcons.close, l10n.planLunchNo,
                l10n.planLunchNoBody, () => _prefs.copyWith(lunch: false)),
          ]
        ),
    };
  }
}

class _Option {
  const _Option({
    required this.icon,
    required this.title,
    required this.body,
    required this.selected,
    required this.onTap,
  });

  final AppIconData icon;
  final String title;
  final String body;
  final bool selected;
  final VoidCallback onTap;
}

/// One answer: icon, title and what it means; the chosen one is tinted.
class _OptionCard extends StatelessWidget {
  const _OptionCard({required this.option});

  final _Option option;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final selected = option.selected;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? scheme.primary.withValues(alpha: 0.10)
            : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: option.onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.space16),
            child: Row(
              children: [
                AppIcon(option.icon,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant),
                const SizedBox(width: AppSizes.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(option.title, style: text.titleMedium),
                      const SizedBox(height: AppSizes.space2),
                      Text(option.body,
                          style: text.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.space8),
                AnimatedOpacity(
                  opacity: selected ? 1 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: AppIcon(AppIcons.done, color: scheme.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
