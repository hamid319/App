import '../widgets/auth_switch_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/errors/user_message.dart';
import '../logic/auth_controller.dart';
import '../../../common/widgets/legal_links.dart';
import '../widgets/social_sign_in_buttons.dart';
import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/primary_button.dart';

/// The sign-up form inside [AuthScreen]; [onLogin] switches to login.
class RegisterForm extends ConsumerStatefulWidget {
  const RegisterForm(
      {super.key,
      required this.initialEmail,
      required this.onEmail,
      required this.onPasswordFocus,
      required this.onLogin});

  final String initialEmail;
  final ValueChanged<String> onEmail;
  final ValueChanged<bool> onPasswordFocus;
  final VoidCallback onLogin;

  @override
  ConsumerState<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends ConsumerState<RegisterForm> {
  bool _hidden = true;

  final nameController = TextEditingController();
  late final emailController = TextEditingController(text: widget.initialEmail);
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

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
            controller: nameController,
            autofillHints: const [AutofillHints.username],
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: context.l10n.nameLabel,
              prefixIcon: const AppIcon(AppIcons.profile),
              hintText: context.l10n.nameHint,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return context.l10n.nameRequired;
              }
              if (value.trim().length < 2) {
                return context.l10n.nameTooShort;
              }
              return null;
            },
          ),
          const SizedBox(height: AppSizes.space16),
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
                autofillHints: const [AutofillHints.newPassword],
                // Return on the keyboard submits, as the button does.
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _handleRegister(),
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
          const SizedBox(height: AppSizes.space24),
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
                userMessage(error,
                    fallback: context.l10n.signupFailed, l10n: context.l10n),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
          PrimaryButton(
              label: context.l10n.registerButton,
              isLoading: authState.isLoading,
              onPressed: _handleRegister),
          const SizedBox(height: AppSizes.space16),
          LegalConsentText(
            lead: context.l10n.legalConsentLead,
            and: context.l10n.legalConsentAnd,
            tail: context.l10n.legalConsentTail,
          ),
          const SizedBox(height: AppSizes.space8),
          TextButton(
            onPressed: authState.isLoading ? null : widget.onLogin,
            child: AuthSwitchLabel(context.l10n.haveAccountLogin),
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

  Future<void> _handleRegister() async {
    // Return on the keyboard can fire while a sign-up is still running.
    if (ref.read(authControllerProvider).isLoading) return;
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      await ref.read(authControllerProvider.notifier).signup(
            emailController.text.trim(),
            passwordController.text,
            displayName: nameController.text.trim(),
          );
    } catch (e) {
      // Errors are surfaced through the AsyncValue state
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
