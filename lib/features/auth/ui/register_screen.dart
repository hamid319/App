import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/errors/user_message.dart';
import '../../../app/account_entry.dart';
import '../logic/auth_controller.dart';
import '../../../common/widgets/legal_links.dart';
import '../widgets/social_sign_in_buttons.dart';
import '../../../common/widgets/ticket.dart';
import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';
import '../../../common/widgets/wordmark.dart';
import '../../../common/widgets/app_icon.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  bool _entered = false;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    // Navigate home once registration succeeds
    ref.listen<AsyncValue>(authControllerProvider, (previous, next) {
      next.whenData((user) {
        // A guest session is not a finished sign-in; wait for a real account.
        if (user != null && !user.isAnonymous && mounted && !_entered) {
          // Auth can emit the account more than once; finish only once.
          _entered = true;
          finishAccountEntry(context);
        }
      });
    });

    return Scaffold(
      appBar: AppBar(),
      // Scrollable so the keyboard cannot push the form off a small screen.
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.space24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Wordmark(size: 22),
                ),
                const SizedBox(height: AppSizes.space24),
                Text(
                  context.l10n.registerHeadline,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSizes.space8),
                Text(
                  context.l10n.registerSubtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: AppSizes.space32),
                const SocialSignInButtons(),
                const SizedBox(height: AppSizes.space24),
                Ticket(
                  raised: true,
                  padding:
                      const EdgeInsets.all(AppSizes.space16 + AppSizes.space4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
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
                      TextFormField(
                        controller: passwordController,
                        autofillHints: const [AutofillHints.newPassword],
                        // Return on the keyboard submits, as the button does.
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _handleRegister(),
                        decoration: InputDecoration(
                            labelText: context.l10n.passwordLabel,
                            prefixIcon: const AppIcon(AppIcons.lock)),
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return context.l10n.passwordRequired;
                          }
                          if (value.length < 6) {
                            return context.l10n.passwordTooShort;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSizes.space24),
                      // Error message
                      authState.when(
                        data: (_) => const SizedBox.shrink(),
                        loading: () => const SizedBox.shrink(),
                        error: (error, stack) => Container(
                          margin:
                              const EdgeInsets.only(bottom: AppSizes.space16),
                          padding: const EdgeInsets.all(AppSizes.space12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.errorContainer,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusSm),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.error,
                              width: AppSizes.edge,
                            ),
                          ),
                          child: Text(
                            userMessage(error,
                                fallback: context.l10n.signupFailed,
                                l10n: context.l10n),
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed:
                              authState.isLoading ? null : _handleRegister,
                          child: authState.isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator.adaptive(
                                      strokeWidth: 2),
                                )
                              : Text(context.l10n.registerButton),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.space16),
                LegalConsentText(
                  lead: context.l10n.legalConsentLead,
                  and: context.l10n.legalConsentAnd,
                  tail: context.l10n.legalConsentTail,
                ),
                const SizedBox(height: AppSizes.space8),
                TextButton(
                  onPressed: () => context.pushReplacement('/login'),
                  child: Text(context.l10n.haveAccountLogin),
                ),
                if (authState.value?.isAnonymous ?? false)
                  TextButton(
                    onPressed: () => context.go('/home'),
                    child: Text(context.l10n.continueAsGuest),
                  ),
              ],
            ),
          ),
        ),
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
