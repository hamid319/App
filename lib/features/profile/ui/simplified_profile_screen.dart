import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../logic/profile_controller.dart';
import '../logic/passport_controller.dart';
import '../widgets/suitcase_card.dart';
import '../../auth/logic/auth_controller.dart';
import '../../../common/widgets/error_view.dart';
import '../../../core/errors/user_message.dart';
import '../../../l10n/l10n.dart';
import '../../../common/widgets/skeleton.dart';
import '../../../common/widgets/member_avatar.dart';
import '../../../core/constants/sizes.dart';
import 'package:intl/intl.dart';
import '../../../app/theme.dart';
import '../../group/logic/group_controller.dart';
import '../../swipe/logic/swipe_controller.dart';
import '../../../core/services/image_cache.dart';
import '../../../common/widgets/app_toast.dart';
import '../../../common/widgets/app_icon.dart';

class SimplifiedProfileScreen extends ConsumerWidget {
  const SimplifiedProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.profileTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.settingsTitle,
            icon: const AppIcon(AppIcons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: authState.when(
        loading: () => const SkeletonList(count: 3, thumbnail: false),
        error: (e, st) => ErrorView(
          message: userMessage(e,
              fallback: context.l10n.errorLoadProfile, l10n: context.l10n),
          onRetry: () => ref.refresh(authControllerProvider),
        ),
        data: (user) {
          if (user == null) {
            return ErrorView(
              message: context.l10n.loginToViewProfile,
              title: context.l10n.notLoggedIn,
              icon: AppIcons.login,
              onRetry: () => context.go('/login'),
            );
          }

          final profileState = ref.watch(profileControllerProvider);

          return profileState.when(
            loading: () =>
                _buildProfileContent(context, ref, user, isLoading: true),
            error: (e, st) => ErrorView(
              message: userMessage(e,
                  fallback: context.l10n.errorLoadProfile, l10n: context.l10n),
              onRetry: () => ref.refresh(profileControllerProvider),
            ),
            data: (profileUser) {
              final displayUser = profileUser ?? user;
              return _buildProfileContent(context, ref, displayUser);
            },
          );
        },
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, WidgetRef ref, user,
      {bool isLoading = false}) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final String name = (user.displayName as String?)?.trim().isNotEmpty == true
        ? user.displayName as String
        : l10n.userFallbackName;
    ref.watch(swipeControllerProvider);
    final favorites =
        ref.read(swipeControllerProvider.notifier).favoritesList.length;
    final groups = ref.watch(userGroupsProvider).value?.length ?? 0;
    final since = user.createdAt as DateTime?;
    final locale = Localizations.localeOf(context).toLanguageTag();

    const avatarSize = 64.0;
    final Widget avatar = user.photoUrl != null
        ? ClipOval(
            child: CachedNetworkImage(
              imageUrl: user.photoUrl!,
              cacheManager: imageCacheManager,
              // Decoded small (and once, with the stamp book): the upload
              // can be far larger than this.
              memCacheWidth: 400,
              width: avatarSize,
              height: avatarSize,
              fit: BoxFit.cover,
              placeholder: (context, url) => const SkeletonImage(),
              errorWidget: (context, url, error) =>
                  MemberAvatar(id: user.uid, name: name, size: avatarSize),
            ),
          )
        : MemberAvatar(id: user.uid, name: name, size: avatarSize);

    final suitcase = ref.watch(suitcaseProgressProvider);
    final stamps = ref.watch(passportStampsProvider).value?.length ?? 0;

    final rows = [
      _CollectionRow(
        icon: AppIcons.world,
        title: l10n.passportTitle,
        subtitle: l10n.passportStampCount(stamps),
        onTap: () => context.push('/passport'),
      ),
      _CollectionRow(
        icon: AppIcons.heart,
        title: l10n.navFavorites,
        subtitle: l10n.profileFavoritesCount(favorites),
        onTap: () => context.push('/favorites'),
      ),
      _CollectionRow(
        icon: AppIcons.map,
        title: l10n.profileMapTab,
        subtitle: l10n.profileMapSubtitle,
        onTap: () => context.push('/travel-map'),
      ),
    ];

    // Larger text than 1.5x breaks words mid-way on the duck card; 1.5x
    // still reads large (as in the onboarding).
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.screenEdge,
          AppSizes.space8,
          AppSizes.screenEdge,
          AppSizes.space32,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Who you are, straight on the page, as on the trips tab.
            Row(
              children: [
                avatar,
                const SizedBox(width: AppSizes.space16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style:
                            text.headlineSmall?.copyWith(color: context.onBg),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (since != null)
                        Text(
                          l10n.profileSince(
                              DateFormat.yMMMM(locale).format(since)),
                          style:
                              text.bodyMedium?.copyWith(color: context.onBg2),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.editProfile,
                  icon: AppIcon(AppIcons.edit, color: context.pageTint),
                  onPressed: () => _showEditProfileDialog(context, ref, user),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.space16),
            // The one big thing on the page, with the numbers at its foot.
            SuitcaseCard(
              footer: _Stats(stats: [
                (l10n.navTrips, groups, () => context.go('/trips')),
                (l10n.passportDataCities, suitcase?.cities ?? 0, null),
                (l10n.passportDataCountries, suitcase?.countries ?? 0, null),
              ]),
            ),
            const SizedBox(height: AppSizes.space24),
            Text(l10n.profileCollection,
                style: text.titleLarge?.copyWith(color: context.onBg)),
            const SizedBox(height: AppSizes.space8),
            for (final (i, row) in rows.indexed) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.only(left: 60),
                  child:
                      Divider(height: 1, thickness: 1, color: context.pageLine),
                ),
              row,
            ],
          ],
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, WidgetRef ref, user) {
    // No dispose(): the dialog still builds with it during its close animation.
    final nameController = TextEditingController(text: user.displayName ?? '');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.editProfile),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(
            labelText: context.l10n.displayNameLabel,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await ref
                    .read(profileControllerProvider.notifier)
                    .updateProfile(
                  user.uid,
                  {'displayName': nameController.text.trim()},
                );
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  context.toast(context.l10n.profileUpdated,
                      tone: ToastTone.success);
                }
              } catch (e) {
                if (dialogContext.mounted) {
                  context.toast(
                      userMessage(e,
                          fallback: context.l10n.errorUpdateProfile,
                          l10n: context.l10n),
                      tone: ToastTone.error);
                }
              }
            },
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
  }
}

/// Trips, cities and countries side by side, at the foot of the duck card.
class _Stats extends StatelessWidget {
  const _Stats({required this.stats});

  final List<(String, int, VoidCallback?)> stats;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (final (label, value, onTap) in stats)
          Expanded(
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.space8),
                child: Column(
                  children: [
                    Text('$value', style: text.titleLarge),
                    Text(label,
                        style: text.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// One collection (stamps, favourites, map) as a row on the page, like the
/// next steps on the trips tab.
class _CollectionRow extends StatelessWidget {
  const _CollectionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final AppIconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: context.pageFill,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: AppIcon(icon, color: context.onBg),
            ),
            const SizedBox(width: AppSizes.space16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: text.titleMedium?.copyWith(color: context.onBg)),
                  Text(subtitle,
                      style: text.bodyMedium?.copyWith(color: context.onBg2)),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.space8),
            AppIcon(AppIcons.chevronRight, color: context.onBg2),
          ],
        ),
      ),
    );
  }
}
