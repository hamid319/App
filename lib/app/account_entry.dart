import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../common/models/user_model.dart';
import '../common/widgets/app_toast.dart';
import '../core/errors/user_message.dart';
import '../core/services/preferences_service.dart';
import '../features/auth/logic/auth_controller.dart';
import '../features/group/logic/group_controller.dart';
import '../l10n/l10n.dart';
import '../main_providers.dart';
import 'routes.dart';

/// Runs once a real (non-guest) account has signed in or registered on the
/// login or register page. Marks onboarding as done, then joins the trip of an
/// invite code entered in onboarding ([pendingInviteCodeProvider]) and opens
/// it. Without a code, or when joining fails (a toast says why), it opens
/// `/trips`. Lives in `app/` because auth may not import the group feature.
Future<void> finishAccountEntry(BuildContext context) async {
  // The page may be closed while this runs (the router leaves /login once an
  // account exists), so read through the container, never the page's ref.
  final container = ProviderScope.containerOf(context, listen: false);
  final router = container.read(routerProvider);
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final pending = container.read(pendingInviteCodeProvider.notifier);

  // The Firebase session can appear before the account's profile has loaded,
  // and joining needs the profile. Wait for it; if it does not come, keep the
  // code so the user can try again, and stay where they are.
  if (container.read(pendingInviteCodeProvider) != null &&
      !await _accountReady(container)) {
    messenger?.toast(l10n.errorJoinGroup, tone: ToastTone.error);
    return;
  }
  final code = pending.take();

  String? groupId;
  Object? joinError;
  if (code != null) {
    try {
      await container
          .read(groupControllerProvider.notifier)
          .joinByInviteCodeOnly(code);
      final state = container.read(groupControllerProvider);
      if (state.hasError) {
        joinError = state.error;
      } else {
        groupId = container.read(selectedGroupIdProvider);
      }
    } catch (e) {
      // Thrown before the controller's own error handling (e.g. the profile
      // is not loaded yet): still finish below, so the user is never stuck
      // on the sign-in page with onboarding unfinished.
      joinError = e;
    }
  }

  if (!await PreferencesService.hasSeenOnboarding()) {
    await PreferencesService.setOnboardingShown();
  }

  if (joinError != null) {
    messenger?.toast(
      userMessage(joinError, fallback: l10n.errorJoinGroup, l10n: l10n),
      tone: ToastTone.error,
    );
  }
  router.go(groupId != null ? '/trip/$groupId' : '/trips');
}

/// How long [finishAccountEntry] waits for the account's profile.
const accountReadyTimeout = Duration(seconds: 15);

/// Whether the signed-in Firebase session is a real account and
/// [authControllerProvider] holds its profile (same uid, not a guest). Waits
/// up to [accountReadyTimeout] for the profile to load.
Future<bool> _accountReady(ProviderContainer container) async {
  try {
    final session = await container
        .read(currentAccountProvider.future)
        .timeout(accountReadyTimeout);
    if (session == null || session.isGuest) return false;
    bool matches(UserModel? user) =>
        user != null && !user.isAnonymous && user.uid == session.uid;

    final ready = Completer<bool>();
    final sub = container.listen<AsyncValue<UserModel?>>(
      authControllerProvider,
      (_, next) {
        if (!ready.isCompleted && matches(next.value)) ready.complete(true);
      },
      fireImmediately: true,
    );
    try {
      return await ready.future
          .timeout(accountReadyTimeout, onTimeout: () => false);
    } finally {
      sub.close();
    }
  } catch (_) {
    return false;
  }
}
