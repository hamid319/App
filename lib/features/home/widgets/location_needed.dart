import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/widgets/ticket.dart';
import '../../../core/constants/sizes.dart';
import '../../../core/services/location_service.dart';
import '../../../l10n/l10n.dart';
import '../../../main_providers.dart';
import '../../swipe/widgets/discover_filters.dart';
import '../../../common/widgets/app_icon.dart';

/// Shown instead of places when browsing "near me" without a position:
/// says why and offers to pick a city (remembered like any other choice),
/// plus the fix for the reason (allow location, turn it on, try again).
class LocationNeeded extends ConsumerWidget {
  const LocationNeeded({
    super.key,
    required this.problem,
    required this.onRetry,
  });

  final LocationProblem problem;

  /// Asks for the position again (and the permission, when it can).
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final service = ref.read(locationServiceProvider);
    final (body, fixLabel, onFix) = switch (problem) {
      LocationProblem.denied => (
          l10n.locationNeededDenied,
          l10n.locationAllow,
          onRetry,
        ),
      LocationProblem.deniedForever => (
          l10n.locationNeededDenied,
          l10n.locationAllow,
          () => service.openSettingsFor(problem),
        ),
      LocationProblem.servicesOff => (
          l10n.locationNeededServicesOff,
          l10n.locationTurnOn,
          () => service.openSettingsFor(problem),
        ),
      LocationProblem.noFix => (
          l10n.locationNeededNoFix,
          l10n.retry,
          onRetry,
        ),
    };
    // After the settings, coming back needs a way to look again.
    final opensSettings = problem == LocationProblem.deniedForever ||
        problem == LocationProblem.servicesOff;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.space32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: IconBadge(icon: AppIcons.locationOff)),
            const SizedBox(height: AppSizes.space24),
            Text(
              l10n.locationNeededTitle,
              style: text.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.space8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSizes.space24),
            FilledButton.icon(
              onPressed: () => showLocationPicker(context, ref),
              icon: const AppIcon(AppIcons.place),
              label: Text(l10n.locationPickCity),
            ),
            const SizedBox(height: AppSizes.space8),
            OutlinedButton(onPressed: onFix, child: Text(fixLabel)),
            if (opensSettings)
              TextButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      ),
    );
  }
}
