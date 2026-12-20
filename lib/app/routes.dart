import 'theme.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/onboarding/ui/onboarding_screen.dart';
import 'dev_screen.dart';
import '../features/auth/ui/auth_screen.dart';
import '../features/home/ui/collection_screen.dart';
import '../features/home/ui/discover_screen.dart';
import '../features/home/ui/home_screen.dart';
import '../features/home/ui/place_search_screen.dart';
import '../features/home/ui/favorites_map_screen.dart';
import '../features/auth/ui/forgot_password_screen.dart';
import '../features/home/ui/favorites_screen.dart';
import 'sheet_page.dart';
import '../features/places/ui/place_detail_screen.dart';
import '../features/group/data/receipt_scan_repository.dart';
import '../features/group/ui/costs_screen.dart';
import '../features/group/ui/packing_screen.dart';
import '../features/group/ui/day_map_screen.dart';
import '../features/group/ui/group_join_screen.dart';
import '../features/group/ui/journal_screen.dart';
import '../features/group/ui/recap_screen.dart';
import '../features/group/ui/receipt_review_screen.dart';
import '../features/group/ui/receipt_screen.dart';
import '../features/phrases/ui/phrase_practice_screen.dart';
import '../features/phrases/ui/phrasebook_screen.dart';
import '../features/group/ui/trip_detail_screen.dart';
import '../features/group/ui/trips_screen.dart';
import '../features/group/ui/trip_swipe_screen.dart';
import '../features/profile/ui/simplified_profile_screen.dart';
import '../features/profile/ui/settings_screen.dart';
import '../features/profile/ui/passport_screen.dart';
import '../features/profile/ui/travel_map_screen.dart';
import '../core/services/preferences_service.dart';
import '../features/auth/logic/auth_controller.dart';
import 'account_gate.dart';
import 'shell_navigation.dart';
import '../l10n/l10n.dart';
import '../common/widgets/app_icon.dart';

final routerProvider = Provider<GoRouter>((ref) => createRouter(ref));

