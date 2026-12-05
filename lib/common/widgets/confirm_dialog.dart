import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// Asks "really?" with Cancel and [confirm]. A native alert on iOS (bold
/// default action, red destructive one), a Material dialog on Android.
/// Returns true only when the user confirmed.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  String? body,
  required String confirm,
  bool destructive = false,
}) async {
  final l10n = context.l10n;
  final ios = Theme.of(context).platform == TargetPlatform.iOS ||
      Theme.of(context).platform == TargetPlatform.macOS;
  Widget action(BuildContext ctx, String label, bool value) {
    final isConfirm = value;
    if (ios) {
      return CupertinoDialogAction(
        isDefaultAction: !isConfirm,
        isDestructiveAction: isConfirm && destructive,
        onPressed: () => Navigator.pop(ctx, value),
        child: Text(label),
      );
    }
    return TextButton(
      onPressed: () => Navigator.pop(ctx, value),
      style: isConfirm && destructive
          ? TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error)
          : null,
      child: Text(label),
    );
  }

  final ok = await showAdaptiveDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog.adaptive(
      title: Text(title),
      content: body == null ? null : Text(body),
      actions: [
        action(ctx, l10n.cancel, false),
        action(ctx, confirm, true),
      ],
    ),
  );
  return ok == true;
}
