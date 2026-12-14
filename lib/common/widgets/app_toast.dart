import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/sizes.dart';
import 'app_icon.dart';

/// What a toast reports. Every toast in the app uses the same dark pill; the
/// tone only changes the icon in front of the message, so messages look the
/// same everywhere and errors still stand out.
enum ToastTone { info, success, error }

/// The one way to show a short message at the bottom of the screen.
///
/// Use `context.toast(...)` while the widget is mounted, or capture
/// `ScaffoldMessenger.of(context)` before an `await` and call
/// `messenger.toast(...)` afterwards.
extension AppToastMessenger on ScaffoldMessengerState {
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> toast(
    String message, {
    ToastTone tone = ToastTone.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
    double bottomGap = 0,
  }) {
    hideCurrentSnackBar();
    return showSnackBar(buildToast(
      message,
      tone: tone,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
      bottomGap: bottomGap,
    ));
  }
}

extension AppToastContext on BuildContext {
  /// Shows a toast. [bottomGap] lifts it above controls at the bottom of the
  /// screen (e.g. the swipe buttons) so it never covers a button.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? toast(
    String message, {
    ToastTone tone = ToastTone.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
    double bottomGap = 0,
  }) =>
      ScaffoldMessenger.maybeOf(this)?.toast(
        message,
        tone: tone,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        bottomGap: bottomGap,
      );
}

/// The toast as a [SnackBar]; exposed for tests.
SnackBar buildToast(
  String message, {
  ToastTone tone = ToastTone.info,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
  double bottomGap = 0,
}) {
  final hasAction = actionLabel != null && onAction != null;
  return SnackBar(
    behavior: SnackBarBehavior.floating,
    // The pill is ink like the dark tab pages behind it in dark mode; the
    // hairline keeps its edge visible there and disappears on cream.
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      side: const BorderSide(color: BrandColors.toastEdge),
    ),
    margin: EdgeInsets.fromLTRB(
      AppSizes.screenEdge,
      0,
      AppSizes.screenEdge,
      AppSizes.space12 + bottomGap,
    ),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSizes.space16,
      vertical: AppSizes.space4,
    ),
    duration: duration ??
        (tone == ToastTone.error || hasAction
            ? const Duration(seconds: 5)
            : const Duration(seconds: 3)),
    // A toast with an action would otherwise stay until it is dismissed.
    persist: false,
    content: Row(
      children: [
        _ToastIcon(tone: tone),
        const SizedBox(width: AppSizes.space12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.space12),
            child: Text(message),
          ),
        ),
      ],
    ),
    action: hasAction
        ? SnackBarAction(label: actionLabel, onPressed: onAction)
        : null,
  );
}

class _ToastIcon extends StatelessWidget {
  const _ToastIcon({required this.tone});

  final ToastTone tone;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (tone) {
      ToastTone.info => (AppIcons.info, Colors.white),
      ToastTone.success => (AppIcons.done, BrandColors.lime),
      ToastTone.error => (AppIcons.error, BrandColors.errorOnDark),
    };
    return ExcludeSemantics(child: AppIcon(icon, size: 20, color: color));
  }
}