GoRouter createRouter(Ref ref) {
  final refreshNotifier = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, __) => refreshNotifier.value++);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) async {
      final currentPath = state.matchedLocation;
      final hasSeenOnboarding = await PreferencesService.hasSeenOnboarding();

      // First time users see onboarding (sign-in pages stay reachable).
      final onboardingRedirect = resolveOnboardingRedirect(
        path: currentPath,
        hasSeenOnboarding: hasSeenOnboarding,
      );
      if (onboardingRedirect != null) return onboardingRedirect;

      final authState = ref.read(authControllerProvider);
      // Wait for auth to initialize if loading
      if (authState.isLoading) return null;

      final user = authState.value;
      final authRedirect = resolveAuthRedirect(
        path: currentPath,
        hasSeenOnboarding: hasSeenOnboarding,
        hasSession: user != null,
        hasAccount: user != null && !user.isAnonymous,
      );
      if (authRedirect != null) return authRedirect;

      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (ctx, state) => OnboardingScreen(
            preview: state.uri.queryParameters['preview'] == '1'),
      ),
      // Hidden: long press on the version in settings.
      GoRoute(
        path: '/dev',
        builder: (ctx, state) => const DevScreen(),
      ),
      // Auth screens sit outside the shell so logged-out users never see the
      // bottom navigation.
      GoRoute(
        path: '/login',
        pageBuilder: (ctx, state) => _authPage(state, const AuthScreen()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (ctx, state) =>
            _authPage(state, const AuthScreen(register: true)),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (ctx, state) => ForgotPasswordScreen(
          initialEmail: state.uri.queryParameters['email'],
          fromSettings: state.uri.queryParameters['from'] == 'settings',
        ),
      ),
      // Full-screen, outside the shell: the photo uses the whole screen and
      // the bottom bar is the page's own action bar.
      GoRoute(
        path: '/favorites-map',
        pageBuilder: (ctx, state) => SheetPage(
          key: state.pageKey,
          enableDrag: false,
          child: const AccountGate(
            reason: GateReason.favorites,
            child: FavoritesMapScreen(),
          ),
        ),
      ),
      // Opened from the profile's wallet card as a sheet over the profile.
      GoRoute(
        path: '/favorites',
        pageBuilder: (ctx, state) => SheetPage(
          key: state.pageKey,
          child: const AccountGate(
            reason: GateReason.favorites,
            child: FavoritesScreen(),
          ),
        ),
      ),
      // The solo swipe deck, full screen with a back button; opened from
      // the home feed's hero ticket.
      GoRoute(
        path: '/discover',
        pageBuilder: (ctx, state) =>
            _afterOnboarding(state, const DiscoverScreen()),
      ),
      // Place search in the Discover city; opened from the home app bar.
      GoRoute(
        path: '/search',
        builder: (ctx, state) => const PlaceSearchScreen(),
      ),
      GoRoute(
        path: '/place/:id',
        builder: (ctx, state) => const PlaceDetailScreen(),
      ),
      // A trip (group): full screen, the photo header and the floating
      // primary button replace the bottom navigation.
      GoRoute(
        path: '/trip/:groupId',
        builder: (ctx, state) => AccountGate(
          reason: GateReason.groups,
          child: TripDetailScreen(groupId: state.pathParameters['groupId']!),
        ),
        routes: [
          GoRoute(
            path: 'day/:index',
            builder: (ctx, state) => AccountGate(
              reason: GateReason.groups,
              child: DayMapScreen(
                groupId: state.pathParameters['groupId']!,
                day: int.tryParse(state.pathParameters['index'] ?? '') ?? 0,
              ),
            ),
          ),
          // Search the trip's city and add places to its wishlist.
          GoRoute(
            path: 'search',
            builder: (ctx, state) =>
                PlaceSearchScreen(groupId: state.pathParameters['groupId']!),
          ),
          GoRoute(
            path: 'swipe',
            builder: (ctx, state) => AccountGate(
              reason: GateReason.groupSwipe,
              child: TripSwipeScreen(groupId: state.pathParameters['groupId']!),
            ),
          ),
          GoRoute(
            path: 'costs',
            builder: (ctx, state) => AccountGate(
              reason: GateReason.groups,
              child: CostsScreen(groupId: state.pathParameters['groupId']!),
            ),
            routes: [
              // A fresh scan; without one (a reload) back to the costs.
              GoRoute(
                path: 'receipt',
                redirect: (ctx, state) => state.extra is ScannedReceipt
                    ? null
                    : '/trip/${state.pathParameters['groupId']}/costs',
                builder: (ctx, state) => ReceiptReviewScreen(
                  groupId: state.pathParameters['groupId']!,
                  scanned: state.extra as ScannedReceipt?,
                ),
              ),
              GoRoute(
                path: 'receipt/:expenseId',
                builder: (ctx, state) => AccountGate(
                  reason: GateReason.groups,
                  child: ReceiptScreen(
                    groupId: state.pathParameters['groupId']!,
                    expenseId: state.pathParameters['expenseId']!,
                  ),
                ),
              ),
              GoRoute(
                path: 'receipt/:expenseId/edit',
                builder: (ctx, state) => AccountGate(
                  reason: GateReason.groups,
                  child: ReceiptReviewScreen(
                    groupId: state.pathParameters['groupId']!,
                    expenseId: state.pathParameters['expenseId']!,
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'journal',
            builder: (ctx, state) => AccountGate(
              reason: GateReason.groups,
              child: JournalScreen(groupId: state.pathParameters['groupId']!),
            ),
          ),
          GoRoute(
            path: 'packing',
            builder: (ctx, state) => AccountGate(
              reason: GateReason.groups,
              child: PackingScreen(groupId: state.pathParameters['groupId']!),
            ),
          ),
          GoRoute(
            path: 'recap',
            builder: (ctx, state) => AccountGate(
              reason: GateReason.groups,
              child: RecapScreen(groupId: state.pathParameters['groupId']!),
            ),
          ),
        ],
      ),
      // Phrasebook: open to guests too. ?lang= picks the language, or
      // ?country= (from a trip) the language spoken there.
      GoRoute(
        path: '/phrases',
        builder: (ctx, state) => PhrasebookScreen(
          language: state.uri.queryParameters['lang'],
          country: state.uri.queryParameters['country'],
        ),
        routes: [
          GoRoute(
            path: 'practice',
            builder: (ctx, state) => PhrasePracticeScreen(
                language: state.uri.queryParameters['lang'] ?? 'en'),
          ),
        ],
      ),
      // A tall sheet over the screen it was opened from.
      GoRoute(
        path: '/passport',
        pageBuilder: (ctx, state) => SheetPage(
          key: state.pageKey,
          child: const AccountGate(
            reason: GateReason.profile,
            child: PassportScreen(),
          ),
        ),
      ),
      // The world with the visited cities; a sheet over the profile.
      GoRoute(
        path: '/travel-map',
        pageBuilder: (ctx, state) => SheetPage(
          key: state.pageKey,
          enableDrag: false,
          child: const AccountGate(
            reason: GateReason.profile,
            child: TravelMapScreen(),
          ),
        ),
      ),
      // All main routes wrapped in ShellRoute for persistent bottom nav
      ShellRoute(
        pageBuilder: (context, state, child) =>
            _afterOnboarding(state, ShellNavigation(child: child)),
        routes: [
          GoRoute(
            path: '/',
            builder: (ctx, state) => const DarkTabPage(child: HomeScreen()),
          ),
          GoRoute(
            path: '/home',
            builder: (ctx, state) => const DarkTabPage(child: HomeScreen()),
          ),
          // "All" of a home row: must-sees | tonight | hidden-gems.
          GoRoute(
            path: '/collection/:theme',
            builder: (ctx, state) =>
                CollectionScreen(theme: state.pathParameters['theme']!),
          ),
          // Old links into a swipe round: the trip's deck replaced rounds.
          GoRoute(
            path: '/swipe/:groupId',
            redirect: (ctx, state) =>
                '/trip/${state.pathParameters['groupId']}/swipe',
          ),
          GoRoute(
            path: '/trips',
            builder: (ctx, state) => AccountGate(
              reason: GateReason.groups,
              child: DarkTabPage(
                child: TripsScreen(
                  openCreate: state.uri.queryParameters['create'] == '1',
                ),
              ),
            ),
          ),
          // Old groups tab; groups are trips now.
          GoRoute(
            path: '/group',
            redirect: (ctx, state) => '/trips',
          ),
          GoRoute(
            path: '/group/join',
            builder: (ctx, state) {
              final groupId = state.uri.queryParameters['groupId'] ?? '';
              final code = state.uri.queryParameters['code'] ?? '';
              return AccountGate(
                reason: GateReason.joinGroup,
                child: GroupJoinScreen(groupId: groupId, code: code),
              );
            },
          ),
          // Results and day plans of the old swipe rounds live on the trip.
          GoRoute(
            path: '/day-plan/:groupId/:sessionId',
            redirect: (ctx, state) =>
                '/trip/${state.pathParameters['groupId']}',
          ),
          GoRoute(
            path: '/group-matches/:groupId',
            redirect: (ctx, state) =>
                '/trip/${state.pathParameters['groupId']}',
          ),
          GoRoute(
            path: '/profile',
            builder: (ctx, state) => AccountGate(
              reason: GateReason.profile,
              // Guests still need a way into the app settings (language).
              guestActions: [
                IconButton(
                  icon: const AppIcon(AppIcons.settings),
                  tooltip: ctx.l10n.settingsTitle,
                  onPressed: () => ctx.push('/settings'),
                ),
              ],
              child: const DarkTabPage(child: SimplifiedProfileScreen()),
            ),
          ),
          GoRoute(
            path: '/settings',
            // Open to guests: language and other app settings must be
            // reachable without an account. Account-only parts hide inside.
            builder: (ctx, state) => const DarkTabPage(child: SettingsScreen()),
          ),
        ],
      ),
    ],
  );
}

/// Before onboarding is done every path goes to `/onboarding`, except the
/// sign-in pages, which onboarding opens (Back returns to it). Signing in to
/// an account marks onboarding as done (see `app/account_entry.dart`).
String? resolveOnboardingRedirect({
  required String path,
  required bool hasSeenOnboarding,
}) {
  if (hasSeenOnboarding) return null;
  const allowed = {'/onboarding', '/login', '/register', '/forgot-password'};
  return allowed.contains(path) ? null : '/onboarding';
}

/// Onboarding is handled before this. [hasSession] is any Firebase session,
/// guest included; [hasAccount] is a real (non-anonymous) account.
/// Returns the path to redirect to, or null to stay.
String? resolveAuthRedirect({
  required String path,
  required bool hasSeenOnboarding,
  required bool hasSession,
  required bool hasAccount,
}) {
  if (!hasSeenOnboarding) return null;
  final isGoingToAuth = path == '/login' || path == '/register';
  // Also opened from settings by signed-in users, so never redirected away.
  if (path == '/forgot-password') return null;

  // No session at all means guest sign-in failed (e.g. Anonymous Auth is
  // disabled), so fall back to requiring a login like before guest mode.
  if (!hasSession) return isGoingToAuth ? null : '/login';

  // Guests may open login/register to upgrade; real accounts never need to.
  // Accounts start on their trips, guests (who cannot have trips) on the
  // discover feed.
  if (hasAccount && isGoingToAuth) return '/trips';
  if (path == '/') return hasAccount ? '/trips' : '/home';
  return null;
}

/// Login and register fade in over the guest gate instead of sliding: both
/// share the green wave head, so it reads as one screen changing.
Page<void> _authPage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 450),
      reverseTransitionDuration: const Duration(milliseconds: 350),
      transitionsBuilder: (context, animation, _, child) {
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic);
        // No slide: the green head stays in place while the rest fades.
        return FadeTransition(opacity: curved, child: child);
      },
    );

/// The page for [child]; straight after the onboarding's hold it opens
/// without a transition, so the orange screen cuts to the app.
Page<void> _afterOnboarding(GoRouterState state, Widget child) =>
    state.extra == onboardingHandoffExtra
        ? NoTransitionPage<void>(key: state.pageKey, child: child)
        : MaterialPage<void>(key: state.pageKey, child: child);
