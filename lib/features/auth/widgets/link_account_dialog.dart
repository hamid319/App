import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';

/// Asks for the password of the existing account when a Google or Apple
/// sign-in uses an email that already has one. Pops with the password, or
/// null when closed. [error] is shown after a wrong attempt.
class LinkAccountDialog extends StatefulWidget {
  const LinkAccountDialog({
    super.key,
    required this.email,
    required this.providerName,
    this.error,
  });

  final String email;
  final String providerName;
  final String? error;

  @override
  State<LinkAccountDialog> createState() => _LinkAccountDialogState();
}

class _LinkAccountDialogState extends State<LinkAccountDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final password = _password.text;
    if (password.isEmpty) return;
    Navigator.of(context).pop(password);
  }

  void _forgotPassword() {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push(Uri(
      path: '/forgot-password',
      queryParameters: {'email': widget.email},
    ).toString());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.linkAccountTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.linkAccountBody(widget.email, widget.providerName)),
          const SizedBox(height: AppSizes.space16),
          TextField(
            controller: _password,
            autofocus: true,
            obscureText: true,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: l10n.passwordLabel,
              errorText: widget.error,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _forgotPassword,
              child: Text(l10n.forgotPasswordLink),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.linkAccountButton(widget.providerName)),
        ),
      ],
    );
  }
}
