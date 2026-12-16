import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/popular_cities.dart';
import '../../../core/services/preferences_service.dart';
import '../../../main_providers.dart';

/// The onboarding draft: which step is open and what the user picked.
/// Nothing is saved until one of the `complete*` methods runs.
class OnboardingState {
  const OnboardingState({
    this.step = 0,
    this.selectedCity,
    this.notSureSelected = false,
    this.committing = false,
    this.completed = false,
  });

  /// 0 welcome, 1 city picker, 2 the stamp waiting for the city, 3 hold.
  final int step;
  final PopularCity? selectedCity;
  final bool notSureSelected;

  /// The hold (or tap) on the last step is done and the orange fill is
  /// covering the screen; nothing can go back any more.
  final bool committing;

  /// A completion has started; later calls do nothing.
  final bool completed;

  bool get canContinue => selectedCity != null || notSureSelected;

  OnboardingState copyWith({
    int? step,
    bool? committing,
    bool? completed,
  }) =>
      OnboardingState(
        step: step ?? this.step,
        selectedCity: selectedCity,
        notSureSelected: notSureSelected,
        committing: committing ?? this.committing,
        completed: completed ?? this.completed,
      );
}

final onboardingControllerProvider =
    NotifierProvider.autoDispose<OnboardingController, OnboardingState>(
  OnboardingController.new,
);

class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void start() => _goTo(1);

  /// One step back; does nothing on the welcome step or while committing.
  void back() {
    if (state.committing || state.step == 0) return;
    _goTo(state.step - 1);
  }

  void selectCity(PopularCity city) {
    state = OnboardingState(step: state.step, selectedCity: city);
  }

  void selectNotSure() {
    state = OnboardingState(step: state.step, notSureSelected: true);
  }

  /// "Skip" on the city step: same as "Not sure yet", then the next step.
  void skipCity() {
    state = const OnboardingState(step: 2, notSureSelected: true);
  }

  void continueFromCity() {
    if (state.canContinue) _goTo(2);
  }

  void continueFromStamp() => _goTo(3);

  void startCommit() {
    if (state.committing || state.completed) return;
    state = state.copyWith(committing: true);
  }

  /// Finishes after the hold: saves the picked city (if any) as the
  /// Discover city and marks the onboarding as seen. Returns the route to
  /// open, or null when a completion already ran. [preview] saves nothing.
  /// If saving fails, the guard is released and the error rethrown.
  Future<String?> completeCommitted({required bool preview}) async {
    if (state.completed) return null;
    final city = state.selectedCity;
    state = state.copyWith(completed: true);
    if (!preview) {
      try {
        if (city != null) {
          await PreferencesService.setOnboardingCityId(city.id);
          // Drops a cached copy (e.g. after a reset from /dev); nothing is
          // watched here, so this costs no reads.
          if (ref.mounted) {
            ref.read(discoverPreferencesRevisionProvider.notifier).bump();
          }
        }
        await PreferencesService.setOnboardingShown();
        _clearPendingInvite();
      } catch (_) {
        // Back to the hold step with the guard released, so a new hold or
        // tap retries.
        if (ref.mounted) {
          state = state.copyWith(completed: false, committing: false);
        }
        rethrow;
      }
    }
    return city != null ? '/discover' : '/home';
  }

  Future<String?> completeGuest({required bool preview}) =>
      _completePlain(preview: preview, route: '/home');

  Future<String?> _completePlain({
    required bool preview,
    required String route,
  }) async {
    if (state.completed) return null;
    state = state.copyWith(completed: true);
    if (!preview) {
      try {
        await PreferencesService.setOnboardingShown();
        _clearPendingInvite();
      } catch (_) {
        if (ref.mounted) state = state.copyWith(completed: false);
        rethrow;
      }
    }
    return route;
  }

  /// A code entered in the invite sheet is only for the login/register
  /// path; finishing here any other way drops it.
  void _clearPendingInvite() {
    if (ref.mounted) ref.read(pendingInviteCodeProvider.notifier).set(null);
  }

  void _goTo(int step) {
    if (state.completed) return;
    state = state.copyWith(step: step.clamp(0, 3));
  }
}
