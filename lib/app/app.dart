import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'check_in_watcher.dart';
import 'launch_intro.dart';
import 'push_watcher.dart';
import 'theme.dart';
import 'routes.dart';
import 'locale_controller.dart';
import 'theme_mode_controller.dart';
import '../l10n/l10n.dart';
import '../features/group/logic/group_location_controller.dart';
import '../main_providers.dart';

class OutWeGoApp extends ConsumerWidget {
  const OutWeGoApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeControllerProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    // Keeps the user's travel status in step with their trips.
    ref.listen(travelStatusProvider, (_, __) {});
    // Shares the position with groups that asked for it, while open.
    ref.listen(groupLocationProvider, (_, __) {});
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => 'Out We Go',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      // The app's pages are cream in both modes: dark status bar icons,
      // except where a page (DarkTabPage, photo headers) sets light ones.
      // Larger system text than 1.5x breaks words mid-way and pushes rows
      // off screen; 1.5x still reads large.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.5,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: CheckInWatcher(
            child: PushWatcher(child: LaunchIntro(child: child!)),
          ),
        ),
      ),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: (deviceLocales, _) =>
          resolveAppLocale(deviceLocales),
    );
  }
}
