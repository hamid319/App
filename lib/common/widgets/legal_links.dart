import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/errors/user_message.dart';
import '../../core/services/link_launcher.dart';
import '../../l10n/l10n.dart';
import 'app_toast.dart';

enum LegalPage { terms, privacy }

/// Opens the terms of use or the privacy policy on outwego.de, in German
/// or English to match the app. Shows a snackbar if no browser opens.
Future<void> openLegalPage(BuildContext context, LegalPage page) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final german = Localizations.localeOf(context).languageCode == 'de';
  final url = switch (page) {
    LegalPage.terms => german ? AppConfig.termsUrlDe : AppConfig.termsUrlEn,
    LegalPage.privacy =>
      german ? AppConfig.privacyPolicyUrlDe : AppConfig.privacyPolicyUrlEn,
  };
  try {
    await LinkLauncher.open(url);
  } catch (e) {
    messenger?.toast(userMessage(e, fallback: l10n.errorOpenLink, l10n: l10n),
        tone: ToastTone.error);
  }
}

/// A small centred line like "By continuing you agree to the Terms of Use
/// and the Privacy Policy.", with both names as links: [lead], the terms
/// link, [and], the privacy link, [tail] and a full stop. German needs the
/// tail ("… zu.").
class LegalConsentText extends StatelessWidget {
  const LegalConsentText({
    super.key,
    required this.lead,
    required this.and,
    this.tail = '',
  });

  final String lead;
  final String and;
  final String tail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: scheme.onSurfaceVariant);
    final linkStyle = style?.copyWith(
      color: scheme.primary,
      decoration: TextDecoration.underline,
      decorationColor: scheme.primary,
    );
    Widget link(String label, LegalPage page) => Semantics(
          link: true,
          child: InkWell(
            onTap: () => openLegalPage(context, page),
            child: Text(label, style: linkStyle),
          ),
        );
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: '$lead '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: link(l10n.termsOfUse, LegalPage.terms),
          ),
          TextSpan(text: ' $and '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: link(l10n.privacyPolicy, LegalPage.privacy),
          ),
          TextSpan(text: '$tail.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
