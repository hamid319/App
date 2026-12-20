import '../widgets/auth_switch_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../logic/auth_controller.dart';
import '../../../common/widgets/legal_links.dart';
import '../widgets/social_sign_in_buttons.dart';
import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/primary_button.dart';

/// The login form inside [AuthScreen]; [onRegister] switches to sign-up.
class LoginForm extends ConsumerStatefulWidget {
  const LoginForm(
      {super.key,
      required this.initialEmail,
      required this.onEmail,
      required this.onPasswordFocus,
      required this.onRegister});

  final String initialEmail;
  final ValueChanged<String> onEmail;
  final ValueChanged<bool> onPasswordFocus;
  final VoidCallback onRegister;

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  bool _hidden = true;

  late final emailController = TextEditingController(text: widget.initialEmail);
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Future<void> _handleLogin() async {
    // Return on the keyboard can fire while a sign-in is still running.
    if (ref.read(authControllerProvider).isLoading) return;
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      await ref.read(authControllerProvider.notifier).login(
            emailController.text.trim(),
            passwordController.text,
          );
    } catch (e) {
      // Errors are surfaced through the AsyncValue state
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SocialSignInButtons(),
          const SizedBox(height: AppSizes.space24),
          TextFormField(
            controller: emailController,
            onChanged: widget.onEmail,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
                labelText: context.l10n.emailLabel,
                prefixIcon: const AppIcon(AppIcons.mail)),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return context.l10n.emailRequired;
              }
              if (!value.contains('@')) {
                return context.l10n.emailInvalid;
              }
              return null;
            },
          ),
          const SizedBox(height: AppSizes.space16),
          Focus(
              onFocusChange: widget.onPasswordFocus,
              child: TextFormField(
                controller: passwordController,
                autofillHints: const [AutofillHints.password],
                // Return on the keyboard submits, as the button does.
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _handleLogin(),
                decoration: InputDecoration(
                    labelText: context.l10n.passwordLabel,
                    prefixIcon: const AppIcon(AppIcons.lock),
                    suffixIcon: IconButton(
                        tooltip: _hidden
                            ? context.l10n.authShowPassword
                            : context.l10n.authHidePassword,
                        onPressed: () => setState(() => _hidden = !_hidden),
                        icon: AppIcon(
                            _hidden
                                ? AppIcons.showPassword
                                : AppIcons.hidePassword,
                            size: 20))),
                obscureText: _hidden,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return context.l10n.passwordRequired;
                  }
                  if (value.length < 6) {
                    return context.l10n.passwordTooShort;
                  }
                  return null;
                },
              )),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.push(
                Uri(
                  path: '/forgot-password',
                  queryParameters: {
                    if (emailController.text.trim().isNotEmpty)
                      'email': emailController.text.trim(),
                  },
                ).toString(),
              ),
              child: Text(context.l10n.forgotPasswordLink),
            ),
          ),
          const SizedBox(height: AppSizes.space8),
          // Error message
          authState.when(
            data: (_) => const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
            error: (error, stack) => Container(
              margin: const EdgeInsets.only(bottom: AppSizes.space16),
              padding: const EdgeInsets.all(AppSizes.space12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                border: Border.all(
                  color: Theme.of(context).colorScheme.error,
                  width: AppSizes.edge,
                ),
              ),
              child: Text(
                _getErrorMessage(error),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
          PrimaryButton(
              label: context.l10n.loginButton,
              isLoading: authState.isLoading,
              onPressed: _handleLogin),
          const SizedBox(height: AppSizes.space16),
          LegalConsentText(
            lead: context.l10n.legalConsentLead,
            and: context.l10n.legalConsentAnd,
            tail: context.l10n.legalConsentTail,
          ),
          const SizedBox(height: AppSizes.space8),
          TextButton(
            onPressed: authState.isLoading ? null : widget.onRegister,
            child: AuthSwitchLabel(context.l10n.noAccountRegister),
          ),
          if (!Navigator.canPop(context) &&
              (authState.value?.isAnonymous ?? false))
            TextButton(
              onPressed: () => context.go('/home'),
              child: Text(context.l10n.continueAsGuest),
            ),
        ],
      ),
    );
  }

  String _getErrorMessage(Object error) {
    final errorString = error.toString().toLowerCase();

    // Firebase Auth Exception Codes
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return context.l10n.authUserNotFound;
        case 'wrong-password':
          return context.l10n.authWrongPassword;
        case 'invalid-email':
          return context.l10n.authInvalidEmail;
        case 'user-disabled':
          return context.l10n.authUserDisabled;
        case 'too-many-requests':
          return context.l10n.authTooManyRequests;
        case 'network-request-failed':
          return context.l10n.authNetwork;
        case 'invalid-credential':
          return context.l10n.authInvalidCredential;
        case 'account-exists-with-different-credential':
        case 'email-already-in-use':
          return context.l10n.authAccountExistsOtherMethod;
        default:
          return context.l10n.loginFailed;
      }
    }

    // Fallback for string-based error matching
    if (errorString.contains('user-not-found')) {
      return context.l10n.authUserNotFound;
    } else if (errorString.contains('wrong-password')) {
      return context.l10n.authWrongPassword;
    } else if (errorString.contains('invalid-email')) {
      return context.l10n.authInvalidEmail;
    } else if (errorString.contains('user-disabled')) {
      return context.l10n.authUserDisabled;
    } else if (errorString.contains('too-many-requests')) {
      return context.l10n.authTooManyRequests;
    } else if (errorString.contains('network')) {
      return context.l10n.authNetwork;
    }
    return context.l10n.errorGeneric;
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
