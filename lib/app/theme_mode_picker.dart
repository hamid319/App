import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../common/widgets/ticket.dart';
import '../core/constants/sizes.dart';
import '../l10n/l10n.dart';
import 'theme_mode_controller.dart';
import '../common/widgets/app_icon.dart';

String themeModeName(AppLocalizations l10n, ThemeMode mode) => switch (mode) {
      ThemeMode.light => l10n.appearanceLight,
      ThemeMode.dark => l10n.appearanceDark,
      ThemeMode.system => l10n.appearanceSystem,
    };

/// Bottom sheet with "System default", "Light" and "Dark".
Future<void> showThemeModePicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    // Above the shell's bottom navigation bar, which would cover the options.
    useRootNavigator: true,
    // Its own Consumer: the page that opened the sheet is rebuilt (and its
    // ref disposed) when the choice changes the theme or the language.
    builder: (_) => Consumer(builder: (sheetContext, ref, _) {
      final selected = ref.read(themeModeControllerProvider);
      final l10n = sheetContext.l10n;
      Widget option(ThemeMode mode, AppIconData icon) => ListTile(
            leading: AppIcon(icon),
            title: Text(themeModeName(l10n, mode)),
            trailing: selected == mode
                ? AppIcon(AppIcons.check,
                    color: Theme.of(sheetContext).colorScheme.onSurface)
                : null,
            onTap: () {
              ref.read(themeModeControllerProvider.notifier).setThemeMode(mode);
              Navigator.pop(sheetContext);
            },
          );
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.screenEdge,
                0,
                AppSizes.screenEdge,
                AppSizes.space12,
              ),
              child: Text(
                l10n.appearanceTitle,
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
            ),
            _OptionsTicket(options: [
              option(ThemeMode.system, AppIcons.systemMode),
              option(ThemeMode.light, AppIcons.lightMode),
              option(ThemeMode.dark, AppIcons.darkMode),
            ]),
          ],
        ),
      );
    }),
  );
}

/// The sheet's options as rows of one ticket.
class _OptionsTicket extends StatelessWidget {
  const _OptionsTicket({required this.options});

  final List<Widget> options;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.screenEdge,
        0,
        AppSizes.screenEdge,
        AppSizes.space16,
      ),
      child: Ticket(
        child: Column(
          children: [
            for (final (i, option) in options.indexed) ...[
              if (i > 0) const Divider(height: 1),
              option,
            ],
          ],
        ),
      ),
    );
  }
}
