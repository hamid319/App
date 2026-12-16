import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';

/// What the user chose in the onboarding's "invite code or account" sheet.
enum OnboardingAccountAction { register, signIn }

/// [code] is a valid 6-character invite code, or null when none was given.
typedef OnboardingInviteChoice = ({
  String? code,
  OnboardingAccountAction action,
});

/// Asks for an invite code, or lets the user go straight to signing in or
/// creating an account. Returns null when dismissed. Pure UI: the caller
/// stores the code and navigates. [locale] overrides the app's language
/// (the onboarding preview's language chip).
Future<OnboardingInviteChoice?> showOnboardingInviteSheet(
  BuildContext context, {
  Locale? locale,
}) {
  return showModalBottomSheet<OnboardingInviteChoice>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (sheetContext) {
      const sheet = _InviteSheet();
      return locale == null
          ? sheet
          : Localizations.override(
              context: sheetContext,
              locale: locale,
              child: sheet,
            );
    },
  );
}

/// Invite codes are 6 letters or digits.
final _validCode = RegExp(r'^[A-Z0-9]{6}$');

class _InviteSheet extends StatefulWidget {
  const _InviteSheet();

  @override
  State<_InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends State<_InviteSheet> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  String get _normalized => _code.text.trim().toUpperCase();

  void _continueWithCode() {
    final l10n = context.l10n;
    final code = _normalized;
    if (code.isEmpty) {
      setState(() => _error = l10n.enterInviteCode);
      return;
    }
    if (!_validCode.hasMatch(code)) {
      setState(() => _error = l10n.onb2InviteCodeInvalid);
      return;
    }
    Navigator.pop<OnboardingInviteChoice>(
      context,
      (code: code, action: OnboardingAccountAction.register),
    );
  }

  /// Sign in or create an account; a complete code in the field comes along.
  void _account(OnboardingAccountAction action) {
    final code = _normalized;
    Navigator.pop<OnboardingInviteChoice>(
      context,
      (code: _validCode.hasMatch(code) ? code : null, action: action),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      // Stays above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.space24,
            AppSizes.space8,
            AppSizes.space24,
            AppSizes.space16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(l10n.onb2InviteSheetTitle, style: text.titleLarge),
              ),
              const SizedBox(height: AppSizes.space8),
              Text(
                l10n.onb2InviteSheetSubtitle,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSizes.space16),
              TextField(
                key: const Key('onboarding_invite_code_field'),
                controller: _code,
                maxLength: 6,
                textAlign: TextAlign.center,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                enableSuggestions: false,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                  TextInputFormatter.withFunction(
                    (_, value) =>
                        value.copyWith(text: value.text.toUpperCase()),
                  ),
                ],
                style: text.headlineSmall?.copyWith(letterSpacing: 6),
                decoration: InputDecoration(
                  hintText: l10n.inviteCodeHint,
                  helperText: l10n.inviteCodeFieldLabel,
                  errorText: _error,
                  counterText: '',
                ),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                onSubmitted: (_) => _continueWithCode(),
              ),
              const SizedBox(height: AppSizes.space16),
              ElevatedButton(
                key: const Key('onboarding_invite_continue'),
                onPressed: _continueWithCode,
                child: Text(l10n.onb2InviteContinue),
              ),
              const SizedBox(height: AppSizes.space16),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.space12,
                    ),
                    child: Text(
                      l10n.onb2InviteOr,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: AppSizes.space16),
              OutlinedButton(
                key: const Key('onboarding_invite_sign_in'),
                onPressed: () => _account(OnboardingAccountAction.signIn),
                child: Text(l10n.gateHaveAccount, textAlign: TextAlign.center),
              ),
              const SizedBox(height: AppSizes.space4),
              TextButton(
                key: const Key('onboarding_invite_register'),
                onPressed: () => _account(OnboardingAccountAction.register),
                child: Text(
                  l10n.gateCreateAccount,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
