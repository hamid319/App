import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/sizes.dart';
import '../../../core/errors/user_message.dart';
import '../../../core/services/social_sign_in_service.dart';
import '../../../l10n/l10n.dart';
import '../../../main_providers.dart';
import '../logic/auth_controller.dart';
import 'link_account_dialog.dart';
import '../../../common/widgets/app_icon.dart';

/// "Continue with Apple" (iOS only) and "Continue with Google", then an
/// "or" divider above the email form. Used on the login and register
/// screens; one tap signs in or creates the account.
///
/// Styled after Apple's and Google's button guidelines: Apple black (white
/// in dark mode) with the Apple logo, Google light with the full-colour G,
/// both the same size, Apple first.
class SocialSignInButtons extends ConsumerWidget {
  const SocialSignInButtons({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final busy = ref.watch(authControllerProvider).isLoading;
    final showApple = ref.watch(socialSignInServiceProvider).appleAvailable;
    final dark = Theme.of(context).brightness == Brightness.dark;

    Future<void> signIn(SocialProvider provider) async {
      final pending =
          await ref.read(authControllerProvider.notifier).signInWith(provider);
      if (pending != null && context.mounted) {
        await _linkExistingAccount(context, ref, pending);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showApple) ...[
          _ProviderButton(
            label: l10n.continueWithProvider(SocialProvider.apple.brandName),
            icon: AppIcon(AppIcons.apple,
                size: 22, color: dark ? Colors.black : Colors.white),
            background: dark ? Colors.white : Colors.black,
            foreground: dark ? Colors.black : Colors.white,
            onPressed: busy ? null : () => signIn(SocialProvider.apple),
          ),
          const SizedBox(height: AppSizes.space12),
        ],
        _ProviderButton(
          label: l10n.continueWithProvider(SocialProvider.google.brandName),
          icon: SvgPicture.string(_googleG, width: 18, height: 18),
          background: dark ? const Color(0xFF131314) : Colors.white,
          foreground: dark ? const Color(0xFFE3E3E3) : const Color(0xFF1F1F1F),
          border: dark ? const Color(0xFF8E918F) : const Color(0xFF747775),
          onPressed: busy ? null : () => signIn(SocialProvider.google),
        ),
        const SizedBox(height: AppSizes.space24),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.space12),
              child: Text(
                l10n.orDivider,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
      ],
    );
  }
}

/// The email of a Google/Apple sign-in already has a password account: ask
/// for that password (again after a wrong one), then connect the two.
Future<void> _linkExistingAccount(
    BuildContext context, WidgetRef ref, PendingSocialLink pending) async {
  String? error;
  while (true) {
    if (!context.mounted) return;
    final password = await showDialog<String>(
      context: context,
      builder: (_) => LinkAccountDialog(
        email: pending.email,
        providerName: pending.provider.brandName,
        error: error,
      ),
    );
    if (password == null || !context.mounted) return;
    try {
      await ref
          .read(authControllerProvider.notifier)
          .linkWithPassword(pending, password);
      return;
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      final l10n = context.l10n;
      error = switch (e.code) {
        'wrong-password' || 'invalid-credential' => l10n.authWrongPassword,
        'too-many-requests' => l10n.authTooManyRequests,
        _ => userMessage(e, fallback: l10n.loginFailed, l10n: l10n),
      };
    }
  }
}

class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.border,
  });

  final String label;
  final Widget icon;
  final Color background;
  final Color foreground;
  final Color? border;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null ? 0.6 : 1,
      child: SizedBox(
        height: 50,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            backgroundColor: background,
            foregroundColor: foreground,
            disabledBackgroundColor: background,
            disabledForegroundColor: foreground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              side: border == null
                  ? BorderSide.none
                  : BorderSide(color: border!, width: 1),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: AppSizes.space12),
              Flexible(
                child: Text(label, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Google's standard multi-colour "G" (Google sign-in branding guidelines).
const _googleG = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">'
    '<path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/>'
    '<path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/>'
    '<path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/>'
    '<path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/>'
    '</svg>';
