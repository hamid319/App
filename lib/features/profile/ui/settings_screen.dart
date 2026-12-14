import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/logic/account_deletion_controller.dart';
import '../../auth/logic/auth_controller.dart';
import '../../../app/app_version.dart';
import '../../../app/home_city_controller.dart';
import '../../../app/language_picker.dart';
import '../../../app/locale_controller.dart';
import '../../../app/theme_mode_controller.dart';
import '../../../app/theme_mode_picker.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/city_picker.dart';
import '../../../common/widgets/ticket.dart';
import '../../../core/config/app_config.dart';
import '../../../core/constants/sizes.dart';
import '../../../core/services/link_launcher.dart';
import '../../../core/services/social_sign_in_service.dart';
import '../../../core/errors/user_message.dart';
import '../../../l10n/l10n.dart';
import '../../../main_providers.dart';
import '../logic/push_settings_controller.dart';
import '../../../common/widgets/member_avatar.dart';
import '../../group/logic/group_controller.dart';
import '../logic/profile_controller.dart';
import '../../swipe/logic/swipe_controller.dart';
import '../../../common/widgets/confirm_dialog.dart';
import '../../../common/widgets/legal_links.dart';
import '../widgets/blocked_people_sheet.dart';
import '../../../common/widgets/app_toast.dart';
import '../../../common/widgets/app_icon.dart';

/// Open to everyone. The "General" and "Legal" sections work for guests
/// too; the "Account" section depends on having a real account.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(authControllerProvider).value;
    final hasAccount = user != null && !user.isAnonymous;
    final languageCode = ref.watch(localeControllerProvider)?.languageCode;
    final themeMode = ref.watch(themeModeControllerProvider);
    final homeCity = ref.watch(homeCityProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.screenEdge,
          AppSizes.space8,
          AppSizes.screenEdge,
          AppSizes.space32,
        ),
        children: [
          _ProfileCard(hasAccount: hasAccount),
          const SizedBox(height: AppSizes.groupGap),
          _SettingsGroup(
            label: l10n.settingsAppSection,
            tiles: [
              ListTile(
                leading: const AppIcon(AppIcons.language),
                title: Text(l10n.languageTitle),
                subtitle: Text(languageName(l10n, languageCode)),
                trailing: AppIcon(AppIcons.chevronRight,
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
                onTap: () => showLanguagePicker(context, ref),
              ),
              ListTile(
                leading: const AppIcon(AppIcons.darkMode),
                title: Text(l10n.appearanceTitle),
                subtitle: Text(themeModeName(l10n, themeMode)),
                trailing: AppIcon(AppIcons.chevronRight,
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
                onTap: () => showThemeModePicker(context, ref),
              ),
              ListTile(
                leading: const AppIcon(AppIcons.home),
                title: Text(l10n.homeCityTitle),
                subtitle: Text(homeCity?.nameFor(
                        Localizations.localeOf(context).languageCode) ??
                    l10n.homeCityNotSet),
                trailing: AppIcon(AppIcons.chevronRight,
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
                onTap: () => showCityPicker(
                  context,
                  offerCurrentLocation: false,
                  selectedId: homeCity?.id,
                  title: l10n.homeCityPickerTitle,
                  clearLabel: homeCity == null ? null : l10n.homeCityClear,
                  onClear: () =>
                      ref.read(homeCityProvider.notifier).setCity(null),
                  onSelected: (city) {
                    if (city != null) {
                      ref.read(homeCityProvider.notifier).setCity(city);
                    }
                  },
                ),
              ),
              if (hasAccount)
                SwitchListTile(
                  secondary: const AppIcon(AppIcons.notifications),
                  title: Text(l10n.pushSettingTitle),
                  subtitle: Text(l10n.pushSettingSubtitle),
                  value:
                      ref.watch(pushSettingsControllerProvider).value ?? true,
                  onChanged: (on) => ref
                      .read(pushSettingsControllerProvider.notifier)
                      .setEnabled(on,
                          languageCode:
                              Localizations.localeOf(context).languageCode),
                ),
              if (hasAccount)
                SwitchListTile(
                  secondary: const AppIcon(AppIcons.members),
                  title: Text(l10n.settingsShareTravel),
                  subtitle: Text(l10n.settingsShareTravelSubtitle),
                  value: ref.watch(travelStatusProvider).value ?? false,
                  onChanged: (on) =>
                      ref.read(travelStatusProvider.notifier).setSharing(on),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.groupGap),
          _SettingsGroup(
            label: l10n.settingsLegalSection,
            tiles: [
              ListTile(
                leading: const AppIcon(AppIcons.privacy),
                title: Text(l10n.privacy),
                subtitle: Text(l10n.privacySubtitle),
                trailing: AppIcon(AppIcons.chevronRight,
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
                onTap: () => _showDataPrivacy(context),
              ),
              ListTile(
                leading: const AppIcon(AppIcons.terms),
                title: Text(l10n.termsOfUse),
                subtitle: Text(l10n.termsSubtitle),
                trailing: AppIcon(AppIcons.openExternal,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
                onTap: () => openLegalPage(context, LegalPage.terms),
              ),
              if (hasAccount)
                ListTile(
                  leading: const AppIcon(AppIcons.personOff),
                  title: Text(l10n.blockedPeopleTitle),
                  subtitle: Text(l10n.blockedPeopleSubtitle),
                  trailing: AppIcon(AppIcons.chevronRight,
                      color: Theme.of(context).colorScheme.onSurfaceVariant),
                  onTap: () => showBlockedPeopleSheet(context),
                ),
              ListTile(
                leading: const AppIcon(AppIcons.security),
                title: Text(l10n.security),
                subtitle: Text(l10n.securitySubtitle),
                trailing: AppIcon(AppIcons.chevronRight,
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
                onTap: () => _showSecurity(context),
              ),
              ListTile(
                leading: const AppIcon(AppIcons.article),
                title: Text(l10n.licenses),
                trailing: AppIcon(AppIcons.chevronRight,
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Out We Go',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.groupGap),
          _SettingsGroup(
            label: l10n.settingsAccountSection,
            tiles: hasAccount
                ? [
                    ListTile(
                      leading: const AppIcon(AppIcons.payments),
                      title: Text(l10n.paypalHandleTitle),
                      subtitle: Text(
                        ref
                                .watch(profileControllerProvider)
                                .value
                                ?.paypalHandle ??
                            l10n.paypalHandleNone,
                      ),
                      trailing: AppIcon(AppIcons.chevronRight,
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant),
                      onTap: () => _editPaypalHandle(context, ref),
                    ),
                    if (user.email.isNotEmpty)
                      ListTile(
                        leading: const AppIcon(AppIcons.passwordReset),
                        title: Text(l10n.resetPasswordSetting),
                        subtitle: Text(l10n.resetPasswordSettingSubtitle),
                        trailing: AppIcon(AppIcons.chevronRight,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant),
                        onTap: () => context.push(
                          Uri(
                            path: '/forgot-password',
                            queryParameters: {
                              'email': user.email,
                              'from': 'settings',
                            },
                          ).toString(),
                        ),
                      ),
                    ListTile(
                      leading: AppIcon(AppIcons.logout,
                          color: Theme.of(context).colorScheme.error),
                      title: Text(
                        l10n.logout,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error),
                      ),
                      subtitle: Text(l10n.logoutSubtitle),
                      onTap: () => _showLogoutDialog(context, ref),
                    ),
                    const _DeleteAccountTile(),
                  ]
                : [
                    ListTile(
                      leading: const AppIcon(AppIcons.invite),
                      title: Text(l10n.gateCreateAccount),
                      subtitle: Text(l10n.createAccountToManage),
                      trailing: AppIcon(AppIcons.chevronRight,
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant),
                      onTap: () => context.push('/register'),
                    ),
                    ListTile(
                      leading: const AppIcon(AppIcons.login),
                      title: Text(l10n.gateHaveAccount),
                      trailing: AppIcon(AppIcons.chevronRight,
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant),
                      onTap: () => context.push('/login'),
                    ),
                    const _DeleteAccountTile(),
                  ],
          ),
          const _VersionLine(),
        ],
      ),
    );
  }

  /// Optional paypal.me name, used for payment links in trip costs.
  Future<void> _editPaypalHandle(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final uid = ref.read(authControllerProvider).value?.uid;
    if (uid == null) return;
    // No dispose(): the dialog still builds with it during its close animation.
    final controller = TextEditingController(
        text: ref.read(profileControllerProvider).value?.paypalHandle ?? '');
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.paypalHandleTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.paypalHandleBody),
            const SizedBox(height: AppSizes.space12),
            TextField(
              controller: controller,
              autofocus: true,
              autocorrect: false,
              decoration: InputDecoration(
                prefixText: l10n.paypalHandlePrefix,
                hintText: l10n.paypalHandleHint,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (value == null) return;
    final handle = value
        .trim()
        .replaceFirst(RegExp(r'^(https?://)?(www\.)?paypal\.me/'), '');
    await ref.read(profileControllerProvider.notifier).updateProfile(
      uid,
      {'paypalHandle': handle.isEmpty ? null : handle},
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    confirmDialog(context,
            title: l10n.logout,
            body: l10n.logoutConfirm,
            confirm: l10n.logout,
            destructive: true)
        .then((ok) async {
      if (!ok) return;
      await ref.read(authControllerProvider.notifier).logout();
      if (context.mounted) {
        // Logging out starts a fresh guest session, so go back to swiping.
        context.go('/home');
      }
    });
  }

  void _showDataPrivacy(BuildContext context) {
    final l10n = context.l10n;
    _showInfoDialog(
      context,
      title: l10n.privacy,
      children: [
        _bold(l10n.privacyWhatWeStore),
        const SizedBox(height: AppSizes.space8),
        Text(l10n.privacyItemAccount),
        const SizedBox(height: AppSizes.space4),
        Text(l10n.privacyItemTrips),
        const SizedBox(height: AppSizes.space4),
        Text(l10n.privacyItemLocation),
        const SizedBox(height: AppSizes.space4),
        Text(l10n.privacyItemReceipts),
        const SizedBox(height: AppSizes.space4),
        Text(l10n.privacyItemDiagnostics),
        const SizedBox(height: AppSizes.space16),
        _bold(l10n.privacyWhereStored),
        const SizedBox(height: AppSizes.space8),
        Text(l10n.privacyWhereStoredBody),
        const SizedBox(height: AppSizes.space16),
        _bold(l10n.privacyRights),
        const SizedBox(height: AppSizes.space8),
        Text(l10n.privacyRightsBody),
        const SizedBox(height: AppSizes.space8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            icon: const AppIcon(AppIcons.openExternal, size: 18),
            label: Text(l10n.privacyFullPolicy),
            onPressed: () => _openPrivacyPolicy(context),
          ),
        ),
      ],
    );
  }

  /// The full policy on the web, in German or English to match the app.
  Future<void> _openPrivacyPolicy(BuildContext context) async {
    final l10n = context.l10n;
    final german = Localizations.localeOf(context).languageCode == 'de';
    try {
      await LinkLauncher.open(
          german ? AppConfig.privacyPolicyUrlDe : AppConfig.privacyPolicyUrlEn);
    } catch (e) {
      if (!context.mounted) return;
      context.toast(userMessage(e, fallback: l10n.errorOpenLink, l10n: l10n),
          tone: ToastTone.error);
    }
  }

  void _showSecurity(BuildContext context) {
    final l10n = context.l10n;
    _showInfoDialog(
      context,
      title: l10n.security,
      children: [
        _bold(l10n.securityHeader),
        const SizedBox(height: AppSizes.space16),
        Text(l10n.securityItemAuth),
        const SizedBox(height: AppSizes.space8),
        Text(l10n.securityItemHttps),
        const SizedBox(height: AppSizes.space16),
        _bold(l10n.securityTips),
        const SizedBox(height: AppSizes.space8),
        Text(l10n.securityTipPassword),
        Text(l10n.securityTipLogout),
        Text(l10n.securityTipUpdate),
        const SizedBox(height: AppSizes.space16),
        Text(
          l10n.securityComingSoon,
          style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  Widget _bold(String text) =>
      Text(text, style: const TextStyle(fontWeight: FontWeight.bold));

  void _showInfoDialog(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: children,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.l10n.close),
          ),
        ],
      ),
    );
  }
}

/// Deletes the account after explaining what goes and what stays; asks for
/// the password when Firebase wants a recent sign-in.
class _DeleteAccountTile extends ConsumerWidget {
  const _DeleteAccountTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final error = Theme.of(context).colorScheme.error;
    final busy = ref.watch(accountDeletionControllerProvider).isLoading;
    return ListTile(
      enabled: !busy,
      leading: AppIcon(AppIcons.deleteForever, color: error),
      title: Text(l10n.deleteAccount, style: TextStyle(color: error)),
      subtitle: Text(l10n.deleteAccountSubtitle),
      trailing: busy
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator.adaptive(
                strokeWidth: 2,
                semanticsLabel: l10n.deleteAccountInProgress,
              ),
            )
          : null,
      onTap: () => _deleteAccount(context, ref),
    );
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    if (await _confirm(context) != true || !context.mounted) return;

    // The settings page goes away once the account is signed out, so keep
    // what is needed afterwards.
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(accountDeletionControllerProvider.notifier);

    String? password;
    var reauthenticate = false;
    while (true) {
      final AccountDeletionOutcome outcome;
      try {
        outcome = await controller.deleteAccount(
            password: password, reauthenticate: reauthenticate);
      } catch (e) {
        messenger.toast(
            userMessage(e, fallback: l10n.deleteAccountFailed, l10n: l10n),
            tone: ToastTone.error);
        return;
      }
      if (outcome == AccountDeletionOutcome.deleted) {
        messenger.toast(l10n.deleteAccountDone, tone: ToastTone.success);
        router.go('/onboarding');
        return;
      }
      if (outcome == AccountDeletionOutcome.canceled || !context.mounted) {
        return;
      }
      if (outcome == AccountDeletionOutcome.needsReauthentication) {
        final provider = controller.reauthProvider;
        if (provider == null) return;
        if (await _askReauthentication(context, provider) != true) return;
        reauthenticate = true;
        continue;
      }
      password = await _askPassword(context);
      if (password == null || password.isEmpty) return;
    }
  }

  /// Google and Apple accounts have no password: they confirm in the Google
  /// or Apple sheet that opens after this dialog.
  Future<bool?> _askReauthentication(
      BuildContext context, SocialProvider provider) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final name = provider.brandName;
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteAccountReauthTitle),
        content: Text(l10n.deleteAccountReauthBody(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
              minimumSize: const Size(96, 44),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.deleteAccountReauthButton(name)),
          ),
        ],
      ),
    );
  }

  Future<bool?> _confirm(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    const bold = TextStyle(fontWeight: FontWeight.bold);
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteAccountDialogTitle),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.deleteAccountIntro, style: bold),
              const SizedBox(height: AppSizes.space8),
              Text(l10n.deleteAccountItemProfile),
              Text(l10n.deleteAccountItemActivity),
              Text(l10n.deleteAccountItemTrips),
              const SizedBox(height: AppSizes.space16),
              Text(l10n.deleteAccountKeptTitle, style: bold),
              const SizedBox(height: AppSizes.space8),
              Text(l10n.deleteAccountKeptBody),
              const SizedBox(height: AppSizes.space16),
              Text(l10n.deleteAccountIrreversible, style: bold),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
              minimumSize: const Size(96, 44),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.deleteAccountConfirm),
          ),
        ],
      ),
    );
  }

  Future<String?> _askPassword(BuildContext context) async {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    // No dispose(): the dialog still builds with it during its close animation.
    final controller = TextEditingController();
    final password = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteAccountPasswordTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.deleteAccountPasswordBody),
            const SizedBox(height: AppSizes.space12),
            TextField(
              controller: controller,
              autofocus: true,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(labelText: l10n.passwordLabel),
              onSubmitted: (value) => Navigator.pop(dialogContext, value),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
              minimumSize: const Size(96, 44),
            ),
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: Text(l10n.deleteAccountConfirm),
          ),
        ],
      ),
    );
    return password;
  }
}

/// A [SectionLabel] above a ticket holding [tiles], split by hairlines.
/// The app version, small and centred under the last group. A long press
/// opens the hidden dev page.
class _VersionLine extends ConsumerWidget {
  const _VersionLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appVersionProvider).value;
    if (version == null) return const SizedBox(height: AppSizes.space32);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: () {
        HapticFeedback.mediumImpact();
        context.push('/dev');
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.space24),
        child: Text(
          context.l10n.settingsVersion(version),
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: context.onBg2),
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.label, required this.tiles});

  final String label;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Inset to line up with the text inside the cards below.
        Padding(
          padding: const EdgeInsets.only(left: AppSizes.space16),
          child: SectionLabel(label, onPage: true),
        ),
        Ticket(
          child: Column(
            children: [
              for (final (i, tile) in tiles.indexed) ...[
                if (i > 0) const Divider(height: 1, indent: 56),
                tile,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Who is signed in, with a quick count of what they have saved.
class _ProfileCard extends ConsumerWidget {
  const _ProfileCard({required this.hasAccount});

  final bool hasAccount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final user = ref.watch(authControllerProvider).value;
    ref.watch(swipeControllerProvider);
    final favorites =
        ref.read(swipeControllerProvider.notifier).favoritesList.length;
    final groups = ref.watch(userGroupsProvider).value?.length ?? 0;
    final name = hasAccount
        ? (user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!.trim()
            : (user?.email ?? l10n.userFallbackName))
        : l10n.guestName;

    return Ticket(
      raised: true,
      onTap: () => context.go('/profile'),
      padding: const EdgeInsets.all(AppSizes.space16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSizes.space2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: context.swipeColors.edge,
                width: AppSizes.edge,
              ),
            ),
            child: hasAccount
                ? MemberAvatar(id: user?.uid ?? '', name: name, size: 48)
                : CircleAvatar(
                    radius: 24,
                    backgroundColor: scheme.surfaceContainerHighest,
                    child: AppIcon(AppIcons.profile, color: scheme.onSurface),
                  ),
          ),
          const SizedBox(width: AppSizes.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
                const SizedBox(height: AppSizes.space2),
                Text(
                  hasAccount
                      ? l10n.profileStats(favorites, groups)
                      : l10n.guestSubtitle,
                  style:
                      text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          AppIcon(AppIcons.chevronRight, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
